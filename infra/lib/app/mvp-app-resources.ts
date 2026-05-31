import * as cdk from "aws-cdk-lib";
import { aws_apigatewayv2 as apigwv2 } from "aws-cdk-lib";
import { aws_apigatewayv2_integrations as apigwIntegrations } from "aws-cdk-lib";
import { aws_dynamodb as dynamodb } from "aws-cdk-lib";
import { Construct } from "constructs";
import type { MvpFrameworkResources } from "../framework/mvp-framework-resources.js";

/** Customer-owned app resources — extend here for new tables and API routes. */
export class MvpAppResources extends Construct {
  readonly todosTable: dynamodb.Table;

  constructor(
    scope: Construct,
    id: string,
    props: {
      resourcePrefix: string;
      framework: MvpFrameworkResources;
    },
  ) {
    super(scope, id);

    const todosTableName = `${props.resourcePrefix}-todos`;

    this.todosTable = new dynamodb.Table(this, "TodosTable", {
      tableName: todosTableName,
      partitionKey: { name: "userId", type: dynamodb.AttributeType.STRING },
      sortKey: { name: "todoId", type: dynamodb.AttributeType.STRING },
      billingMode: dynamodb.BillingMode.PAY_PER_REQUEST,
      removalPolicy: cdk.RemovalPolicy.DESTROY,
    });

    this.todosTable.grantReadWriteData(props.framework.lambdaFunction);

    const { httpApi, jwtAuthorizer, lambdaFunction } = props.framework;

    httpApi.addRoutes({
      path: "/todos",
      methods: [
        apigwv2.HttpMethod.GET,
        apigwv2.HttpMethod.POST,
        apigwv2.HttpMethod.PUT,
        apigwv2.HttpMethod.PATCH,
        apigwv2.HttpMethod.DELETE,
      ],
      integration: new apigwIntegrations.HttpLambdaIntegration("TodosIntegration", lambdaFunction),
      authorizer: jwtAuthorizer,
    });

    httpApi.addRoutes({
      path: "/todos/{id}",
      methods: [apigwv2.HttpMethod.PUT, apigwv2.HttpMethod.PATCH, apigwv2.HttpMethod.DELETE],
      integration: new apigwIntegrations.HttpLambdaIntegration("TodoByIdIntegration", lambdaFunction),
      authorizer: jwtAuthorizer,
    });
  }
}
