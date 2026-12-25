# ===============================================================================
# AWS Config
# Reference: https://docs.aws.amazon.com/ja_jp/config/latest/developerguide/resource-config-reference.html
# ===============================================================================
resource "aws_config_configuration_recorder" "audit" {
  name     = "${local.project}-${local.env}-aws-cfg-recorder-audit"
  role_arn = aws_iam_role.config.arn

  recording_group {
    all_supported                 = true
    include_global_resource_types = true

    recording_strategy {
      use_only = "ALL_SUPPORTED_RESOURCE_TYPES"
    }
  }

  recording_mode {
    recording_frequency = "CONTINUOUS"
  }
}

resource "aws_config_delivery_channel" "audit" {
  name           = "${local.project}-${local.env}-aws-cfg-channel-audit"
  s3_bucket_name = aws_s3_bucket.config_logs.bucket
  sns_topic_arn  = aws_sns_topic.event_notifications_audit.arn

  snapshot_delivery_properties {
    delivery_frequency = "Six_Hours"
  }

  depends_on = [
    aws_config_configuration_recorder.audit,
    aws_iam_role_policy_attachment.config,
    aws_s3_bucket_policy.config_logs,
    aws_sns_topic.event_notifications_audit
  ]
}

resource "aws_config_configuration_recorder_status" "audit" {
  name       = aws_config_configuration_recorder.audit.name
  is_enabled = true

  depends_on = [
    aws_config_delivery_channel.audit,
  ]
}

resource "aws_cloudformation_stack" "operational_best_practices_for_cis" {
  name = "${local.project}-${local.env}-aws-cfg-operational-best-practices-for-cis"

  # commit: 9018e3a3003bde8d8898a2912de64cce39a20b80
  # https://github.com/awslabs/aws-config-rules/blob/master/aws-config-conformance-packs/Operational-Best-Practices-for-CIS.yaml
  template_body = file("./files/config-cloudformation/Operational-Best-Practices-for-CIS.yaml")

  depends_on = [
    aws_config_configuration_recorder.audit,
  ]
}

resource "aws_config_config_rule" "s3_bucket_server_side_encryption_enabled" {
  name = "${local.project}-${local.env}-aws-cfg-s3-bucket-sse-enabled"

  source {
    owner             = "AWS"
    source_identifier = "S3_BUCKET_SERVER_SIDE_ENCRYPTION_ENABLED"
  }

  depends_on = [
    aws_config_configuration_recorder.audit,
  ]
}

resource "aws_config_config_rule" "s3_bucket_versioning_enabled" {
  name = "${local.project}-${local.env}-aws-cfg-s3-bucket-versioning-enabled"

  source {
    owner             = "AWS"
    source_identifier = "S3_BUCKET_VERSIONING_ENABLED"
  }

  depends_on = [
    aws_config_configuration_recorder.audit,
  ]
}

resource "aws_config_config_rule" "rds_instance_public_access_check" {
  name = "${local.project}-${local.env}-aws-cfg-rds-instance-public-access-check"

  source {
    owner             = "AWS"
    source_identifier = "RDS_INSTANCE_PUBLIC_ACCESS_CHECK"
  }

  depends_on = [
    aws_config_configuration_recorder.audit,
  ]
}


# ===============================================================================
# AWS Config (ap-northeast-3)
# ===============================================================================
resource "aws_config_configuration_recorder" "audit_osaka" {
  provider = aws.osaka
  name     = "${local.project}-${local.env}-aws-cfg-recorder-audit-${local.dr_region}"
  role_arn = aws_iam_role.config.arn

  recording_group {
    all_supported                 = true
    include_global_resource_types = false

    recording_strategy {
      use_only = "ALL_SUPPORTED_RESOURCE_TYPES"
    }
  }

  recording_mode {
    recording_frequency = "CONTINUOUS"
  }

  depends_on = [
    aws_iam_role_policy_attachment.config,
    aws_iam_role_policy_attachment.config_to_aws_config_role,
  ]
}

resource "aws_config_delivery_channel" "audit_osaka" {
  provider       = aws.osaka
  name           = "${local.project}-${local.env}-aws-cfg-channel-audit-${local.dr_region}"
  s3_bucket_name = aws_s3_bucket.config_logs_osaka.bucket
  sns_topic_arn  = aws_sns_topic.notifications_osaka.arn

  snapshot_delivery_properties {
    delivery_frequency = "Six_Hours"
  }

  depends_on = [
    aws_config_configuration_recorder.audit_osaka,
    aws_s3_bucket_policy.config_logs_osaka,
    aws_sns_topic_policy.notifications_osaka,
  ]
}

resource "aws_config_configuration_recorder_status" "audit_osaka" {
  provider   = aws.osaka
  name       = aws_config_configuration_recorder.audit_osaka.name
  is_enabled = true

  depends_on = [
    aws_config_delivery_channel.audit_osaka,
  ]
}

