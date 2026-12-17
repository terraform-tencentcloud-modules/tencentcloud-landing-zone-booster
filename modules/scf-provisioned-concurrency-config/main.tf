################################################################################
### SCF Provisioned Concurrency Config
################################################################################
resource "tencentcloud_scf_provisioned_concurrency_config" "provisioned" {
  for_each = { for c in var.configs : c.qualifier => c }

  namespace     = var.namespace
  function_name = var.function_name
  
  # Provisioned Concurrency Config
  qualifier                           = each.value.qualifier
  version_provisioned_concurrency_num = each.value.version_provisioned_concurrency_num
  provisioned_type                    = each.value.provisioned_type
  tracking_target                     = each.value.tracking_target
  min_capacity                        = each.value.min_capacity
  max_capacity                        = each.value.max_capacity

  dynamic "trigger_actions" {
    for_each = each.value.trigger_actions != null ? each.value.trigger_actions : []
    content {
      trigger_name                        = trigger_actions.value.trigger_name
      trigger_provisioned_concurrency_num = trigger_actions.value.trigger_provisioned_concurrency_num
      trigger_cron_config                 = trigger_actions.value.trigger_cron_config
      provisioned_type                    = trigger_actions.value.provisioned_type
    }
  }
}