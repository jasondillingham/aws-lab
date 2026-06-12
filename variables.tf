variable "region" {
  type        = string
  default     = "us-east-1"
  description = "AWS region."
}

variable "project" {
  type        = string
  default     = "aws-lab"
  description = "Name prefix + tag for everything."
}

variable "budget_limit_usd" {
  type        = number
  default     = 5
  description = "Monthly budget ceiling; alerts fire at 80% and 100%."
}

variable "alert_email" {
  type        = string
  description = "Email address for budget alerts (required)."
}

variable "enable_lambda" {
  type        = bool
  default     = false
  description = "Week 2: flip to true (after lambda/build.sh) to deploy the Go service + DynamoDB."
}
