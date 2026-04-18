variable "aws_region" {
  description = "AWS region where the backend resources will be created."
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "Globally unique name for the S3 bucket that stores Terraform state."
  type        = string

  validation {
    condition     = length(var.bucket_name) >= 3 && length(var.bucket_name) <= 63
    error_message = "Bucket name must be between 3 and 63 characters."
  }
}

variable "dynamodb_table_name" {
  description = "Name of the DynamoDB table used for state locking."
  type        = string
  default     = "sre-platform-tfstate-lock"
}

variable "kms_key_arn" {
  description = "ARN of an existing KMS key for encrypting S3 and DynamoDB. Leave empty to use AES-256 managed encryption."
  type        = string
  default     = ""
}

variable "noncurrent_version_retention_days" {
  description = "Number of days to retain non-current S3 object versions before expiration."
  type        = number
  default     = 90
}
