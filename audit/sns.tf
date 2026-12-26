# ===============================================================================
# Amazon SNS Topic for Audit Event Notification
# ===============================================================================
resource "aws_sns_topic" "event_notifications_audit" {
  name                             = "${local.project}-${local.env}-sns-event-notifications"
  lambda_failure_feedback_role_arn = aws_iam_role.lambda_cloudwatch_audit.arn
  lambda_success_feedback_role_arn = aws_iam_role.lambda_cloudwatch_audit.arn

  delivery_policy = jsonencode({
    "http" : {
      "defaultHealthyRetryPolicy" : {
        "minDelayTarget" : 20,
        "maxDelayTarget" : 20,
        "numRetries" : 3,
        "numMaxDelayRetries" : 0,
        "numNoDelayRetries" : 0,
        "numMinDelayRetries" : 0,
        "backoffFunction" : "linear"
      },
      "disableSubscriptionOverrides" : false
    }
  })

  tags = {
    Name = "${local.project}-${local.env}-sns-event-notifications"
  }
}

resource "aws_sns_topic_policy" "event_notifications_audit" {
  arn    = aws_sns_topic.event_notifications_audit.arn
  policy = data.aws_iam_policy_document.event_notifications_audit.json
}

data "aws_iam_policy_document" "event_notifications_audit" {
  statement {
    sid    = "SNSAccess"
    effect = "Allow"
    actions = [
      "sns:GetTopicAttributes",
      "sns:SetTopicAttributes",
      "sns:AddPermission",
      "sns:RemovePermission",
      "sns:DeleteTopic",
      "sns:Subscribe",
      "sns:ListSubscriptionsByTopic",
      "sns:Receive",
    ]
    resources = [
      aws_sns_topic.event_notifications_audit.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }
  }

  statement {
    sid    = "SNSPublish"
    effect = "Allow"
    actions = [
      "sns:Publish",
    ]
    resources = [
      aws_sns_topic.event_notifications_audit.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "cloudtrail.amazonaws.com",
        "events.amazonaws.com",
        "config.amazonaws.com",
        "chatbot.amazonaws.com",
      ]
    }
  }
}


# ===============================================================================
# Amazon SNS Topic for AWS Config Notification to Slack
# ===============================================================================
resource "aws_sns_topic" "config_notifications" {
  name                             = "${local.project}-${local.env}-sns-config-notifications"
  lambda_failure_feedback_role_arn = aws_iam_role.lambda_cloudwatch_audit.arn
  lambda_success_feedback_role_arn = aws_iam_role.lambda_cloudwatch_audit.arn

  tags = {
    Name = "${local.project}-${local.env}-sns-config-notifications"
  }
}

resource "aws_sns_topic_policy" "config_notifications_policy" {
  arn    = aws_sns_topic.config_notifications.arn
  policy = data.aws_iam_policy_document.config_notifications_policy.json
}

data "aws_iam_policy_document" "config_notifications_policy" {
  statement {
    sid    = "SNSAccess"
    effect = "Allow"
    actions = [
      "sns:GetTopicAttributes",
      "sns:SetTopicAttributes",
      "sns:AddPermission",
      "sns:RemovePermission",
      "sns:DeleteTopic",
      "sns:Subscribe",
      "sns:ListSubscriptionsByTopic",
      "sns:Receive",
    ]
    resources = [
      aws_sns_topic.config_notifications.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }
  }

  statement {
    sid    = "SNSPublish"
    effect = "Allow"
    actions = [
      "sns:Publish",
    ]
    resources = [
      aws_sns_topic.config_notifications.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "events.amazonaws.com",
        "config.amazonaws.com",
        "chatbot.amazonaws.com",
      ]
    }
  }
}


# ===============================================================================
# Amazon SNS Topic for Audit Event Notification (ap-northeast-3)
# ===============================================================================
resource "aws_sns_topic" "notifications_osaka" {
  provider = aws.osaka
  name     = "${local.project}-${local.env}-${local.dr_region}-sns-security-notifications"

  tags = {
    Name = "${local.project}-${local.env}-${local.dr_region}-sns-security-notifications"
  }
}

resource "aws_sns_topic_policy" "notifications_osaka" {
  provider = aws.osaka
  arn      = aws_sns_topic.notifications_osaka.arn
  policy   = data.aws_iam_policy_document.notifications_osaka.json
}

data "aws_iam_policy_document" "notifications_osaka" {
  provider = aws.osaka
  statement {
    sid    = "AccountAccess"
    effect = "Allow"
    actions = [
      "sns:GetTopicAttributes",
      "sns:ListSubscriptionsByTopic",
      "sns:Subscribe",
    ]
    resources = [
      aws_sns_topic.notifications_osaka.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }
  }

  statement {
    sid    = "EventBridgePublish"
    effect = "Allow"
    actions = [
      "sns:Publish",
    ]
    resources = [
      aws_sns_topic.notifications_osaka.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "events.amazonaws.com",
      ]
    }

    condition {
      test     = "ArnLike"
      variable = "AWS:SourceArn"
      values = [
        "arn:aws:events:${local.dr_region}:${data.aws_caller_identity.current.account_id}:rule/${local.project}-${local.env}-*",
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceAccount"
      values = [
        data.aws_caller_identity.current.account_id,
      ]
    }
  }

  statement {
    sid    = "AWSConfigPublish"
    effect = "Allow"
    actions = [
      "sns:Publish",
    ]
    resources = [
      aws_sns_topic.notifications_osaka.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "config.amazonaws.com",
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceAccount"
      values = [
        data.aws_caller_identity.current.account_id,
      ]
    }
  }
}


# ===============================================================================
# Amazon SNS Topic for Audit Event Notification (us-east-1)
# ===============================================================================
resource "aws_sns_topic" "notifications_virginia" {
  provider = aws.virginia
  name     = "${local.project}-${local.env}-${local.global_region}-sns-security-notifications"

  tags = {
    Name = "${local.project}-${local.env}-${local.global_region}-sns-security-notifications"
  }
}

resource "aws_sns_topic_policy" "notifications_virginia" {
  provider = aws.virginia
  arn      = aws_sns_topic.notifications_virginia.arn
  policy   = data.aws_iam_policy_document.notifications_virginia.json
}

data "aws_iam_policy_document" "notifications_virginia" {
  provider = aws.virginia
  statement {
    sid    = "AccountAccess"
    effect = "Allow"
    actions = [
      "sns:GetTopicAttributes",
      "sns:ListSubscriptionsByTopic",
      "sns:Subscribe",
    ]
    resources = [
      aws_sns_topic.notifications_virginia.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }
  }

  statement {
    sid    = "EventBridgePublish"
    effect = "Allow"
    actions = [
      "sns:Publish",
    ]
    resources = [
      aws_sns_topic.notifications_virginia.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "events.amazonaws.com",
      ]
    }

    condition {
      test     = "ArnLike"
      variable = "AWS:SourceArn"
      values = [
        "arn:aws:events:${local.global_region}:${data.aws_caller_identity.current.account_id}:rule/${local.project}-${local.env}-*",
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceAccount"
      values = [
        data.aws_caller_identity.current.account_id,
      ]
    }
  }

  statement {
    sid    = "AWSConfigPublish"
    effect = "Allow"
    actions = [
      "sns:Publish",
    ]
    resources = [
      aws_sns_topic.notifications_virginia.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "config.amazonaws.com",
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceAccount"
      values = [
        data.aws_caller_identity.current.account_id,
      ]
    }
  }
}
