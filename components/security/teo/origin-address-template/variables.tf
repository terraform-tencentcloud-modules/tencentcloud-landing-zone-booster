################################################################################
### TEO Origin Address Template variables
################################################################################
variable "zone_id" {
  type        = string
  default     = null
  description = "The TEO site (zone) ID whose origin ACL IP ranges will be queried. If null, `origin_ipv4_addresses` and `origin_ipv6_addresses` are used instead."
}

variable "origin_ipv4_addresses" {
  type        = list(string)
  default     = []
  description = "IPv4 address list used directly when `zone_id` is null (bypassing the TEO origin ACL query)."
}

variable "origin_ipv6_addresses" {
  type        = list(string)
  default     = []
  description = "IPv6 address list used directly when `zone_id` is null (bypassing the TEO origin ACL query)."
}

variable "address_template_name" {
  type        = string
  description = "Name of the TencentCloud address template to create from the origin ACL IP ranges."
}

variable "addresses_per_template" {
  type        = number
  default     = 20
  description = "Maximum number of addresses per address template. The input list is split into chunks of this size."
}

variable "templates_per_group" {
  type        = number
  default     = 20
  description = "Maximum number of template IDs per address template group. The template ID list is split into chunks of this size."
}