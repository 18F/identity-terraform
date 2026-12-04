variable "region" {
  description = "AWS Region"
  type        = string
  default     = "us-west-2"
}

variable "env" {
  description = "Environment name"
  type        = string
}

variable "cf_stack_name" {
  description = "Stack name for SAM/Cloudformation."
  type        = string
}

variable "project_name" {
  description = "Codebuild project name"
  type        = string
}

variable "project_description" {
  description = "Codebuild project description"
  type        = string
}

# bucket that the SAM/Cloudformation template reside
variable "project_template_s3_bucket" {
  description = "Project template S3 bucket"
  type        = string
}

# key to the SAM/Cloudformation template
variable "project_template_object_key" {
  description = "Project template object key"
  type        = string
}

# bucket that the layers and function reside
variable "project_artifacts_s3_bucket" {
  description = "Project artifacts S3 bucket"
  type        = string
}

variable "parameter_application_functions" {
  description = "SSM Parameter for application functions list (if needed)"
  type        = string
  default     = "none"
}

variable "vpc_arn" {
  description = "VPC arn for functions that require vpc access"
  type        = string
}

variable "pipeline_failure_notification_arn" {
  description = "SNS topic arn for pipeline failure notification"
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
