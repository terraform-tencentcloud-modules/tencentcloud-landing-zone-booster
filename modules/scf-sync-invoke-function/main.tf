################################################################################
### SCF Sync Invoke Function
################################################################################
resource "tencentcloud_scf_sync_invoke_function" "this" {
  function_name = var.function_name
  namespace     = var.namespace
  qualifier     = var.qualifier
  event         = var.event
  log_type      = var.log_type
  routing_key   = var.routing_key
}
