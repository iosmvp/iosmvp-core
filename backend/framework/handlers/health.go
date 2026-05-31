package handlers

import (
	"net/http"

	"mvp-lambda/framework/helpers"
	"mvp-lambda/framework/models"

	"github.com/aws/aws-lambda-go/events"
)

func HandleHealth(request events.APIGatewayV2HTTPRequest) (events.APIGatewayV2HTTPResponse, error) {
	requestID := request.RequestContext.RequestID
	if requestID == "" {
		requestID = "unknown"
	}

	return helpers.CreateJSONResponse(http.StatusOK, models.HealthResponse{
		Message:   "ok",
		RequestID: requestID,
	})
}
