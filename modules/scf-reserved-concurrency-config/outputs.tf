################################################################################
### Namespace Outputs
################################################################################
output "namespace_ids" {
  description = "Map of namespace IDs"
  value = {
    for k, v in tencentcloud_scf_namespace.namespaces : k => v.id
  }
}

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

################################################################################
### Function Outputs
################################################################################
output "function_id" {
  description = "ID of the created SCF function"
  value       = tencentcloud_scf_function.function.function_id
}

output "function_name" {
  description = "Name of the created SCF function"
  value       = tencentcloud_scf_function.function.name
}

output "function_namespace" {
  description = "Namespace of the created SCF function"
  value       = tencentcloud_scf_function.function.namespace
}

output "function_status" {
  description = "Status of the created SCF function"
  value       = tencentcloud_scf_function.function.status
}

output "function_trigger_info" {
  description = "Trigger info of the created SCF function"
  value       = tencentcloud_scf_function.function.trigger_info
}

################################################################################
### Trigger Config Outputs
################################################################################
output "trigger_config_ids" {
  description = "Map of standalone trigger config IDs"
  value = {
    for k, v in tencentcloud_scf_trigger_config.triggers : k => v.id
  }
}

################################################################################
### Custom Domain Outputs
################################################################################
output "custom_domain_ids" {
  description = "Map of custom domain IDs"
  value = {
    for k, v in tencentcloud_scf_custom_domain.domains : k => v.id
  }
}
