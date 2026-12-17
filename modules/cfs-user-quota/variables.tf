################################################################################
### CFS user quota variables
### Source: tencentcloud_cfs_user_quota provider schema
################################################################################
# ---------------- Required ----------------
variable "file_system_id" {
  description = "ID of the CFS file system on which the user quota is set (e.g. `cfs-xxxxxxxx`)."
  type        = string
}

variable "user_type" {
  description = "Quota type. Valid values: `Uid`, `Gid`."
  type        = string
  validation {
    condition     = contains(["Uid", "Gid"], var.user_type)
    error_message = "user_type must be Uid or Gid."
  }
}

variable "user_id" {
  description = "Info of UID/GID, i.e. the user or group the quota applies to."
  type        = string
}

# ---------------- Limits ----------------
variable "capacity_hard_limit" {
  description = "Capacity hard limit in GB."
  type        = number
  default     = null
  validation {
    condition     = var.capacity_hard_limit == null || var.capacity_hard_limit >= 0
    error_message = "capacity_hard_limit must be a non-negative number."
  }
}

variable "file_hard_limit" {
  description = "File (inode) count hard limit."
  type        = number
  default     = null
  validation {
    condition     = var.file_hard_limit == null || var.file_hard_limit >= 0
    error_message = "file_hard_limit must be a non-negative number."
  }
}
