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
### SCF Function Event Invoke Config
################################################################################
variable "async_trigger_retry_config" {
  description = "Async retry configuration of function upon user error."
  type = list(object({
    retry_num = number # Number of retry attempts
  }))
}

variable "async_trigger_msg_ttl" {
  description = "Message retention period."
  type        = number
}