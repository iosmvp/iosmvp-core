package handlers

import (
	"context"
	"net/http"
	"strings"
	"time"

	"mvp-lambda/app/models"
	"mvp-lambda/framework/helpers"
	"mvp-lambda/framework/variables"

	"github.com/aws/aws-lambda-go/events"
	"github.com/aws/aws-sdk-go-v2/aws"
	"github.com/aws/aws-sdk-go-v2/feature/dynamodb/attributevalue"
	"github.com/aws/aws-sdk-go-v2/service/dynamodb"
	"github.com/aws/aws-sdk-go-v2/service/dynamodb/types"
	"github.com/google/uuid"
)

func todoIDFromPath(request events.APIGatewayV2HTTPRequest) string {
	id := strings.TrimSpace(request.PathParameters["id"])
	return id
}

func HandleListTodos(request events.APIGatewayV2HTTPRequest) (events.APIGatewayV2HTTPResponse, error) {
	userID := helpers.UserIDFromJWT(request)
	if userID == "" {
		return helpers.Unauthorized()
	}

	out, err := variables.Dynamo.Query(context.TODO(), &dynamodb.QueryInput{
		TableName:              aws.String(variables.TodosTableName),
		KeyConditionExpression: aws.String("userId = :uid"),
		ExpressionAttributeValues: map[string]types.AttributeValue{
			":uid": &types.AttributeValueMemberS{Value: userID},
		},
		ScanIndexForward: aws.Bool(false),
		Limit:            aws.Int32(50),
	})
	if err != nil {
		variables.Logger.Errorw("Query todos failed", "error", err)
		return helpers.CreateErrorResponse(http.StatusInternalServerError, "Failed to load todos", nil)
	}

	var todos []models.Todo
	if err := attributevalue.UnmarshalListOfMaps(out.Items, &todos); err != nil {
		variables.Logger.Errorw("Unmarshal todos failed", "error", err)
		return helpers.CreateErrorResponse(http.StatusInternalServerError, "Failed to load todos", nil)
	}

	return helpers.CreateJSONResponse(http.StatusOK, todos)
}

func HandleCreateTodo(request events.APIGatewayV2HTTPRequest) (events.APIGatewayV2HTTPResponse, error) {
	userID := helpers.UserIDFromJWT(request)
	if userID == "" {
		return helpers.Unauthorized()
	}

	var payload models.CreateTodoRequest
	if err := helpers.DecodeJSON(request.Body, &payload); err != nil {
		variables.Logger.Warnw("Invalid todo payload", "error", err)
		return helpers.CreateErrorResponse(http.StatusBadRequest, "Invalid JSON payload", err)
	}

	title := strings.TrimSpace(payload.Title)
	if title == "" {
		return helpers.CreateErrorResponse(http.StatusBadRequest, "title is required", nil)
	}

	todo := models.Todo{
		ID:        uuid.NewString(), // todoId
		Title:     title,
		Done:      false,
		CreatedAt: time.Now().UTC().Format(time.RFC3339),
		UserID:    userID,
	}

	item, err := attributevalue.MarshalMap(map[string]any{
		"userId":    todo.UserID,
		"todoId":    todo.ID,
		"title":     todo.Title,
		"done":      todo.Done,
		"createdAt": todo.CreatedAt,
	})
	if err != nil {
		variables.Logger.Errorw("Marshal todo failed", "error", err)
		return helpers.CreateErrorResponse(http.StatusInternalServerError, "Failed to create todo", nil)
	}

	if _, err := variables.Dynamo.PutItem(context.TODO(), &dynamodb.PutItemInput{
		TableName: aws.String(variables.TodosTableName),
		Item:      item,
	}); err != nil {
		variables.Logger.Errorw("Put todo failed", "error", err)
		return helpers.CreateErrorResponse(http.StatusInternalServerError, "Failed to create todo", nil)
	}

	return helpers.CreateJSONResponse(http.StatusCreated, todo)
}

