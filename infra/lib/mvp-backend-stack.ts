import * as path from "node:path";
import { fileURLToPath } from "node:url";
import * as cdk from "aws-cdk-lib";
import { Construct } from "constructs";
import { MvpAppResources } from "./app/mvp-app-resources.js";
import { MvpFrameworkResources } from "./framework/mvp-framework-resources.js";

export class MvpBackendStack extends cdk.Stack {
  constructor(scope: Construct, id: string, props?: cdk.StackProps) {
    super(scope, id, props);

    const productRoot = path.resolve(path.dirname(fileURLToPath(new URL(import.meta.url))), "..", "..", "..");
    const backendDir = path.resolve(productRoot, "backend");

    const resourcePrefix = new cdk.CfnParameter(this, "ResourcePrefix", {
      type: "String",
      default: "mvp",
      description: "Short prefix for AWS resource names (Lambda, DynamoDB, API, Cognito).",
    });

    const prefix = resourcePrefix.valueAsString;
    const todosTableName = `${prefix}-todos`;

    const framework = new MvpFrameworkResources(this, "Framework", {
      resourcePrefix: prefix,
      backendDir,
      environment: {
        TODOS_TABLE_NAME: todosTableName,
      },
      grantTables: [],
    });

    new MvpAppResources(this, "App", {
      resourcePrefix: prefix,
      framework,
    });

    new cdk.CfnOutput(this, "ApiBaseUrl", {
      value: framework.httpApi.url ?? "",
    });

    new cdk.CfnOutput(this, "CognitoUserPoolId", {
      value: framework.userPool.userPoolId,
    });

    new cdk.CfnOutput(this, "CognitoUserPoolClientId", {
      value: framework.userPoolClient.userPoolClientId,
    });

    new cdk.CfnOutput(this, "AwsRegion", {
      value: cdk.Stack.of(this).region,
    });
  }
}
