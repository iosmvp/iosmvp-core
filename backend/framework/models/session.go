package models

type User struct {
	ID           string `json:"id" dynamodbav:"userId"`
	Email        string `json:"email" dynamodbav:"email"`
	Name         string `json:"name,omitempty" dynamodbav:"name,omitempty"`
	AuthProvider string `json:"authProvider,omitempty" dynamodbav:"authProvider,omitempty"`
	CreatedAt    string `json:"createdAt" dynamodbav:"createdAt"`
}

type MeResponse struct {
	User User `json:"user"`
}

type HealthResponse struct {
	Message   string `json:"message"`
	RequestID string `json:"requestId"`
}
