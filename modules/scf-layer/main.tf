################################################################################
### SCF Layers
################################################################################
resource "tencentcloud_scf_layer" "layers" {
  for_each = { for l in var.layers : l.layer_name => l }

  layer_name          = each.value.layer_name
  compatible_runtimes = each.value.compatible_runtimes
  description         = each.value.description
  license_info        = each.value.license_info

  content {
    cos_bucket_name   = each.value.content.cos_bucket_name
    cos_object_name   = each.value.content.cos_object_name
    cos_bucket_region = each.value.content.cos_bucket_region
    zip_file          = each.value.content.zip_file
  }
}