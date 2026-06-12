# Week 2: a Go service on Lambda behind a public Function URL, plus an on-demand
# DynamoDB table. Gated by enable_lambda so Week 1 stays budget+S3 only.
# Run lambda/build.sh first to produce lambda/function.zip.

resource "aws_iam_role" "lambda" {
  count = var.enable_lambda ? 1 : 0
  name  = "${var.project}-lambda"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  count      = var.enable_lambda ? 1 : 0
  role       = aws_iam_role.lambda[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_dynamodb_table" "lab" {
  count        = var.enable_lambda ? 1 : 0
  name         = "${var.project}-table"
  billing_mode = "PAY_PER_REQUEST" # on-demand = no idle cost
  hash_key     = "id"
  attribute {
    name = "id"
    type = "S"
  }
}

resource "aws_lambda_function" "service" {
  count            = var.enable_lambda ? 1 : 0
  function_name    = "${var.project}-service"
  role             = aws_iam_role.lambda[0].arn
  runtime          = "provided.al2023"
  handler          = "bootstrap"
  architectures    = ["arm64"]
  filename         = "${path.module}/lambda/function.zip"
  source_code_hash = filebase64sha256("${path.module}/lambda/function.zip")
  timeout          = 10
  environment {
    variables = { TABLE_NAME = aws_dynamodb_table.lab[0].name }
  }
}

resource "aws_lambda_function_url" "service" {
  count              = var.enable_lambda ? 1 : 0
  function_name      = aws_lambda_function.service[0].function_name
  authorization_type = "NONE" # public demo endpoint; use AWS_IAM for anything real
}

output "lambda_url" {
  value       = var.enable_lambda ? aws_lambda_function_url.service[0].function_url : null
  description = "Public HTTPS endpoint for the Go service (when enable_lambda = true)."
}
