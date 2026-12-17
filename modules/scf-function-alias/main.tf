################################################################################
### SCF Function Aliases
################################################################################
resource "tencentcloud_scf_function_alias" "alias" {
  for_each = { for a in var.function_aliases : a.name => a }

  namespace        = var.namespace
  function_name    = var.function_name
  function_version = var.function_version

  # alias
  name             = each.value.name
  description      = each.value.description

  dynamic "routing_config" {
    for_each = each.value.routing_config != null ? [each.value.routing_config] : []
    content {
      dynamic "additional_version_weights" {
        for_each = routing_config.value.additional_version_weights != null ? routing_config.value.additional_version_weights : []
        content {
          version = additional_version_weights.value.version
          weight  = additional_version_weights.value.weight
        }
      }
      dynamic "additional_version_matches" {
        for_each = routing_config.value.additional_version_matches != null ? routing_config.value.additional_version_matches : []
        content {
          version    = additional_version_matches.value.version
          key        = additional_version_matches.value.key
          method     = additional_version_matches.value.method
          expression = additional_version_matches.value.expression
        }
      }
    }
  }
}