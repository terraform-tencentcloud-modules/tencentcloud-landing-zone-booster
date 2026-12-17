################################################################################
### Alias Outputs
################################################################################
output "alias_id" {
  description = "ID of the function alias, or null when no alias is configured"
  value       = one(tencentcloud_scf_function_alias.alias[*].id)
}