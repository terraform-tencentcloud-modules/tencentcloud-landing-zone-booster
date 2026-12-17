################################################################################
### SCF Functions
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

variable "description" {
  description = "SCF function description"
  type        = string
  default     = null
}