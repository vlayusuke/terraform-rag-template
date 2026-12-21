# ===============================================================================
# Amazon CloudFront Distribution
# ===============================================================================
resource "aws_cloudfront_distribution" "main" {
  enabled         = true
  is_ipv6_enabled = false
  http_version    = "http2and3"
  comment         = "${local.project}-${local.env} CloudFront Distribution"
  web_acl_id      = aws_wafv2_web_acl.main.arn

  aliases = [
    "${local.env}.${local.domain}",
  ]

  viewer_certificate {
    cloudfront_default_certificate = false
    acm_certificate_arn            = aws_acm_certificate.main_cloudfront.arn
    ssl_support_method             = "sni-only"
    minimum_protocol_version       = "TLSv1.2_2021"
  }

  origin {
    domain_name = aws_api_gateway_domain_name.response_api.regional_domain_name
    origin_id   = aws_api_gateway_rest_api.response_api.name

    custom_header {
      name  = "X-Origin-Verify"
      value = random_password.cloudfront_custom_header_value.result
    }

    custom_origin_config {
      http_port                = 80
      https_port               = 443
      origin_keepalive_timeout = 5
      origin_protocol_policy   = "https-only"
      origin_read_timeout      = 60
      origin_ssl_protocols = [
        "TLSv1.2",
      ]
    }
  }

  default_cache_behavior {
    allowed_methods = [
      "GET",
      "HEAD",
      "DELETE",
      "OPTIONS",
      "PATCH",
      "POST",
      "PUT",
    ]
    cached_methods = [
      "GET",
      "HEAD",
    ]

    compress               = false
    default_ttl            = 0
    max_ttl                = 0
    min_ttl                = 0
    smooth_streaming       = false
    target_origin_id       = aws_api_gateway_rest_api.response_api.name
    trusted_signers        = []
    viewer_protocol_policy = "allow-all"

    forwarded_values {
      query_string = false

      cookies {
        forward = "none"
      }

      headers = [
        "Access-Control-Request-Headers",
        "Access-Control-Request-Method",
        "Origin",
      ]
    }

    # If you need Basic Authentication, uncomment the following lines and the corresponding function association in the CloudFront distribution configuration.
    #     function_association {
    #       event_type   = "viewer-request"
    #       function_arn = aws_cloudfront_function.basic_auth.arn
    #     }
  }

  restrictions {
    geo_restriction {
      restriction_type = "whitelist"
      locations        = ["JP"]
    }
  }

  depends_on = [
    aws_acm_certificate_validation.main_cloudfront,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cft-distribution"
  }
}


# ===============================================================================
# CloudFront Function
# ===============================================================================
resource "aws_cloudfront_function" "basic_auth" {
  name    = "${local.project}-${local.env}-cft-fnc-basic-auth"
  runtime = "cloudfront-js-2.0"
  comment = "${local.project}-${local.env} CloudFront Function for basic authentication"
  publish = true
  code    = file("${path.module}/files/cloudfront_function/basic_auth.js")

  key_value_store_associations = [
    aws_cloudfront_key_value_store.basic_auth.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cft-fnc-basic-auth"
  }
}


# ===============================================================================
# CloudFront Key-Value Store
# ===============================================================================
resource "aws_cloudfront_key_value_store" "basic_auth" {
  name    = "${local.project}-${local.env}-cft-kvs-basic-auth"
  comment = "${local.project}-${local.env} CloudFront Key-Value Store for basic authentication"

  tags = {
    Name = "${local.project}-${local.env}-cft-kvs-basic-auth"
  }
}

resource "aws_cloudfrontkeyvaluestore_key" "basic_auth_username" {
  key_value_store_arn = aws_cloudfront_key_value_store.basic_auth.arn
  key                 = "basic_auth_username"
  value               = var.basic_auth_username
}

resource "aws_cloudfrontkeyvaluestore_key" "basic_auth_password" {
  key_value_store_arn = aws_cloudfront_key_value_store.basic_auth.arn
  key                 = "basic_auth_password"
  value               = var.basic_auth_password
}


# ===============================================================================
# Amazon CloudFront Custom Header Value Generation
# ===============================================================================
resource "random_password" "cloudfront_custom_header_value" {
  length  = 128
  lower   = true
  upper   = true
  numeric = true
  special = false
}
