package helpers

import (
	"strings"

	"github.com/aws/aws-lambda-go/events"
)

// UserIDFromJWT returns the Cognito subject ("sub") from API Gateway HTTP API JWT authorizer claims.
//
// Note: API Gateway handles JWT validation when the route is protected with the authorizer.
func UserIDFromJWT(request events.APIGatewayV2HTTPRequest) string {
	sub := ""
	if request.RequestContext.Authorizer.JWT.Claims != nil {
		sub = request.RequestContext.Authorizer.JWT.Claims["sub"]
	}
	return strings.TrimSpace(sub)
}

func EmailFromJWT(request events.APIGatewayV2HTTPRequest) string {
	email := ""
	if request.RequestContext.Authorizer.JWT.Claims != nil {
		email = request.RequestContext.Authorizer.JWT.Claims["email"]
	}
	return strings.TrimSpace(email)
}
