################################################################################
### VPC Address Template variables
################################################################################
variable "address_template_name" {
  type        = string
  description = "Name prefix of the TencentCloud address templates to create. A numeric suffix is appended for each chunk (e.g. name-01)."
}

variable "addresses" {
  type        = list(string)
  description = "List of IP addresses / CIDR blocks / IP ranges to include in the address templates."
}

variable "addresses_per_template" {
  type        = number
  default     = 20
  description = "Maximum number of addresses per address template. The input list is split into chunks of this size."
}