# ================================================================================
# Amazon Cognito User Pool Configuration
# ================================================================================
resource "aws_cognito_user_pool" "main" {
  name = "${local.project}-${local.env}-cgt-user-pool"

  auto_verified_attributes = [
    "email",
  ]

  password_policy {
    minimum_length    = 12
    require_numbers   = true
    require_symbols   = true
    require_uppercase = true
    require_lowercase = true
  }

  mfa_configuration = "OPTIONAL"

  device_configuration {
    challenge_required_on_new_device      = true
    device_only_remembered_on_user_prompt = false
  }

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  tags = {
    Name = "${local.project}-${local.env}-cgt-user-pool"
  }
}

resource "aws_cognito_user_pool_domain" "main" {
  domain       = local.domain
  user_pool_id = aws_cognito_user_pool.main.id
}

resource "aws_cognito_user_pool_client" "main" {
  name                                 = "${local.project}-${local.env}-cgt-client"
  user_pool_id                         = aws_cognito_user_pool.main.id
  allowed_oauth_flows_user_pool_client = true

  allowed_oauth_flows = [
    "code",
  ]

  allowed_oauth_scopes = [
    "email",
    "openid",
    "profile",
  ]

  supported_identity_providers = [
    "Google",
    "COGNITO",
  ]

  prevent_user_existence_errors = "ENABLED"

  explicit_auth_flows = [
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_USER_PASSWORD_AUTH",
  ]

  enable_token_revocation = true
  access_token_validity   = 1
  id_token_validity       = 1
  refresh_token_validity  = 30

  token_validity_units {
    access_token  = "hours"
    id_token      = "hours"
    refresh_token = "days"
  }

  callback_urls = [
    "https://${local.domain}/callback",
    "https://*.${local.domain}/callback",
  ]

  logout_urls = [
    "https://${local.domain}/logout",
    "https://*.${local.domain}/logout",
  ]
}


# ================================================================================
# Amazon Cognito Google Identity Provider Configuration
# Reference: https://docs.aws.amazon.com/ja_jp/cognito/latest/developerguide/google.html
# ================================================================================
resource "aws_cognito_identity_provider" "google" {
  user_pool_id  = aws_cognito_user_pool.main.id
  provider_name = "Google"
  provider_type = "Google"

  provider_details = {
    client_id        = var.google_client_id
    client_secret    = var.google_client_secret
    authorize_scopes = "profile email openid"
  }

  attribute_mapping = {
    email       = "email"
    name        = "name"
    picture     = "picture"
    given_name  = "given_name"
    family_name = "family_name"
  }
}


# ================================================================================
# Amazon Cognito Log Delivery Configuration
# ================================================================================
resource "aws_cognito_log_delivery_configuration" "main" {
  user_pool_id = aws_cognito_user_pool.main.id

  log_configurations {
    event_source = "userAuthEvents"
    log_level    = "ERROR"

    cloud_watch_logs_configuration {
      log_group_arn = aws_cloudwatch_log_group.cognito.arn
    }
  }
}
