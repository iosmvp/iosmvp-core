package handlers

import (
	"context"
	"net/http"
	"time"

	"mvp-lambda/framework/helpers"
	"mvp-lambda/framework/models"
	"mvp-lambda/framework/variables"

	"github.com/aws/aws-lambda-go/events"
	"github.com/aws/aws-sdk-go-v2/aws"
	"github.com/aws/aws-sdk-go-v2/feature/dynamodb/attributevalue"
	"github.com/aws/aws-sdk-go-v2/service/dynamodb"
	"github.com/aws/aws-sdk-go-v2/service/dynamodb/types"
)

func HandleMe(request events.APIGatewayV2HTTPRequest) (events.APIGatewayV2HTTPResponse, error) {
	userID := helpers.UserIDFromJWT(request)
	if userID == "" {
		return helpers.Unauthorized()
	}
	email := helpers.EmailFromJWT(request)

	out, err := variables.Dynamo.GetItem(context.TODO(), &dynamodb.GetItemInput{
		TableName: aws.String(variables.UsersTableName),
		Key: map[string]types.AttributeValue{
			"userId": &types.AttributeValueMemberS{Value: userID},
		},
	})
	if err != nil {
		variables.Logger.Errorw("Get user failed", "error", err)
		return helpers.CreateErrorResponse(http.StatusInternalServerError, "Failed to load user", nil)
	}

	// If missing, create a minimal user record (email comes from Cognito claim).
	if out.Item == nil || len(out.Item) == 0 {
		user := models.User{
			ID:        userID,
			Email:     email,
			CreatedAt: time.Now().UTC().Format(time.RFC3339),
		}
		item, merr := attributevalue.MarshalMap(user)
		if merr != nil {
			return helpers.CreateErrorResponse(http.StatusInternalServerError, "Failed to create user", nil)
		}
		if _, perr := variables.Dynamo.PutItem(context.TODO(), &dynamodb.PutItemInput{
			TableName: aws.String(variables.UsersTableName),
			Item:      item,
		}); perr != nil {
			variables.Logger.Errorw("Put user failed", "error", perr)
			return helpers.CreateErrorResponse(http.StatusInternalServerError, "Failed to create user", nil)
		}
		return helpers.CreateJSONResponse(http.StatusOK, models.MeResponse{User: user})
	}

	var user models.User
	if uerr := attributevalue.UnmarshalMap(out.Item, &user); uerr != nil {
		variables.Logger.Errorw("Unmarshal user failed", "error", uerr)
		return helpers.CreateErrorResponse(http.StatusInternalServerError, "Failed to load user", nil)
	}

	return helpers.CreateJSONResponse(http.StatusOK, models.MeResponse{User: user})
}
