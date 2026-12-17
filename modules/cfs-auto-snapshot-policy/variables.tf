################################################################################
### CFS auto snapshot policy variables
### Source: tencentcloud_cfs_auto_snapshot_policy provider schema
################################################################################
variable "hour" {
  description = "The time point when to repeat the snapshot operation (e.g. `2,3` for 02:00 and 03:00)."
  type        = string
}

variable "policy_name" {
  description = "Name of the auto snapshot policy. Computed by the provider when omitted."
  type        = string
  default     = null
}

variable "day_of_week" {
  description = "The day of the week on which to repeat the snapshot operation (e.g. `1,2`). Mutually exclusive with `day_of_month` / `interval_days`."
  type        = string
  default     = null
}

variable "day_of_month" {
  description = "The specific day (day 1 to day 31) of the month on which to create a snapshot (e.g. `2,3,4`). Mutually exclusive with `day_of_week` / `interval_days`."
  type        = string
  default     = null
}

variable "interval_days" {
  description = "The snapshot interval, in days. Mutually exclusive with `day_of_week` / `day_of_month`."
  type        = number
  default     = null
  validation {
    condition     = var.interval_days == null ? true : var.interval_days >= 1
    error_message = "interval_days must be a positive number."
  }
}

variable "alive_days" {
  description = "Snapshot retention period, in days."
  type        = number
  default     = null
  validation {
    condition     = var.alive_days == null ? true : var.alive_days >= 1
    error_message = "alive_days must be a positive number."
  }
}

################################################################################
### CFS auto snapshot policy attachment variables
### Source: tencentcloud_cfs_auto_snapshot_policy_attachment provider schema
################################################################################
variable "file_system_ids" {
  description = "List of CFS file system IDs to bind the policy to. An empty list creates the policy without an attachment."
  type        = list(string)
  default     = []
}
