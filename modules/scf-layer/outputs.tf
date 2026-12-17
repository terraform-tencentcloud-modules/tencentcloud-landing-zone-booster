################################################################################
### Layer Outputs
################################################################################
output "layer_ids" {
  description = "Map of layer IDs"
  value = {
    for k, v in tencentcloud_scf_layer.layers : k => v.id
  }
}

output "layer_versions" {
  description = "Map of layer versions"
  value = {
    for k, v in tencentcloud_scf_layer.layers : k => v.layer_version
  }
}

output "layer_code_sha_256" {
  description = "Map of layer code sha 256"
  value = {
    for k, v in tencentcloud_scf_layer.layers : k => v.code_sha_256
  }
}

output "layer_status" {
  description = "Map of layer status"
  value = {
    for k, v in tencentcloud_scf_layer.layers : k => v.status
  }
}