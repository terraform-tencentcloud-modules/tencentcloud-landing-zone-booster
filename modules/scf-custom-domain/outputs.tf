################################################################################
### Custom Domain Outputs
################################################################################
output "custom_domain_ids" {
  description = "Map of custom domain IDs"
  value = {
    for k, v in tencentcloud_scf_custom_domain.domains : k => v.id
  }
}
