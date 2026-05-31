package app

import (
	"net/http"
	"strings"

	"mvp-lambda/app/handlers"
	"mvp-lambda/framework/helpers"

	"github.com/aws/aws-lambda-go/events"
)

// TryHandle dispatches customer app routes. Add new feature routes here — not in main.go.
func TryHandle(
	method string,
	path string,
	request events.APIGatewayV2HTTPRequest,
) (events.APIGatewayV2HTTPResponse, error, bool) {
	switch path {
	case "/todos":
		switch method {
		case http.MethodGet:
			resp, err := handlers.HandleListTodos(request)
			return resp, err, true
		case http.MethodPost:
			resp, err := handlers.HandleCreateTodo(request)
			return resp, err, true
		default:
			resp, err := helpers.MethodNotAllowed()
			return resp, err, true
		}
	default:
		if strings.HasPrefix(path, "/todos/") {
			switch method {
			case http.MethodPut:
				resp, err := handlers.HandleUpdateTodo(request)
				return resp, err, true
			case http.MethodPatch:
				resp, err := handlers.HandlePatchTodo(request)
				return resp, err, true
			case http.MethodDelete:
				resp, err := handlers.HandleDeleteTodo(request)
				return resp, err, true
			default:
				resp, err := helpers.MethodNotAllowed()
				return resp, err, true
			}
		}
	}

	return events.APIGatewayV2HTTPResponse{}, nil, false
}
