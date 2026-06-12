# aws-lab

A minimal, **cost-guarded** AWS environment provisioned with Terraform — the
hands-on half of AWS Solutions Architect Associate (SAA-C03) prep, and a real
portfolio artifact. Deploys a Go service to Lambda behind a public Function URL,
plus S3 and an on-demand DynamoDB table.

Serverless-first, so idle cost is ~$0, with an AWS Budget + billing alert baked
in **as code** (the first thing that applies).

## Prereqs
- AWS account + an IAM **admin user (not root)**, MFA on, `aws configure` done
- Terraform >= 1.5, Go >= 1.22, `zip`

## Cost guardrails (read first)
- `budget_limit_usd` (default **$5**) creates an AWS Budget that emails you at 80% and 100%.
- Everything is serverless / on-demand: Lambda (free tier 1M req/mo), DynamoDB
  `PAY_PER_REQUEST`, S3 (5GB free). Idle cost ≈ $0.
- **NO** NAT Gateway, **NO** EKS, **NO** always-on EC2/RDS — the usual bill-spikers.
- `terraform destroy` when you're done for the day.

## Week 1 — apply the core (budget + S3)
```sh
cp terraform.tfvars.example terraform.tfvars   # set alert_email
terraform init
terraform plan
terraform apply
# ...poke around the console, see the bucket + budget...
terraform destroy
```

## Week 2 — turn on the Go service
```sh
./lambda/build.sh                              # compiles + zips the Go handler
# set enable_lambda = true in terraform.tfvars
terraform apply
curl "$(terraform output -raw lambda_url)"     # -> JSON hello from Lambda
terraform destroy
```

## Layout
- `versions.tf` / `variables.tf` — provider + input vars
- `main.tf` — provider, default tags, the budget, the S3 bucket
- `lambda.tf` — Go Lambda + Function URL + DynamoDB (gated by `enable_lambda`)
- `lambda/` — the Go handler + build script

## Notes
- The Lambda Function URL is `authorization_type = NONE` (public) for an easy demo
  `curl`. For anything real, switch to `AWS_IAM`.
- State is local (`terraform.tfstate`, gitignored). Fine for a lab; add an S3
  backend if you want remote state (good SAA exercise on its own).
