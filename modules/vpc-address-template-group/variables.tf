################################################################################
### VPC Address Template Group variables
################################################################################
variable "group_name" {
  type        = string
  description = "Name prefix of the TencentCloud address template groups to create. A numeric suffix is appended for each chunk (e.g. name-01)."
}

variable "template_ids" {
  type        = list(string)
  description = "List of address template IDs to include in the address template groups."
}

variable "templates_per_group" {
  type        = number
  default     = 20
  description = "Maximum number of template IDs per address template group. The input list is split into chunks of this size."
}