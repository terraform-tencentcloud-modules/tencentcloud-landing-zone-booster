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
### SCF Terminate Async Event
################################################################################
variable "invoke_request_id" {
  description = "Terminated invocation request ID"
  type        = string
}

variable "grace_shutdown" {
  description = "Whether to enable grace shutdown. If true, a SIGTERM signal is sent to the specified request. It's set to false by default."
  type        = bool
  default     = false
}
