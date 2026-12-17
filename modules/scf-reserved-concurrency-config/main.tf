################################################################################
### SCF Reserved Concurrency Config
################################################################################
resource "tencentcloud_scf_reserved_concurrency_config" "reserved" {
  namespace                = var.namespace
  function_name            = var.function_name
  reserved_concurrency_mem = var.reserved_concurrency_mem
}