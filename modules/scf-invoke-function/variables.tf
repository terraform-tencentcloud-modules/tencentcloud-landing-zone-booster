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
### SCF Invoke Function
################################################################################
variable "invocation_type" {
  description = "Fill in `RequestResponse` for synchronized invocations (default and recommended) and `Event` for asynchronized invocations. The max timeout period is 300s for synchronized invocations."
  type        = string
  default     = null

  validation {
    condition     = var.invocation_type == null || contains(["RequestResponse", "Event"], var.invocation_type)
    error_message = "invocation_type must be RequestResponse or Event."
  }
}

variable "qualifier" {
  description = "The version or alias of the triggered function. It defaults to `$LATEST`."
  type        = string
  default     = null
}

variable "client_context" {
  description = "Function running parameter in JSON format, corresponding to the event input parameter. The maximum size is 6 MB for synchronized invocations and 128KB for asynchronized invocations."
  type        = string
  default     = null

  validation {
    condition     = var.client_context == null || can(jsondecode(var.client_context))
    error_message = "client_context must be a valid JSON string."
  }
}

variable "log_type" {
  description = "Log type. Null for async invocations."
  type        = string
  default     = null
}

variable "routing_key" {
  description = "Traffic routing config in JSON format, e.g. {k:v}. Both k and v must be strings. Up to 1024 bytes allowed."
  type        = string
  default     = null

  validation {
    condition     = var.routing_key == null || can(jsondecode(var.routing_key))
    error_message = "routing_key must be a valid JSON string."
  }
}
