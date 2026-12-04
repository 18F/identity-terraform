## basic CloudTrail settings

variable "trail_name" {
  type        = string
  description = "Name of the CloudTrail trail."
}

variable "enable_log_file_validation" {
  type        = bool
  description = "Whether log file integrity validation is enabled for the aws_cloudtrail.main resource."
  default     = true
}

variable "enable_logging" {
  type        = bool
  description = "Whether or not to enable logging for the aws_cloudtrail.main resource."
  default     = true
}

variable "include_global_service_events" {
  type        = bool
  description = "Whether the aws_cloudtrail.main resource is publishing events from global services (e.g. IAM) to logs."
  default     = false
}

variable "is_multi_region_trail" {
  type        = bool
  description = "Whether the aws_cloudtrail.main resource is created in the current region or in all regions."
  default     = false
}

variable "is_organization_trail" {
  type        = bool
  description = <<EOM
Whether the aws_cloudtrail.main resource is an AWS Organizations trail.
Can ONLY be created / set to 'true' in the master account for an organization.
EOM
  default     = false
}

## Event Selectors (use basic OR advanced, cannot use both!)

variable "basic_event_selectors" {
  type = list(object({
    include_management_events = bool
    read_write_type           = string
    excluded_sources          = optional(list(string))
    data_resources            = map(list(string))
  }))
  description = <<EOM
Map containing data on basic event selectors to configure for the aws_cloudtrail.main resource.
CANNOT be used in combination with var.advanced_event_selectors; only one may be selected.
Refer to commented-out default for an example of the structure to use.
EOM
  default     = []

  validation {
    condition = anytrue([
      length(var.advanced_event_selectors) == 0,
      length(var.basic_event_selectors) == 0
    ])
    error_message = "Cannot specify both basic_event_selectors and advanced_event_selectors"
  }
}

variable "advanced_event_selectors" {
  type = list(object({
    name          = string
    category      = string
    read_only     = optional(bool)
    error_code    = optional(string)
    resource_type = optional(string)
    fields = optional(map(object({
      equals          = optional(list(string))
      not_equals      = optional(list(string))
      ends_with       = optional(list(string))
      not_ends_with   = optional(list(string))
      not_starts_with = optional(list(string))
      starts_with     = optional(list(string))
    })))
  }))

  description = <<EOM
Map containing data on advanced event selectors to configure for the aws_cloudtrail.main resource.
CANNOT be used in combination with var.basic_event_selectors; only one may be selected.
Refer to commented-out defaults for an example of the structure to use.
EOM
  default     = []
}

## KMS

variable "kms_deletion_window" {
  type        = number
  description = "Waiting period (days) before aws_kms_key.cloudtrail is deleted, if ScheduleKeyDeletion is performed."
  default     = 7
}

variable "kms_enable_rotation" {
  type        = bool
  description = "Whether or not to enable automatic rotation of the aws_kms_key.cloudtrail resource."
  default     = true
}

variable "kms_regions" {
  type        = list(string)
  description = "List of regions to create replica KMS keys for the aws_kms_key.cloudtrail resource."
  default     = []
}

variable "kms_rotation_period" {
  type        = number
  description = "Period of time (days) between key rotations of the aws_kms_key.cloudtrail resource."
  default     = 90
}

## S3

variable "s3_bucket_key_enabled" {
  type        = bool
  description = "Whether or not to use a Bucket Key for the S3 bucket in this module."
  default     = false
}

variable "s3_blocked_encryption_types" {
  type        = list(string)
  description = "Single-item list of SSE types to block for object uploads to the S3 bucket in this module."
  default = [
    "NONE"
  ]

  validation {
    condition     = contains(["NONE", "SSE-C"], var.s3_blocked_encryption_types[0])
    error_message = "var.s3_blocked_encryption_types must be set to 'NONE' or 'SSE-C'."
  }
}

variable "s3_force_destroy" {
  type        = bool
  description = "Allow destruction of aws_s3_bucket.cloudtrail bucket even if is not empty."
  default     = false
}

variable "s3_sse_algorithm" {
  type        = string
  description = "SSE encryption algorithm used with the aws_s3_bucket.cloudtrail S3 bucket."
  default     = "AES256"
}

variable "inventory_bucket_arn" {
  type        = string
  description = "ARN of the S3 bucket used for collecting S3 Inventory reports."
}

variable "logging_bucket_id" {
  type        = string
  description = "ID (name) of the S3 bucket used for logging S3 access events."
}

## CloudWatch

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


variable "prevent_tf_log_deletion" {
  type        = bool
  description = <<EOM
Whether to ACTUALLY destroy CloudWatch Log Groups in this module vs. just removing them from state when using -destroy.
EOM
  default     = false
}
