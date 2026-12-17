################################################################################
### SCF Invoke Function
################################################################################
resource "tencentcloud_scf_invoke_function" "this" {
  function_name   = var.function_name
  namespace       = var.namespace
  invocation_type = var.invocation_type
  qualifier       = var.qualifier
  client_context  = var.client_context
  log_type        = var.log_type
  routing_key     = var.routing_key
}
