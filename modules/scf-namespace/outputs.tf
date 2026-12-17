################################################################################
### Namespace Outputs
################################################################################
output "namespace_ids" {
  description = "Map of namespace IDs"
  value = {
    for k, v in tencentcloud_scf_namespace.namespaces : k => v.id
  }
}