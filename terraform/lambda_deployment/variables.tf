variable "region" {
  description = "AWS region"
  default     = "us-east-1"
}

variable "s3_bucket_name" {
  description = "S3 bucket to store Lambda package"
  default     = "auto-decom-scripts-bucket"
}

variable "idle_days" {
  description = "Number of days to consider an instance idle"
  default     = 2
}

variable "cpu_threshold" {
  description = "CPU utilization threshold (%) to consider idle"
  default     = 1.0
}

variable "net_threshold" {
  description = "Network in/out threshold (bytes) to consider idle"
  default     = 1000000
}

variable "dry_run" {
  description = "Whether to run in DRY RUN mode"
  default     = true
}

variable "notification_email" {
  description = "Email address to receive SNS notifications"
  type        = string
  default     = "you@example.com" # replace with your actual email
}

variable "tags" {
  type = map(any)
  default = {
    "id"             = "1119"
    "owner"          = "tcc"
    "teams"          = "Devops"
    "environment"    = "dev"
    "project"        = "a1"
    "create_by"      = "Terraform"
    "cloud_provider" = "aws"
  }
}