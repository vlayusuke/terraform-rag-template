# ================================================================================
# Local Values in audit
# ================================================================================

# ================================================================================
# Environment
# ================================================================================
locals {
  env             = "aud"
  repository_name = "vlayusuke"
  account_id      = data.aws_caller_identity.current.account_id
}


# ================================================================================
# AWS IAM
# ================================================================================
locals {
  iam_infra_group = "${local.project}-${local.env}-iam-infra-group"
}


# ================================================================================
# Amazon CloudWatch
# ================================================================================
locals {
  retention_in_days = 180

  lambda_functions = toset([
    aws_lambda_function.lambda_root_login_monitoring.function_name,
    aws_lambda_function.lambda_error.function_name,
    aws_lambda_function.lambda_security_notice.function_name,
    aws_lambda_function.lambda_log_error_alert_audit.function_name,
  ])
}


# ================================================================================
# AWS Lambda
# ================================================================================
locals {
  ssm_parameter_store_timeout_millis = 3000
}


# ================================================================================
# Amazon S3
# ================================================================================
locals {
  transition_days = 365
  expire_days     = 1827

  cloudtrail_s3_data_event_bucket_arns = toset([
    "arn:aws:s3:::${local.project}-dev-s3-github-backup-osaka-bucket",
    "arn:aws:s3:::${local.project}-stg-s3-github-backup-osaka-bucket",
    "arn:aws:s3:::${local.project}-prd-s3-github-backup-osaka-bucket",
  ])
}


# ================================================================================
# Regional AWS Config Log Buckets
# ================================================================================
locals {
  regional_config_bucket_names = {
    osaka    = "${local.project}-${local.env}-${local.account_id}-cfg-${local.dr_region}-logs"
    virginia = "${local.project}-${local.env}-${local.account_id}-cfg-${local.global_region}-logs"
  }
}
