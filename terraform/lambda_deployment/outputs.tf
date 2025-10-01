output "lambda_name" {
  value = aws_lambda_function.auto_decom.function_name
}

output "s3_bucket" {
  value = aws_s3_bucket.scripts_bucket.bucket
}

output "lambda_env_vars" {
  value = {
    REGION        = var.region
    IDLE_DAYS     = var.idle_days
    CPU_THRESHOLD = var.cpu_threshold
    NET_THRESHOLD = var.net_threshold
    DRY_RUN       = var.dry_run
  }
}
