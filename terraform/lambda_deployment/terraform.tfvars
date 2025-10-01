region             = "us-east-1"
s3_bucket_name     = "auto-decom-scripts-bucket"
idle_days          = 2
cpu_threshold      = 1.0
net_threshold      = 1000000
dry_run            = true
notification_email = "you@example.com"
tags = {
  "id"             = "1119"
  "owner"          = "tcc"
  "teams"          = "Devops"
  "environment"    = "dev"
  "project"        = "a1"
  "create_by"      = "Terraform"
  "cloud_provider" = "aws"
}
