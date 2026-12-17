################################################################################
### SCF Function
################################################################################
variable "namespace" {
  description = "SCF Function namespace. Defaults to `default`."
  type        = string
  default     = "default"
}

variable "function_name" {
  description = "SCF Function name"
  type        = string
}

variable "qualifier" {
  description = "SCF Function qualifier. Defaults to $LATEST."
  type        = string
  default     = "$LATEST"
}

################################################################################
### SCF Triggers
################################################################################
variable "triggers" {
  description = "List of SCF trigger configurations"
  type = list(object({
    type = string # cos, timer, ckafka, http
    # Must not be specified when type is http; required for other types;
    # when type is cos, must match <bucket>.cos.<region>.myqcloud.com.
    trigger_name    = optional(string)
    trigger_desc    = optional(string)
    enable          = optional(string) # OPEN or CLOSE
    custom_argument = optional(string) # Only supported by timer trigger
    description     = optional(string)
  }))

  validation {
    condition = alltrue([
      for t in var.configs : contains(["cos", "timer", "ckafka", "http"], t.type)
    ])
    error_message = "type must be one of cos, timer, ckafka, http."
  }

  validation {
    condition = alltrue([
      for t in var.configs : t.enable == null || contains(["OPEN", "CLOSE"], t.enable)
    ])
    error_message = "enable must be OPEN or CLOSE."
  }

  validation {
    condition = alltrue([
      for t in var.configs : t.type == "http" ? (t.trigger_name == null || t.trigger_name == "") : (t.trigger_name != null && t.trigger_name != "")
    ])
    error_message = "trigger_name must be omitted when type is http, and is required for other types."
  }

  validation {
    condition = alltrue([
      for t in var.configs : t.type != "cos" || can(regex("^[^.]+\\.cos\\.[^.]+\\.myqcloud\\.com$", coalesce(t.trigger_name, "")))
    ])
    error_message = "trigger_name must match <bucket>.cos.<region>.myqcloud.com when type is cos."
  }
}
