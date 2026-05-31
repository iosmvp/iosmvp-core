package helpers

import (
	"encoding/json"
	"net/http"

	"mvp-lambda/framework/variables"

	"github.com/aws/aws-lambda-go/events"
)

func CreateJSONResponse(statusCode int, body any) (events.APIGatewayV2HTTPResponse, error) {
	jsonBody, err := json.Marshal(body)
	if err != nil {
		variables.Logger.Errorw("Error marshaling JSON", "error", err)
		return events.APIGatewayV2HTTPResponse{}, err
	}

	return events.APIGatewayV2HTTPResponse{
		StatusCode: statusCode,
		Body:       string(jsonBody),
		Headers: map[string]string{
			"Content-Type":                 "application/json; charset=utf-8",
			"Access-Control-Allow-Origin":  "*",
			"Access-Control-Allow-Headers": "*",
			"Access-Control-Allow-Methods": "*",
		},
	}, nil
}

func CreateErrorResponse(statusCode int, message string, err error) (events.APIGatewayV2HTTPResponse, error) {
	errorMessage := message
	if err != nil && statusCode < 500 {
		errorMessage += ": " + err.Error()
	}
	return CreateJSONResponse(statusCode, map[string]string{"message": errorMessage})
}

func Unauthorized() (events.APIGatewayV2HTTPResponse, error) {
	return CreateErrorResponse(http.StatusUnauthorized, "Unauthorized", nil)
}

func Forbidden() (events.APIGatewayV2HTTPResponse, error) {
	return CreateErrorResponse(http.StatusForbidden, "Forbidden", nil)
}

func MethodNotAllowed() (events.APIGatewayV2HTTPResponse, error) {
	return CreateErrorResponse(http.StatusMethodNotAllowed, "Method not allowed", nil)
}

func NotFound() (events.APIGatewayV2HTTPResponse, error) {
	return CreateErrorResponse(http.StatusNotFound, "Not found", nil)
}

func DecodeJSON(body string, target any) error {
	return json.Unmarshal([]byte(body), target)
}
