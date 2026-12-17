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

variable "function_version" {
  description = "SCF function version, e.g. $LATEST"
  type        = string
}

################################################################################
### SCF Function Aliases
################################################################################
variable "function_aliases" {
  description = "SCF function alias configuration"
  type = list(object({
    name             = string
    description      = optional(string, "")
    routing_config = optional(object({
      additional_version_weights = optional(list(object({
        version = string
        weight  = number
      })))
      additional_version_matches = optional(list(object({
        version    = string
        key        = string
        method     = string                        # range or exact
        expression = string
      })))
    }))
  }))
}