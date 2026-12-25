# ===============================================================================
# Amazon GuardDuty Detector
# ===============================================================================
resource "aws_guardduty_detector" "audit" {
  enable                       = true
  finding_publishing_frequency = "SIX_HOURS"

  tags = {
    Name = "${local.project}-${local.env}-gdt-detector-audit"
  }
}


# ===============================================================================
# Amazon GuardDuty Detector Features
# ===============================================================================
resource "aws_guardduty_detector_feature" "s3_data_events" {
  detector_id = aws_guardduty_detector.audit.id
  name        = "S3_DATA_EVENTS"
  status      = "ENABLED"
}

resource "aws_guardduty_detector_feature" "ebs_malware_protection" {
  detector_id = aws_guardduty_detector.audit.id
  name        = "EBS_MALWARE_PROTECTION"
  status      = "ENABLED"
}

resource "aws_guardduty_detector_feature" "lambda_network_logs" {
  detector_id = aws_guardduty_detector.audit.id
  name        = "LAMBDA_NETWORK_LOGS"
  status      = "ENABLED"
}


# ===============================================================================
# Amazon GuardDuty Publishing Destination
# ===============================================================================
resource "aws_guardduty_publishing_destination" "audit" {
  detector_id      = aws_guardduty_detector.audit.id
  destination_arn  = aws_s3_bucket.guardduty_logs.arn
  kms_key_arn      = aws_kms_key.guardduty.arn
  destination_type = "S3"

  depends_on = [
    aws_s3_bucket.guardduty_logs,
    aws_s3_bucket_policy.guardduty_logs,
    aws_kms_key.guardduty,
  ]

  tags = {
    Name = "${local.project}-${local.env}-gdt-publishing-destination-audit"
  }
}


# ===============================================================================
# Amazon GuardDuty Detector (ap-northeast-3)
# ===============================================================================
resource "aws_guardduty_detector" "audit_osaka" {
  provider                     = aws.osaka
  enable                       = true
  finding_publishing_frequency = "SIX_HOURS"

  tags = {
    Name = "${local.project}-${local.env}-${local.dr_region}-gdt-detector"
  }
}


# ===============================================================================
# Amazon GuardDuty Detector Features (ap-northeast-3)
# ===============================================================================
resource "aws_guardduty_detector_feature" "s3_data_events_osaka" {
  provider    = aws.osaka
  detector_id = aws_guardduty_detector.audit_osaka.id
  name        = "S3_DATA_EVENTS"
  status      = "ENABLED"
}


# ===============================================================================
# Amazon GuardDuty Publishing Destination (ap-northeast-3)
# ===============================================================================
resource "aws_guardduty_publishing_destination" "audit_osaka" {
  provider         = aws.osaka
  detector_id      = aws_guardduty_detector.audit_osaka.id
  destination_arn  = aws_s3_bucket.guardduty_logs.arn
  kms_key_arn      = aws_kms_key.guardduty.arn
  destination_type = "S3"

  depends_on = [
    aws_guardduty_detector.audit_osaka,
    aws_s3_bucket.guardduty_logs,
    aws_kms_key.guardduty,
  ]

  tags = {
    Name = "${local.project}-${local.env}-${local.dr_region}-gdt-publishing-destination"
  }
}


# ===============================================================================
# Amazon GuardDuty Detector (us-east-1)
# ===============================================================================
resource "aws_guardduty_detector" "audit_virginia" {
  provider                     = aws.virginia
  enable                       = true
  finding_publishing_frequency = "SIX_HOURS"

  tags = {
    Name = "${local.project}-${local.env}-${local.global_region}-gdt-detector"
  }
}


# ===============================================================================
# Amazon GuardDuty Detector Features (us-east-1)
# ===============================================================================
resource "aws_guardduty_detector_feature" "s3_data_events_virginia" {
  provider    = aws.virginia
  detector_id = aws_guardduty_detector.audit_virginia.id
  name        = "S3_DATA_EVENTS"
  status      = "ENABLED"
}


# ===============================================================================
# Amazon GuardDuty Publishing Destination (us-east-1)
# ===============================================================================
resource "aws_guardduty_publishing_destination" "audit_virginia" {
  provider         = aws.virginia
  detector_id      = aws_guardduty_detector.audit_virginia.id
  destination_arn  = aws_s3_bucket.guardduty_logs.arn
  kms_key_arn      = aws_kms_key.guardduty.arn
  destination_type = "S3"

  depends_on = [
    aws_guardduty_detector.audit_virginia,
    aws_s3_bucket.guardduty_logs,
    aws_kms_key.guardduty,
  ]

  tags = {
    Name = "${local.project}-${local.env}-${local.global_region}-gdt-publishing-destination"
  }
}
