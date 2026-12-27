# ===============================================================================
# AWS Lambda Function for CloudWatch log error alert audit
# ===============================================================================
resource "aws_lambda_function" "lambda_log_error_alert_audit" {
  function_name    = "aud-lmd-cwt-log-error-alert"
  description      = "AWS Lambda function for CloudWatch log error alert at audit environment"
  role             = aws_iam_role.lambda_cloudwatch_audit.arn
  handler          = "lambda_function.lambda_handler"
  filename         = data.archive_file.lambda_log_error_alert_audit.output_path
  source_code_hash = data.archive_file.lambda_log_error_alert_audit.output_base64sha256
  kms_key_arn      = aws_kms_key.lambda.arn
  runtime          = "python3.15"
  timeout          = 10
  memory_size      = 128

  architectures = [
    "arm64",
  ]

  logging_config {
    log_format = "Text"
    log_group  = aws_cloudwatch_log_group.lambda_log_error_alert_audit.name
  }

  environment {
    variables = {
      hook_url = var.audit_hook_url
    }
  }

  lifecycle {
    ignore_changes = [
      source_code_hash,
    ]
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_cloudwatch_audit,
    aws_kms_key.lambda,
  ]

  tags = {
    Name = "${local.project}-${local.env}-lmd-cwt-log-error-alert-audit"
  }
}

data "archive_file" "lambda_log_error_alert_audit" {
  type        = "zip"
  source_dir  = "${path.cwd}/files/lambda/log-error-alert-audit"
  output_path = "${path.module}/artifacts/log-error-alert-audit.zip"
}

resource "aws_lambda_permission" "lambda_cloudwatch_audit" {
  statement_id  = "AllowExecutionFromCloudTrailLogs"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.lambda_log_error_alert_audit.function_name
  principal     = "logs.${local.region}.amazonaws.com"
  source_arn    = "${aws_cloudwatch_log_group.cloudtrail.arn}:*"
}

resource "aws_lambda_permission" "lambda_sns_audit" {
  statement_id  = "AllowExecutionFromSNSLogs"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.lambda_log_error_alert_audit.function_name
  principal     = "logs.${local.region}.amazonaws.com"
  source_arn    = "${aws_cloudwatch_log_group.sns.arn}:*"
}


# ===============================================================================
# AWS Lambda Function for Root Login
# ===============================================================================
resource "aws_lambda_function" "lambda_root_login_monitoring" {
  function_name    = "aud-lmd-root-login-monitoring"
  description      = "AWS Lambda function for Root Login Monitoring at audit environment"
  role             = aws_iam_role.lambda_root_login_monitoring.arn
  handler          = "lambda_function.lambda_handler"
  filename         = data.archive_file.lambda_root_login_monitoring.output_path
  source_code_hash = data.archive_file.lambda_root_login_monitoring.output_base64sha256
  kms_key_arn      = aws_kms_key.lambda.arn
  runtime          = "python3.15"
  timeout          = 10
  memory_size      = 128

  architectures = [
    "arm64",
  ]

  logging_config {
    log_format = "Text"
    log_group  = aws_cloudwatch_log_group.lambda_root_login_monitoring.name
  }

  environment {
    variables = {
      account_name = local.project
      hook_url     = var.audit_hook_url
    }
  }

  lifecycle {
    ignore_changes = [
      source_code_hash,
    ]
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_root_login_monitoring,
    aws_kms_key.lambda,
  ]

  tags = {
    Name = "${local.project}-${local.env}-lmd-root-login-monitoring"
  }
}

data "archive_file" "lambda_root_login_monitoring" {
  type        = "zip"
  source_dir  = "${path.cwd}/files/lambda/root-login-monitoring"
  output_path = "${path.module}/artifacts/aud-lmd-lambda-root-login-monitoring.zip"
}

resource "aws_lambda_permission" "lambda_root_login_monitoring" {
  statement_id  = "AllowExecutionFromCloudTrailLogs"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.lambda_root_login_monitoring.function_name
  principal     = "logs.${local.region}.amazonaws.com"
  source_arn    = "${aws_cloudwatch_log_group.cloudtrail.arn}:*"
}


# ===============================================================================
# AWS Lambda Function for Lambda Error
# ===============================================================================
resource "aws_lambda_function" "lambda_error" {
  function_name    = "aud-lmd-lambda-error"
  description      = "AWS Lambda function for Lambda Error at audit environment"
  role             = aws_iam_role.lambda_error.arn
  handler          = "lambda_function.lambda_handler"
  filename         = data.archive_file.lambda_error.output_path
  source_code_hash = data.archive_file.lambda_error.output_base64sha256
  kms_key_arn      = aws_kms_key.lambda.arn
  runtime          = "python3.15"
  timeout          = 10
  memory_size      = 128

  architectures = [
    "arm64",
  ]

  logging_config {
    log_format = "Text"
    log_group  = aws_cloudwatch_log_group.lambda_error.name
  }

  environment {
    variables = {
      hook_url = var.audit_hook_url
    }
  }

  lifecycle {
    ignore_changes = [
      source_code_hash,
    ]
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_error,
    aws_kms_key.lambda,
  ]

  tags = {
    Name = "${local.project}-${local.env}-lmd-lambda-error"
  }
}

data "archive_file" "lambda_error" {
  type        = "zip"
  source_dir  = "${path.cwd}/files/lambda/lambda-error"
  output_path = "${path.module}/artifacts/aud-lmd-lambda-error.zip"
}

# ===============================================================================
# AWS Lambda Function for Security Notice
# ===============================================================================
resource "aws_lambda_function" "lambda_security_notice" {
  function_name    = "aud-lmd-security-notice"
  description      = "AWS Lambda function for Security Notice at audit environment"
  role             = aws_iam_role.lambda_security_notice.arn
  handler          = "lambda_function.lambda_handler"
  filename         = data.archive_file.lambda_security_notice.output_path
  source_code_hash = data.archive_file.lambda_security_notice.output_base64sha256
  kms_key_arn      = aws_kms_key.lambda.arn
  runtime          = "python3.15"
  timeout          = 10
  memory_size      = 128

  architectures = [
    "arm64",
  ]

  logging_config {
    log_format = "Text"
    log_group  = aws_cloudwatch_log_group.lambda_security_notice.name
  }

  environment {
    variables = {
      hook_url = var.audit_hook_url
    }
  }

  lifecycle {
    ignore_changes = [
      source_code_hash,
    ]
  }

  depends_on = [
    aws_iam_role_policy_attachment.security_notice,
    aws_kms_key.lambda,
  ]

  tags = {
    Name = "${local.project}-${local.env}-lmd-security-notice"
  }
}

data "archive_file" "lambda_security_notice" {
  type        = "zip"
  source_dir  = "${path.cwd}/files/lambda/lambda-security-notice"
  output_path = "${path.module}/artifacts/aud-lmd-lambda-security-notice.zip"
}
