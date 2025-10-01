resource "aws_s3_object" "lambda_package" {
  bucket = aws_s3_bucket.scripts_bucket.bucket
  key    = "lambda_package.zip"
  source = "${path.module}/../../lambda/lambda_package.zip"
  etag   = filemd5("${path.module}/../../lambda/lambda_package.zip")
}

resource "aws_lambda_function" "auto_decom" {
  function_name = "auto-decom-lambda"
  role          = aws_iam_role.lambda_exec.arn
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.11"

  s3_bucket = aws_s3_bucket.scripts_bucket.bucket
  s3_key    = aws_s3_object.lambda_package.key

  environment {
    variables = {
      REGION        = var.region
      IDLE_DAYS     = var.idle_days
      CPU_THRESHOLD = var.cpu_threshold
      NET_THRESHOLD = var.net_threshold
      DRY_RUN       = var.dry_run
      SNS_TOPIC_ARN = aws_sns_topic.notifications.arn
    }
  }
}

resource "aws_cloudwatch_event_rule" "schedule" {
  name                = "auto-decom-schedule"
  schedule_expression = "rate(24 hours)"
}

resource "aws_cloudwatch_event_target" "lambda_target" {
  rule      = aws_cloudwatch_event_rule.schedule.name
  target_id = "auto-decom-lambda"
  arn       = aws_lambda_function.auto_decom.arn
}

resource "aws_lambda_permission" "allow_cloudwatch" {
  statement_id  = "AllowExecutionFromCloudWatch"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.auto_decom.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.schedule.arn
}

# === SNS Topic and subscription ===
resource "aws_sns_topic" "notifications" {
  name = "auto-decom-notifications"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.notifications.arn
  protocol  = "email"
  endpoint  = var.notification_email
}
