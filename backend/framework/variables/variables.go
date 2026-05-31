package variables

import (
	"os"

	"github.com/aws/aws-sdk-go-v2/service/cognitoidentityprovider"
	"github.com/aws/aws-sdk-go-v2/service/dynamodb"
	"go.uber.org/zap"
)

var (
	Logger *zap.SugaredLogger
	Dynamo *dynamodb.Client
	Cognito *cognitoidentityprovider.Client

	UsersTableName   string
	TodosTableName   string
	CognitoClientID   string
	CognitoUserPoolID string
)

func LoadEnv() {
	UsersTableName = os.Getenv("USERS_TABLE_NAME")
	TodosTableName = os.Getenv("TODOS_TABLE_NAME")
	CognitoClientID = os.Getenv("COGNITO_CLIENT_ID")
	CognitoUserPoolID = os.Getenv("COGNITO_USER_POOL_ID")
}
