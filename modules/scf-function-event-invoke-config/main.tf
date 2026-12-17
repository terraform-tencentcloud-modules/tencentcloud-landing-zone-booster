################################################################################
### SCF Event Invoke Config
################################################################################
resource "tencentcloud_scf_function_event_invoke_config" "invoke_configs" {
  function_name = var.function_name
  namespace     = var.namespace

  async_trigger_config {
    dynamic "retry_config" {
      for_each = var.async_trigger_retry_config
      content {
        retry_num = retry_config.value.retry_num
      }
    }
    msg_ttl = var.async_trigger_msg_ttl
  }
}