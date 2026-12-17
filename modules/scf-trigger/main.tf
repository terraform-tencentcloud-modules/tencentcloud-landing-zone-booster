################################################################################
### SCF Triggers
################################################################################
resource "tencentcloud_scf_trigger" "triggers" {
  # `trigger_name` must be omitted for http triggers, the provider uses `url-trigger`.
  for_each = { for t in var.triggers : coalesce(t.trigger_name, "url-trigger") => t }

  function_name = var.function_name
  namespace     = var.namespace
  qualifier     = var.qualifier
  # Trigger Configs
  type            = each.value.type
  trigger_name    = each.value.trigger_name
  trigger_desc    = each.value.trigger_desc
  custom_argument = each.value.custom_argument
  description     = each.value.description
  enable          = each.value.enable
}
