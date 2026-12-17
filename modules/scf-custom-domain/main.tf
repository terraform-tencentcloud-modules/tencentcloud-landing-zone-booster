################################################################################
### SCF Custom Domains
################################################################################
resource "tencentcloud_scf_custom_domain" "domains" {
  for_each = { for d in var.custom_domains : d.domain => d }

  domain   = each.value.domain
  protocol = each.value.protocol

  dynamic "endpoints_config" {
    for_each = each.value.endpoints_config
    content {
      function_name = var.function_name
      namespace     = var.namespace
      qualifier     = endpoints_config.value.qualifier
      path_match    = endpoints_config.value.path_match
      dynamic "path_rewrite" {
        for_each = endpoints_config.value.path_rewrite != null ? endpoints_config.value.path_rewrite : []
        content {
          path    = path_rewrite.value.path
          type    = path_rewrite.value.type
          rewrite = path_rewrite.value.rewrite
        }
      }
    }
  }

  dynamic "cert_config" {
    for_each = each.value.cert_config != null ? [each.value.cert_config] : []
    content {
      certificate_id = cert_config.value.certificate_id
    }
  }

  dynamic "waf_config" {
    for_each = each.value.waf_config != null ? [each.value.waf_config] : []
    content {
      waf_open        = waf_config.value.waf_open
      waf_instance_id = waf_config.value.waf_instance_id
    }
  }
}