func HandleUpdateTodo(request events.APIGatewayV2HTTPRequest) (events.APIGatewayV2HTTPResponse, error) {
	userID := helpers.UserIDFromJWT(request)
	if userID == "" {
		return helpers.Unauthorized()
	}
	todoID := todoIDFromPath(request)
	if todoID == "" {
		return helpers.CreateErrorResponse(http.StatusBadRequest, "todo id is required", nil)
	}

	var payload models.UpdateTodoRequest
	if err := helpers.DecodeJSON(request.Body, &payload); err != nil {
		return helpers.CreateErrorResponse(http.StatusBadRequest, "Invalid JSON payload", err)
	}
	title := strings.TrimSpace(payload.Title)
	if title == "" {
		return helpers.CreateErrorResponse(http.StatusBadRequest, "title is required", nil)
	}

	// Ensure record exists (and belongs to user) before overwriting.
	getOut, err := variables.Dynamo.GetItem(context.TODO(), &dynamodb.GetItemInput{
		TableName: aws.String(variables.TodosTableName),
		Key: map[string]types.AttributeValue{
			"userId": &types.AttributeValueMemberS{Value: userID},
			"todoId": &types.AttributeValueMemberS{Value: todoID},
		},
	})
	if err != nil {
		variables.Logger.Errorw("Get todo failed", "error", err)
		return helpers.CreateErrorResponse(http.StatusInternalServerError, "Failed to load todo", nil)
	}
	if getOut.Item == nil || len(getOut.Item) == 0 {
		return helpers.CreateErrorResponse(http.StatusNotFound, "Todo not found", nil)
	}

	var existing models.Todo
	if uerr := attributevalue.UnmarshalMap(getOut.Item, &existing); uerr != nil {
		variables.Logger.Errorw("Unmarshal todo failed", "error", uerr)
		return helpers.CreateErrorResponse(http.StatusInternalServerError, "Failed to load todo", nil)
	}

	updated := models.Todo{
		ID:        existing.ID,
		UserID:    existing.UserID,
		CreatedAt: existing.CreatedAt,
		Title:     title,
		Done:      payload.Done,
	}

	item, merr := attributevalue.MarshalMap(map[string]any{
		"userId":    updated.UserID,
		"todoId":    updated.ID,
		"title":     updated.Title,
		"done":      updated.Done,
		"createdAt": updated.CreatedAt,
	})
	if merr != nil {
		return helpers.CreateErrorResponse(http.StatusInternalServerError, "Failed to update todo", nil)
	}

	if _, err := variables.Dynamo.PutItem(context.TODO(), &dynamodb.PutItemInput{
		TableName: aws.String(variables.TodosTableName),
		Item:      item,
	}); err != nil {
		variables.Logger.Errorw("Put todo failed", "error", err)
		return helpers.CreateErrorResponse(http.StatusInternalServerError, "Failed to update todo", nil)
	}

	return helpers.CreateJSONResponse(http.StatusOK, updated)
}

func HandlePatchTodo(request events.APIGatewayV2HTTPRequest) (events.APIGatewayV2HTTPResponse, error) {
	userID := helpers.UserIDFromJWT(request)
	if userID == "" {
		return helpers.Unauthorized()
	}
	todoID := todoIDFromPath(request)
	if todoID == "" {
		return helpers.CreateErrorResponse(http.StatusBadRequest, "todo id is required", nil)
	}

	var payload models.PatchTodoRequest
	if err := helpers.DecodeJSON(request.Body, &payload); err != nil {
		return helpers.CreateErrorResponse(http.StatusBadRequest, "Invalid JSON payload", err)
	}

	updates := []string{}
	values := map[string]types.AttributeValue{}
	names := map[string]string{}

	if payload.Title != nil {
		title := strings.TrimSpace(*payload.Title)
		if title == "" {
			return helpers.CreateErrorResponse(http.StatusBadRequest, "title cannot be empty", nil)
		}
		names["#t"] = "title"
		values[":title"] = &types.AttributeValueMemberS{Value: title}
		updates = append(updates, "#t = :title")
	}
	if payload.Done != nil {
		names["#d"] = "done"
		values[":done"] = &types.AttributeValueMemberBOOL{Value: *payload.Done}
		updates = append(updates, "#d = :done")
	}
	if len(updates) == 0 {
		return helpers.CreateErrorResponse(http.StatusBadRequest, "No fields to update", nil)
	}

	out, err := variables.Dynamo.UpdateItem(context.TODO(), &dynamodb.UpdateItemInput{
		TableName: aws.String(variables.TodosTableName),
		Key: map[string]types.AttributeValue{
			"userId": &types.AttributeValueMemberS{Value: userID},
			"todoId": &types.AttributeValueMemberS{Value: todoID},
		},
		UpdateExpression:          aws.String("SET " + strings.Join(updates, ", ")),
		ExpressionAttributeNames:  names,
		ExpressionAttributeValues: values,
		ConditionExpression:       aws.String("attribute_exists(todoId)"),
		ReturnValues:              types.ReturnValueAllNew,
	})
	if err != nil {
		variables.Logger.Errorw("Update todo failed", "error", err)
		// If condition fails, Dynamo returns ConditionalCheckFailedException (treated as not found).
		return helpers.CreateErrorResponse(http.StatusNotFound, "Todo not found", nil)
	}

	var todo models.Todo
	if uerr := attributevalue.UnmarshalMap(out.Attributes, &todo); uerr != nil {
		variables.Logger.Errorw("Unmarshal updated todo failed", "error", uerr)
		return helpers.CreateErrorResponse(http.StatusInternalServerError, "Failed to load todo", nil)
	}

	return helpers.CreateJSONResponse(http.StatusOK, todo)
}

func HandleDeleteTodo(request events.APIGatewayV2HTTPRequest) (events.APIGatewayV2HTTPResponse, error) {
	userID := helpers.UserIDFromJWT(request)
	if userID == "" {
		return helpers.Unauthorized()
	}
	todoID := todoIDFromPath(request)
	if todoID == "" {
		return helpers.CreateErrorResponse(http.StatusBadRequest, "todo id is required", nil)
	}

	_, err := variables.Dynamo.DeleteItem(context.TODO(), &dynamodb.DeleteItemInput{
		TableName: aws.String(variables.TodosTableName),
		Key: map[string]types.AttributeValue{
			"userId": &types.AttributeValueMemberS{Value: userID},
			"todoId": &types.AttributeValueMemberS{Value: todoID},
		},
		ConditionExpression: aws.String("attribute_exists(todoId)"),
	})
	if err != nil {
		variables.Logger.Errorw("Delete todo failed", "error", err)
		return helpers.CreateErrorResponse(http.StatusNotFound, "Todo not found", nil)
	}

	return helpers.CreateJSONResponse(http.StatusOK, map[string]string{"status": "deleted"})
}
