package main

import (
	"context"
	"encoding/json"
	"os"

	"github.com/aws/aws-lambda-go/events"
	"github.com/aws/aws-lambda-go/lambda"
)

// handler responds to a Lambda Function URL request with a small JSON payload.
// Grow this into something real (read/write the DynamoDB table named in TABLE_NAME).
func handler(ctx context.Context, req events.LambdaFunctionURLRequest) (events.LambdaFunctionURLResponse, error) {
	body, _ := json.Marshal(map[string]string{
		"message": "hello from aws-lab on AWS Lambda (Go, Terraform-provisioned)",
		"path":    req.RawPath,
		"table":   os.Getenv("TABLE_NAME"),
	})
	return events.LambdaFunctionURLResponse{
		StatusCode: 200,
		Headers:    map[string]string{"Content-Type": "application/json"},
		Body:       string(body),
	}, nil
}

func main() { lambda.Start(handler) }
