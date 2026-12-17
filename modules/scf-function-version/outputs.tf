################################################################################
### Namespace Outputs
################################################################################
output "function_version" {
  description = "SCF function version"
  value       = tencentcloud_scf_function_version.this.function_version
}