resource "aws_cloudformation_stack" "operational_best_practices_for_cis_osaka" {
  provider      = aws.osaka
  name          = "${local.project}-${local.env}-aws-cfg-operational-best-practices-for-cis-${local.dr_region}"
  template_body = file("${path.module}/files/config-cloudformation/Operational-Best-Practices-for-CIS.yaml")

  depends_on = [
    aws_config_configuration_recorder.audit_osaka,
  ]
}

resource "aws_config_config_rule" "s3_bucket_server_side_encryption_enabled_osaka" {
  provider = aws.osaka
  name     = "${local.project}-${local.env}-aws-cfg-s3-bucket-sse-enabled-${local.dr_region}"

  source {
    owner             = "AWS"
    source_identifier = "S3_BUCKET_SERVER_SIDE_ENCRYPTION_ENABLED"
  }

  depends_on = [
    aws_config_configuration_recorder.audit_osaka,
  ]
}

resource "aws_config_config_rule" "s3_bucket_versioning_enabled_osaka" {
  provider = aws.osaka
  name     = "${local.project}-${local.env}-aws-cfg-s3-bucket-versioning-enabled-${local.dr_region}"

  source {
    owner             = "AWS"
    source_identifier = "S3_BUCKET_VERSIONING_ENABLED"
  }

  depends_on = [
    aws_config_configuration_recorder.audit_osaka,
  ]
}

resource "aws_config_config_rule" "rds_instance_public_access_check_osaka" {
  provider = aws.osaka
  name     = "${local.project}-${local.env}-aws-cfg-rds-instance-public-access-check-${local.dr_region}"

  source {
    owner             = "AWS"
    source_identifier = "RDS_INSTANCE_PUBLIC_ACCESS_CHECK"
  }

  depends_on = [
    aws_config_configuration_recorder.audit_osaka,
  ]
}


# ===============================================================================
# AWS Config (us-east-1)
# ===============================================================================
resource "aws_config_configuration_recorder" "audit_virginia" {
  provider = aws.virginia
  name     = "${local.project}-${local.env}-aws-cfg-recorder-audit-${local.global_region}"
  role_arn = aws_iam_role.config.arn

  recording_group {
    all_supported                 = true
    include_global_resource_types = false

    recording_strategy {
      use_only = "ALL_SUPPORTED_RESOURCE_TYPES"
    }
  }

  recording_mode {
    recording_frequency = "CONTINUOUS"
  }

  depends_on = [
    aws_iam_role_policy_attachment.config,
    aws_iam_role_policy_attachment.config_to_aws_config_role,
  ]
}

resource "aws_config_delivery_channel" "audit_virginia" {
  provider       = aws.virginia
  name           = "${local.project}-${local.env}-aws-cfg-channel-audit-${local.global_region}"
  s3_bucket_name = aws_s3_bucket.config_logs_virginia.bucket
  sns_topic_arn  = aws_sns_topic.notifications_virginia.arn

  snapshot_delivery_properties {
    delivery_frequency = "Six_Hours"
  }

  depends_on = [
    aws_config_configuration_recorder.audit_virginia,
    aws_s3_bucket_policy.config_logs_virginia,
    aws_sns_topic_policy.notifications_virginia,
  ]
}

resource "aws_config_configuration_recorder_status" "audit_virginia" {
  provider   = aws.virginia
  name       = aws_config_configuration_recorder.audit_virginia.name
  is_enabled = true

  depends_on = [
    aws_config_delivery_channel.audit_virginia,
  ]
}

resource "aws_cloudformation_stack" "operational_best_practices_for_cis_virginia" {
  provider      = aws.virginia
  name          = "${local.project}-${local.env}-aws-cfg-operational-best-practices-for-cis-${local.global_region}"
  template_body = file("${path.module}/files/config-cloudformation/Operational-Best-Practices-for-CIS.yaml")

  depends_on = [
    aws_config_configuration_recorder.audit_virginia,
  ]
}

resource "aws_config_config_rule" "s3_bucket_server_side_encryption_enabled_virginia" {
  provider = aws.virginia
  name     = "${local.project}-${local.env}-aws-cfg-s3-bucket-sse-enabled-${local.global_region}"

  source {
    owner             = "AWS"
    source_identifier = "S3_BUCKET_SERVER_SIDE_ENCRYPTION_ENABLED"
  }

  depends_on = [
    aws_config_configuration_recorder.audit_virginia,
  ]
}

resource "aws_config_config_rule" "s3_bucket_versioning_enabled_virginia" {
  provider = aws.virginia
  name     = "${local.project}-${local.env}-aws-cfg-s3-bucket-versioning-enabled-${local.global_region}"

  source {
    owner             = "AWS"
    source_identifier = "S3_BUCKET_VERSIONING_ENABLED"
  }

  depends_on = [
    aws_config_configuration_recorder.audit_virginia,
  ]
}

resource "aws_config_config_rule" "rds_instance_public_access_check_virginia" {
  provider = aws.virginia
  name     = "${local.project}-${local.env}-aws-cfg-rds-instance-public-access-check-${local.global_region}"

  source {
    owner             = "AWS"
    source_identifier = "RDS_INSTANCE_PUBLIC_ACCESS_CHECK"
  }

  depends_on = [
    aws_config_configuration_recorder.audit_virginia,
  ]
}
