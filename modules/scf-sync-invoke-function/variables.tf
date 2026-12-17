################################################################################
### SCF Function
################################################################################
variable "function_name" {
  description = "SCF function name"
  type        = string
}

variable "namespace" {
  description = "SCF function namespace. `default` is used if it's left empty."
  type        = string
  default     = null
}

################################################################################
### SCF Sync Invoke Function
################################################################################
variable "qualifier" {
  description = "Version or alias of the function. It defaults to `$DEFAULT`."
  type        = string
  default     = null
}

variable "event" {
  description = "Function running parameter in JSON format, corresponding to the event input parameter. Maximum parameter size is 6 MB."
  type        = string
  default     = null

  validation {
    condition     = var.event == null || can(jsondecode(var.event))
    error_message = "event must be a valid JSON string."
  }
}

variable "log_type" {
  description = "Valid value: `None` (default) or `Tail`. If the value is `Tail`, log in the response will contain the corresponding function execution log (up to 4KB)."
  type        = string
  default     = null

  validation {
    condition     = var.log_type == null || contains(["None", "Tail"], var.log_type)
    error_message = "log_type must be None or Tail."
  }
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
