################################################################################
### SCF Function
################################################################################
variable "function_name" {
  description = "SCF function name"
  type        = string
}

variable "namespace" {
  description = "SCF function namespace"
  type        = string
  default     = null
}

################################################################################
### SCF Provisioned Concurrency Config
################################################################################
variable "configs" {
  description = "Map of SCF provisioned concurrency configurations"
  type = list(object({
    qualifier                           = string # Function version (not $LATEST)
    version_provisioned_concurrency_num = number
    # Default:                        Static provisioned concurrency.
    # ConcurrencyUtilizationTracking: Scales the concurrency automatically according to the concurrency utilization.
    # If ConcurrencyUtilizationTracking is passed in, TrackingTarget, MinCapacity and MaxCapacity are required, and VersionProvisionedConcurrencyNum must be 0.
    provisioned_type                    = optional(string, "Default")
    tracking_target                     = optional(number)
    min_capacity                        = optional(number)
    max_capacity                        = optional(number)
    trigger_actions = optional(list(object({
      trigger_name                        = string
      trigger_provisioned_concurrency_num = number
      trigger_cron_config                 = string
      provisioned_type                    = optional(string, "Default")
    })))
  }))

  validation {
    condition = alltrue([
      for c in var.configs : c.provisioned_type == null || contains(["Default", "ConcurrencyUtilizationTracking"], c.provisioned_type)
    ])
    error_message = "provisioned_type must be Default or ConcurrencyUtilizationTracking."
  }

  validation {
    condition = alltrue([
      for c in var.configs : c.provisioned_type == null || c.provisioned_type != "ConcurrencyUtilizationTracking" || (
        c.tracking_target != null && c.min_capacity != null && c.max_capacity != null
      )
    ])
    error_message = "When provisioned_type is ConcurrencyUtilizationTracking, tracking_target, min_capacity and max_capacity are required."
  }

  validation {
    condition = alltrue([
      for c in var.configs : c.provisioned_type == null || c.provisioned_type != "ConcurrencyUtilizationTracking" || c.version_provisioned_concurrency_num == 0
    ])
    error_message = "When provisioned_type is ConcurrencyUtilizationTracking, version_provisioned_concurrency_num must be 0."
  }
}