################################################################################
### SCF Namespaces
################################################################################
resource "tencentcloud_scf_namespace" "namespaces" {
  for_each = { for n in var.namespaces : n.namespace => n }

  namespace   = each.value.namespace
  description = each.value.description
}