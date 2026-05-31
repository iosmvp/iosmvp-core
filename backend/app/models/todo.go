package models

type Todo struct {
	ID        string `json:"id" dynamodbav:"todoId"`
	Title     string `json:"title"`
	Done      bool   `json:"done"`
	CreatedAt string `json:"createdAt"`
	UserID    string `json:"userId" dynamodbav:"userId"`
}

type CreateTodoRequest struct {
	Title string `json:"title"`
}

type UpdateTodoRequest struct {
	Title string `json:"title"`
	Done  bool   `json:"done"`
}

type PatchTodoRequest struct {
	Title *string `json:"title"`
	Done  *bool   `json:"done"`
}
