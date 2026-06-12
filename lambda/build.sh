#!/usr/bin/env bash
# Compile the Go handler for AWS Lambda (provided.al2023, arm64) and zip it.
# Run this before `terraform apply` with enable_lambda = true.
set -e
cd "$(dirname "$0")"
go mod tidy
GOOS=linux GOARCH=arm64 CGO_ENABLED=0 go build -tags lambda.norpc -o bootstrap .
zip -j function.zip bootstrap
echo "built lambda/function.zip"
