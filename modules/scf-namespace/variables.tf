################################################################################
### SCF Namespaces
################################################################################
variable "namespaces" {
  description = "Map of SCF namespace configurations"
  type = list(object({
    namespace   = string
    description = optional(string)
  }))
}