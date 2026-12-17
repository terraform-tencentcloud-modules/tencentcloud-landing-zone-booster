################################################################################
### SCF Function
################################################################################
variable "namespace" {
  description = "SCF function namespace"
  type        = string
  default     = null
}

variable "function_name" {
  description = "SCF function name"
  type        = string
}

################################################################################
### SCF Reserved Concurrency Config
################################################################################
variable "reserved_concurrency_mem" {
  description = "SCF reserved concurrency configurations"
  type        = number
}