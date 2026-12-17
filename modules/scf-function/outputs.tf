################################################################################
### Function Outputs
################################################################################
output "id" {
  description = "Terraform resource ID of the SCF function, `<namespace>+<name>` (used for import)"
  value       = tencentcloud_scf_function.function.id
}

output "function_id" {
  description = "ID of the created SCF function returned by the API"
  value       = tencentcloud_scf_function.function.function_id
}

output "function_status" {
  description = "Status of the created SCF function"
  value       = tencentcloud_scf_function.function.status
}

output "function_status_desc" {
  description = "Status description of the created SCF function"
  value       = tencentcloud_scf_function.function.status_desc
}

output "function_trigger_info" {
  description = "Trigger details of the created SCF function"
  value       = tencentcloud_scf_function.function.trigger_info
}

################################################################################
### Code and Network Outputs
################################################################################
output "function_code_size" {
  description = "Code size of the SCF function, unit is M"
  value       = tencentcloud_scf_function.function.code_size
}

output "function_code_result" {
  description = "Code check result of the SCF function"
  value       = tencentcloud_scf_function.function.code_result
}

output "function_code_error" {
  description = "Code error message of the SCF function"
  value       = tencentcloud_scf_function.function.code_error
}

output "function_err_no" {
  description = "Code error code of the SCF function"
  value       = tencentcloud_scf_function.function.err_no
}

output "function_install_dependency" {
  description = "Whether dependencies are installed automatically"
  value       = tencentcloud_scf_function.function.install_dependency
}

output "function_eip_fixed" {
  description = "Whether EIP is a fixed IP"
  value       = tencentcloud_scf_function.function.eip_fixed
}

output "function_eips" {
  description = "EIP list of the SCF function"
  value       = tencentcloud_scf_function.function.eips
}

output "function_host" {
  description = "Domain name of the SCF function"
  value       = tencentcloud_scf_function.function.host
}

output "function_vip" {
  description = "VIP of the SCF function"
  value       = tencentcloud_scf_function.function.vip
}

output "function_intranet_config" {
  description = "Intranet access configuration of the SCF function"
  value       = tencentcloud_scf_function.function.intranet_config
}

output "function_instance_concurrency_config" {
  description = "Instance concurrency configuration of the SCF function"
  value       = tencentcloud_scf_function.function.instance_concurrency_config
}
