################################################################################
### SCF Layers
################################################################################
variable "layers" {
  description = "Map of SCF layer configurations"
  type = list(object({
    layer_name          = string
    compatible_runtimes = list(string)     # e.g. ["Python3.6", "Python3.7"]
    description         = optional(string)
    license_info        = optional(string)
    content = object({
      cos_bucket_name   = optional(string) # conflict with zip_file
      cos_object_name   = optional(string) # .zip or .jar
      cos_bucket_region = optional(string)
      zip_file          = optional(string) # conflict with cos_*
    })
  }))
}