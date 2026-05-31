package main

import (
	"context"
	"net/http"
	"os"

	"mvp-lambda/app"
	fwhandlers "mvp-lambda/framework/handlers"
	"mvp-lambda/framework/helpers"
	"mvp-lambda/framework/variables"

	"github.com/aws/aws-lambda-go/events"
	"github.com/aws/aws-lambda-go/lambda"
	"github.com/aws/aws-sdk-go-v2/config"
	"github.com/aws/aws-sdk-go-v2/service/cognitoidentityprovider"
	"github.com/aws/aws-sdk-go-v2/service/dynamodb"
	"go.uber.org/zap"
)

func init() {
	zapLogger, _ := zap.NewProduction()
	variables.Logger = zapLogger.Sugar()

	variables.LoadEnv()
	if variables.UsersTableName == "" || variables.TodosTableName == "" {
		variables.Logger.Fatal("USERS_TABLE_NAME and TODOS_TABLE_NAME must be set")
	}

	region := os.Getenv("AWS_REGION")
	if region == "" {
		region = "us-east-1"
	}
	cfg, err := config.LoadDefaultConfig(context.TODO(), config.WithRegion(region))
	if err != nil {
		variables.Logger.Fatalf("Unable to load AWS config: %v", err)
	}
	variables.Dynamo = dynamodb.NewFromConfig(cfg)
	variables.Cognito = cognitoidentityprovider.NewFromConfig(cfg)
}

func handler(ctx context.Context, request events.APIGatewayV2HTTPRequest) (events.APIGatewayV2HTTPResponse, error) {
	_ = ctx

	method := request.RequestContext.HTTP.Method
	path := request.RequestContext.HTTP.Path

	variables.Logger.Infow("Received request",
		"method", method,
		"path", path,
		"routeKey", request.RouteKey,
	)

	// App layer (customer-owned routes) — register new features in app/routes.go
	if resp, err, handled := app.TryHandle(method, path, request); handled {
		return resp, err
	}

	// Framework layer (MVP Stack-owned — safe to replace on upgrade)
	switch path {
	case "/health":
		if method == http.MethodGet {
			return fwhandlers.HandleHealth(request)
		}
		return helpers.MethodNotAllowed()
	case "/me":
		if method == http.MethodGet {
			return fwhandlers.HandleMe(request)
		}
		return helpers.MethodNotAllowed()
	case "/":
		return helpers.CreateJSONResponse(http.StatusOK, map[string]string{
			"message": "MVP Lambda API",
		})
	}

	variables.Logger.Warnw("Unhandled route", "path", path, "method", method)
	return helpers.NotFound()
}

func main() {
	lambda.Start(handler)
}
