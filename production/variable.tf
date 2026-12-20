# ================================================================================
# Slack & AWS Chatbot Settings
# ================================================================================
variable "hook_url_app" {
  type      = string
  sensitive = true
}

variable "slack_workspace_id" {
  sensitive = true
}

variable "slack_channel_id" {
  sensitive = true
}


# ================================================================================
# Amazon EC2 Bastion Settings
# ================================================================================
variable "aws_key_pub_bastion" {
  sensitive = true
}

variable "maintenance_ips" {
  sensitive = true
  default = [
    "192.168.0.1/32", # Example (IPv4)
  ]
}


# ================================================================================
# Amazon CloudFront Origin Header Values Settings
# ================================================================================
variable "cloudfront_origin_previous_header_values" {
  type      = list(string)
  sensitive = true
  default   = []

  validation {
    condition     = length(var.cloudfront_origin_previous_header_values) <= 1 && alltrue([for value in var.cloudfront_origin_previous_header_values : can(regex("^[A-Za-z0-9]{32,128}$", value))])
    error_message = "Specify at most one previous origin header value of 32 to 128 alphanumeric characters."
  }
}


# ================================================================================
# Amazon CloudFront Key-Value Store Settings
# ================================================================================
variable "basic_auth_username" {
  type      = string
  sensitive = true
}

variable "basic_auth_password" {
  type      = string
  sensitive = true
}


# ================================================================================
# Amazon Cognito Google OAuth Client Settings
# ================================================================================
variable "google_client_id" {
  type      = string
  sensitive = true
}

variable "google_client_secret" {
  type      = string
  sensitive = true
}
