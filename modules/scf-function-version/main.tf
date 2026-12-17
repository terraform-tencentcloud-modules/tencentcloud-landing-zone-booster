################################################################################
### SCF Functions
################################################################################
resource "tencentcloud_scf_function_version" "this" {
  function_name = var.function_name
  namespace     = var.namespace
  description   = var.description
}