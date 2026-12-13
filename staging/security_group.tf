# ===============================================================================
# Security Group for VPC Endpoint (AWS Systems Manager)
# ===============================================================================
resource "aws_security_group" "vpce_ssm" {
  name        = "${local.project}-${local.env}-sgr-vpce-ssm"
  description = "Security Group for AWS Systems Manager VPC Endpoint"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow HTTPS traffic from VPC Security Group"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [
      aws_vpc.main.cidr_block,
    ]
  }

  egress {
    from_port = 0
    to_port   = 0
    protocol  = "-1"
    cidr_blocks = [
      local.default_gateway_cidr,
    ]
  }

  tags = {
    Name = "${local.project}-${local.env}-sgr-vpce-ssm"
  }
}


# ===============================================================================
# Security Group for VPC Endpoint (Amazon SNS)
# ===============================================================================
resource "aws_security_group" "vpce_sns" {
  name        = "${local.project}-${local.env}-sgr-vpce-sns"
  description = "Security Group for Amazon SNS VPC EndPoint"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow HTTPS traffic from VPC Security Group"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [
      aws_vpc.main.cidr_block,
    ]
  }

  egress {
    from_port = 0
    to_port   = 0
    protocol  = "-1"
    cidr_blocks = [
      local.default_gateway_cidr,
    ]
  }

  tags = {
    Name = "${local.project}-${local.env}-sgr-vpce-sns"
  }
}


# ===============================================================================
# Security Group for VPC Endpoint (Amazon CloudWatch Logs)
# ===============================================================================
resource "aws_security_group" "vpce_cloudwatch_logs" {
  name        = "${local.project}-${local.env}-sgr-vpce-cloudwatch-logs"
  description = "Security Group for Amazon CloudWatch Logs VPC EndPoint"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow HTTPS traffic from EC2 Bastion and EC2 Instance Connect Endpoint"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    security_groups = [
      aws_security_group.bastion.id,
      aws_security_group.eic.id,
    ]
  }

  egress {
    from_port = 0
    to_port   = 0
    protocol  = "-1"
    cidr_blocks = [
      local.default_gateway_cidr,
    ]
  }

  tags = {
    Name = "${local.project}-${local.env}-sgr-vpce-cloudwatch-logs"
  }
}


# ===============================================================================
# Security Group for VPC Endpoint (AWS Secrets Manager)
# ===============================================================================
resource "aws_security_group" "vpce_secretsmanager" {
  name        = "${local.project}-${local.env}-sgr-vpce-secretsmanager"
  description = "Security Group for AWS Secrets Manager VPC EndPoint"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow HTTPS traffic from EC2 Bastion and EC2 Instance Connect Endpoint"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    security_groups = [
      aws_security_group.bastion.id,
      aws_security_group.eic.id,
    ]
  }

  egress {
    from_port = 0
    to_port   = 0
    protocol  = "-1"
    cidr_blocks = [
      local.default_gateway_cidr,
    ]
  }

  tags = {
    Name = "${local.project}-${local.env}-sgr-vpce-secretsmanager"
  }
}


# ===============================================================================
# Security Group for Amazon EC2 (Bastion)
# ===============================================================================
resource "aws_security_group" "bastion" {
  name        = "${local.project}-${local.env}-sgr-ec2-bastion"
  description = "Security Group for ${local.project}-${local.env} Bastion"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow SSH traffic from Maintenance IPs"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [
      for ip in var.maintenance_ips :
      ip
    ]
  }

  egress {
    from_port = 0
    to_port   = 0
    protocol  = "-1"
    cidr_blocks = [
      local.default_gateway_cidr,
    ]
  }

  tags = {
    Name = "${local.project}-${local.env}-sgr-ec2-bastion"
  }
}


# ===============================================================================
# Security Group for AWS Lambda
# ===============================================================================
resource "aws_security_group" "lambda" {
  name        = "${local.project}-${local.env}-sgr-lambda"
  description = "Security Group for AWS Lambda functions"
  vpc_id      = aws_vpc.main.id

  egress {
    from_port = 0
    to_port   = 65535
    protocol  = "tcp"
    cidr_blocks = [
      local.default_gateway_cidr,
    ]
  }

  tags = {
    Name = "${local.project}-${local.env}-sgr-lambda"
  }
}


# ===============================================================================
# Security Group for Amazon Aurora Serverless v2
# ===============================================================================
resource "aws_security_group" "rds" {
  name        = "${local.project}-${local.env}-sgr-rds"
  description = "Security Group for ${local.project}-${local.env} Amazon Aurora Serverless v2"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow PostgreSQL traffic from Lambda functions"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    security_groups = [
      aws_security_group.lambda.id,
    ]
  }

  ingress {
    description = "Allow PostgreSQL traffic from Amazon EC2 Bastion Instance Security Group"
    protocol    = "tcp"
    from_port   = 5432
    to_port     = 5432
    security_groups = [
      aws_security_group.bastion.id,
    ]
  }

  ingress {
    description = "Allow SSH traffic from Amazon EC2 Bastion Instance Security Group"
    protocol    = "tcp"
    from_port   = 22
    to_port     = 22
    security_groups = [
      aws_security_group.bastion.id,
    ]
  }

  ingress {
    description = "Allow PostgreSQL traffic from Amazon EC2 Instance Connect Endpoint Security Group"
    protocol    = "tcp"
    from_port   = 5432
    to_port     = 5432
    security_groups = [
      aws_security_group.eic.id,
    ]
  }

  ingress {
    description = "Allow SSH traffic from Amazon EC2 Instance Connect Endpoint Security Group"
    protocol    = "tcp"
    from_port   = 22
    to_port     = 22
    security_groups = [
      aws_security_group.eic.id,
    ]
  }

  egress {
    from_port = 0
    to_port   = 0
    protocol  = "-1"
    cidr_blocks = [
      local.default_gateway_cidr,
    ]
  }

  tags = {
    Name = "${local.project}-${local.env}-sgr-rds"
  }
}


# ================================================================================
# Security Group for EC2 Instance Connect Endpoint
# ================================================================================
resource "aws_security_group" "eic" {
  name        = "${local.project}-${local.env}-sgr-eic"
  description = "Security Group for ${local.project}-${local.env} EC2 Instance Connect Endpoint"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow SSH traffic from Maintenance IPs"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [
      for ip in var.maintenance_ips :
      ip
    ]
  }

  egress {
    from_port = 0
    to_port   = 0
    protocol  = "-1"
    cidr_blocks = [
      local.default_gateway_cidr,
    ]
  }

  tags = {
    Name = "${local.project}-${local.env}-sgr-eic"
  }
}
