variable "lambda_name" {
  description = "Name of the Lambda function"
  type        = string
  default     = "SnsToSlack"
}

variable "lambda_description" {
  description = "Lambda description"
  type        = string
  default     = "Sends a message sent to an SNS topic to Slack."
}

variable "lambda_timeout" {
  description = "Timeout for Lambda function"
  type        = number
  default     = 120
}

variable "lambda_memory" {
  description = "Memory allocated to Lambda function, 128MB to 3,008MB in 64MB increments"
  type        = number
  default     = 128
}

variable "lambda_runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "python3.12"
}

variable "slack_webhook_url_parameter" {
  description = "Slack Webhook URL SSM Parameter."
  type        = string
}

variable "slack_channel" {
  description = "Name of the Slack channel to send messages to. DO NOT include the # sign."
  type        = string
}

variable "slack_username" {
  description = "Displayed username of the posted message."
  type        = string
}

variable "slack_icon" {
  description = "Displayed icon used by Slack for the message."
  type        = string
}

variable "slack_alarm_emoji" {
  description = "Emoji used by Slack for a CloudWatch ALARM message."
  type        = string
  default     = ":large_red_square:"
}

variable "slack_warn_emoji" {
  description = "Emoji used by Slack for a Lambda WARN message."
  type        = string
  default     = ":large_orange_square:"
}

variable "slack_notice_emoji" {
  description = "Emoji used by Slack for a Lambda NOTICE message."
  type        = string
  default     = ":large_yellow_square:"
}

variable "slack_ok_emoji" {
  description = "Emoji used by Slack for a CloudWatch OK message."
  type        = string
  default     = ":large_green_square:"
}

variable "slack_topic_arn" {
  description = "ARN of the SNS topic for the Lambda to subscribe to."
  type        = string
}

variable "cloudwatch_retention_days" {
  type        = number
  description = <<EOM
Number of days to retain CloudWatch Logs for any Log Groups defined in this module.
Defaults to 30 for non-prod accounts/environments and 3653 (10y) for prod/ATO-boundary accounts/environments.
EOM
  default     = 30

  validation {
    condition = contains(
      [0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653],
      var.cloudwatch_retention_days
    )
    error_message = <<EOM
The log retention period must be one of the following values:
0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, or 3653.
EOM
  }
}
