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
### SCF Custom Domains
################################################################################
variable "custom_domains" {
  description = "Map of SCF custom domain configurations. endpoints_config.function_name and namespace default to the created function."
  type = list(object({
    domain   = string # Domain names, pan-domain names are not supported.
    protocol = string # HTTP, HTTPS, HTTP&HTTPS
    endpoints_config = list(object({
      qualifier    = string # Function alias or version.
      path_match   = string # /, /*, /xxx, /xxx/*
      path_rewrite = optional(list(object({
        path    = string # Path that needs to be rerouted, value specification: /,/*,/xxx,/xxx/a,/xxx/*.
        type    = string # Matching rules, value range: WildcardRules wildcard matching, ExactRules exact matching.
        rewrite = string # Replacement values: such as/, /$.
      })))
    }))
    cert_config = optional(object({
      certificate_id = string
    }))
    waf_config = optional(object({
      waf_open        = optional(string) # OPEN or CLOSE
      waf_instance_id = optional(string)
    }))
  }))
}