import * as path from "node:path";
import { execSync } from "node:child_process";
import * as cdk from "aws-cdk-lib";
import { aws_apigatewayv2 as apigwv2 } from "aws-cdk-lib";
import { aws_apigatewayv2_authorizers as apigwAuthorizers } from "aws-cdk-lib";
import { aws_apigatewayv2_integrations as apigwIntegrations } from "aws-cdk-lib";
import { aws_cognito as cognito } from "aws-cdk-lib";
import { aws_dynamodb as dynamodb } from "aws-cdk-lib";
import { aws_lambda as lambda } from "aws-cdk-lib";
import { Construct } from "constructs";

export interface MvpFrameworkResourcesProps {
  resourcePrefix: string;
  backendDir: string;
  environment: Record<string, string>;
  grantTables: dynamodb.ITable[];
}

/** MVP Stack-owned infrastructure — safe to replace on upgrade. */
export class MvpFrameworkResources extends Construct {
  readonly httpApi: apigwv2.HttpApi;
  readonly jwtAuthorizer: apigwAuthorizers.HttpJwtAuthorizer;
  readonly lambdaFunction: lambda.Function;
  readonly usersTable: dynamodb.Table;
  readonly userPool: cognito.UserPool;
  readonly userPoolClient: cognito.UserPoolClient;

  constructor(scope: Construct, id: string, props: MvpFrameworkResourcesProps) {
    super(scope, id);

    const apiName = `${props.resourcePrefix}-api`;
    const usersTableName = `${props.resourcePrefix}-users`;
    const userPoolName = `${props.resourcePrefix}-userpool`;

    this.usersTable = new dynamodb.Table(this, "UsersTable", {
      tableName: usersTableName,
      partitionKey: { name: "userId", type: dynamodb.AttributeType.STRING },
      billingMode: dynamodb.BillingMode.PAY_PER_REQUEST,
      removalPolicy: cdk.RemovalPolicy.DESTROY,
    });

    this.userPool = new cognito.UserPool(this, "UserPool", {
      userPoolName,
      selfSignUpEnabled: true,
      signInAliases: { email: true },
      autoVerify: { email: true },
      standardAttributes: {
        email: { required: true, mutable: true },
      },
      passwordPolicy: {
        minLength: 8,
      },
      removalPolicy: cdk.RemovalPolicy.DESTROY,
    });

    this.userPoolClient = this.userPool.addClient("UserPoolClient", {
      authFlows: {
        userPassword: true,
        userSrp: true,
      },
      supportedIdentityProviders: [cognito.UserPoolClientIdentityProvider.COGNITO],
    });

    this.lambdaFunction = new lambda.Function(this, "ApiLambda", {
      functionName: apiName,
      runtime: lambda.Runtime.PROVIDED_AL2023,
      handler: "bootstrap",
      code: lambda.Code.fromAsset(props.backendDir, {
        bundling: {
          local: {
            tryBundle(outputDir: string) {
              try {
                execSync("go mod download", { stdio: "pipe", cwd: props.backendDir });
                execSync('GOOS=linux GOARCH=arm64 CGO_ENABLED=0 go build -trimpath -ldflags "-s -w" -o bootstrap ./', {
                  stdio: "pipe",
                  cwd: props.backendDir,
                  env: { ...process.env, GOOS: "linux", GOARCH: "arm64", CGO_ENABLED: "0" },
                });
                try {
                  execSync("upx --best --lzma bootstrap", { stdio: "pipe", cwd: props.backendDir });
                } catch {
                  // ignore — deploy without UPX compression
                }
                execSync(`cp "${path.join(props.backendDir, "bootstrap")}" "${path.join(outputDir, "bootstrap")}"`, {
                  stdio: "pipe",
                });
                return true;
              } catch {
                return false;
              }
            },
          },
          image: lambda.Runtime.PROVIDED_AL2023.bundlingImage,
          command: [
            "bash",
            "-lc",
            [
              "set -euo pipefail",
              "go env",
              'GOOS=linux GOARCH=arm64 CGO_ENABLED=0 go build -trimpath -ldflags "-s -w" -o /asset-output/bootstrap ./',
            ].join(" && "),
          ],
        },
      }),
      architecture: lambda.Architecture.ARM_64,
      memorySize: 256,
      timeout: cdk.Duration.seconds(10),
      environment: {
        ...props.environment,
        USERS_TABLE_NAME: this.usersTable.tableName,
        COGNITO_CLIENT_ID: this.userPoolClient.userPoolClientId,
        COGNITO_USER_POOL_ID: this.userPool.userPoolId,
      },
    });

    for (const table of props.grantTables) {
      table.grantReadWriteData(this.lambdaFunction);
    }
    this.usersTable.grantReadWriteData(this.lambdaFunction);

    this.httpApi = new apigwv2.HttpApi(this, "HttpApi", {
      apiName: `${props.resourcePrefix}-http`,
      corsPreflight: {
        allowOrigins: ["*"],
        allowHeaders: ["*"],
        allowMethods: [apigwv2.CorsHttpMethod.ANY],
      },
    });

    this.jwtAuthorizer = new apigwAuthorizers.HttpJwtAuthorizer(
      "JwtAuthorizer",
      `https://cognito-idp.${cdk.Stack.of(this).region}.amazonaws.com/${this.userPool.userPoolId}`,
      {
        jwtAudience: [this.userPoolClient.userPoolClientId],
      },
    );

    this.httpApi.addRoutes({
      path: "/health",
      methods: [apigwv2.HttpMethod.GET],
      integration: new apigwIntegrations.HttpLambdaIntegration("HealthIntegration", this.lambdaFunction),
    });

    this.httpApi.addRoutes({
      path: "/me",
      methods: [apigwv2.HttpMethod.GET],
      integration: new apigwIntegrations.HttpLambdaIntegration("MeIntegration", this.lambdaFunction),
      authorizer: this.jwtAuthorizer,
    });
  }
}
