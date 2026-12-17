################################################################################
### SCF Terminate Async Event
################################################################################
resource "tencentcloud_scf_terminate_async_event" "this" {
  function_name     = var.function_name
  invoke_request_id = var.invoke_request_id
  namespace         = var.namespace
  grace_shutdown    = var.grace_shutdown
}
