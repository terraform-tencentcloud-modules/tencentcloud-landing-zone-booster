################################################################################
### Terminate Async Event Outputs
################################################################################
output "invoke_request_id" {
  description = "Terminated invocation request ID"
  value       = tencentcloud_scf_terminate_async_event.this.id
}
