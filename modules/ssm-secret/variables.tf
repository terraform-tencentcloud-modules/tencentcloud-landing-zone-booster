################################################################################
### SSM Cam Role Configuration
################################################################################
variable "create_cam_strategy" {
  type        = bool
  default     = false
  description = "Specify whether to create CAM role. Set to false if you've enable by using TencentCloud Console."
}

################################################################################
### Basic Configuration Variables
################################################################################
variable "secret_name" {
  type        = string
  description = "(Required) Name of the secret. The maximum length is 128 bytes. The name can only contain English letters, numbers, underscore and hyphen '-'. The first character must be a letter or number."
  validation {
    condition     = length(var.secret_name) > 0 && length(var.secret_name) <= 128
    error_message = "Secret name must be between 1 and 128 characters long."
  }
}

variable "secret_description" {
  type        = string
  description = "(Optional) Description of the secret. The maximum length is 2048 bytes."
  default     = null
}

variable "encrypt_type" {
  type        = number
  description = "Encryption type of secret. `0`: KMS key encryption. `1`: soft key encryption. Default is `0`. Once created, it cannot be modified."
  default     = 0
  validation {
    condition     = contains([0, 1], var.encrypt_type)
    error_message = "Encrypt type must be 0 (KMS key encryption) or 1 (Soft key encryption)."
  }
}

variable "kms_key_id" {
  type        = string
  description = "(Optional) KMS keyId used to encrypt secret. If it is empty, it means that the CMK created by SSM for you by default is used for encryption. You can also specify the KMS CMK created by yourself in the same region for encryption."
  default     = null
}

variable "secret_type" {
  type        = number
  description = "(Optional) Type of secret. 0: user-defined secret. 4: redis secret. Default is 0."
  default     = 0
  validation {
    condition     = contains([0, 4], var.secret_type)
    error_message = "Secret type must be 0 (user-defined) or 4 (redis)."
  }
}

variable "additional_config" {
  type        = string
  description = "(Optional) Additional config for specific secret types in JSON string format."
  default     = null
}

variable "recovery_window_in_days" {
  type        = number
  description = "(Optional) Number of days to wait before permanently deleting the secret. During this period, the secret can be recovered. Default is 0 (delete immediately)."
  default     = 0
  validation {
    condition     = var.recovery_window_in_days >= 0 && var.recovery_window_in_days <= 30
    error_message = "Recovery window must be between 0 and 30 days."
  }
}

variable "secret_enabled" {
  type        = bool
  description = "(Optional) Whether the secret is enabled. Default is true."
  default     = true
}

variable "tags" {
  type        = map(string)
  description = "(Optional) Tags of the secret."
  default     = {}
}

################################################################################
### Secret Version Configuration
################################################################################
variable "secret_version_id" {
  type        = string
  description = "(Optional) Version number of the secret. If not specified, TencentCloud will automatically generate a version number starting with v1."

  validation {
    condition     = length(compact([var.secret_binary, var.secret_string, var.secret_string_wo])) == 1
    error_message = "Exactly one of secret_binary, secret_string or secret_string_wo must be set to a non-empty value."
  }
}

# Exactly one of `secret_binary`, `secret_string` or `secret_string_wo` must be set. 
# A maximum of 10 versions can exist under one credential. Only credentials in the enabled or disabled state can have new versions added.
variable "secret_binary" {
  type        = string
  description = "Binary credential information, encoded using Base64. Conflicts with secret_string and secret_string_wo."
  default     = null
  sensitive   = true
}

variable "secret_string" {
  type        = string
  description = "Text-based credential information in plaintext (Base64 encoding is not required). Conflicts with secret_binary and secret_string_wo."
  default     = null
  sensitive   = true
}

variable "secret_string_wo" {
  type        = string
  description = "Write-only text-based credential information. Its value is sent to the API but never persisted in Terraform plan or state. Conflicts with secret_binary and secret_string."
  default     = null
  sensitive   = true
}