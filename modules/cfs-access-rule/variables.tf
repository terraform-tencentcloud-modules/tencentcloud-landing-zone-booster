################################################################################
### CFS access group variables
### Source: tencentcloud_cfs_access_group provider schema
################################################################################
variable "access_group_name" {
  description = "Name of the access group, 1-64 characters."
  type        = string
  validation {
    condition     = length(var.access_group_name) >= 1 && length(var.access_group_name) <= 64
    error_message = "access group name must be 1-64 characters."
  }
}

variable "access_group_desc" {
  description = "Description of the access group, 1-255 characters."
  type        = string
  default     = null
  validation {
    condition     = var.access_group_desc == null ? true : (length(var.access_group_desc) >= 1 && length(var.access_group_desc) <= 255)
    error_message = "access group description must be 1-255 characters."
  }
}

################################################################################
### CFS access rule variables
### Source: tencentcloud_cfs_access_rule provider schema
################################################################################
variable "access_rules" {
  description = "A list of access rules to attach to the group. The list order defines the resource index."
  type = list(object({
    auth_client_ip  = string
    priority        = number
    rw_permission   = optional(string, "RO")
    user_permission = optional(string, "root_squash")
  }))
  default = []

  validation {
    condition = alltrue([
      for r in var.access_rules : r.priority >= 1 && r.priority <= 100
    ])
    error_message = "priority must be between 1 and 100 (1 is the highest)."
  }

  validation {
    condition = alltrue([
      for r in var.access_rules : contains(["RO", "RW"], r.rw_permission)
    ])
    error_message = "rw_permission must be RO or RW."
  }

  validation {
    condition = alltrue([
      for r in var.access_rules :
      contains(["all_squash", "no_all_squash", "root_squash", "no_root_squash"], r.user_permission)
    ])
    error_message = "user_permission must be all_squash, no_all_squash, root_squash or no_root_squash."
  }
}
