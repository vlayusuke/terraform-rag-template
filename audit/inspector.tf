# ===============================================================================
# Amazon Inspector v2
# ===============================================================================
resource "aws_inspector2_enabler" "audit" {
  account_ids = [
    data.aws_caller_identity.current.account_id,
  ]

  resource_types = [
    "EC2",
    "LAMBDA",
    "LAMBDA_CODE",
  ]
}


# ===============================================================================
# Amazon Inspector v2 (ap-northeast-3)
# ===============================================================================
resource "aws_inspector2_enabler" "audit_osaka" {
  provider = aws.osaka
  account_ids = [
    data.aws_caller_identity.current.account_id,
  ]

  resource_types = [
    "EC2",
    "LAMBDA",
    "LAMBDA_CODE",
  ]
}


# ===============================================================================
# Amazon Inspector v2 (us-east-1)
# ===============================================================================
resource "aws_inspector2_enabler" "audit_virginia" {
  provider = aws.virginia
  account_ids = [
    data.aws_caller_identity.current.account_id,
  ]

  resource_types = [
    "EC2",
    "LAMBDA",
    "LAMBDA_CODE",
  ]
}
