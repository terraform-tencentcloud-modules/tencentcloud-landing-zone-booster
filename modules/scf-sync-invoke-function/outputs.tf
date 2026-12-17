################################################################################
### Sync Invoke Function Outputs
################################################################################
output "function_request_id" {
  description = "Function request ID returned by the invocation"
  value       = tencentcloud_scf_sync_invoke_function.this.id
}
