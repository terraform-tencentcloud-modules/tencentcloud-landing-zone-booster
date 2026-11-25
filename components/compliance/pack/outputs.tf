output "compliance_pack_id" {
  description = "The ID of the created custom compliance pack."
  value       = tencentcloud_config_compliance_pack.pack.id
}

output "status" {
  description = "The status of the created custom compliance pack."
  value       = tencentcloud_config_compliance_pack.pack.status
}

output "rule_count" {
  description = "The number of rules applied to the created custom compliance pack."
  value       = length(tencentcloud_config_compliance_pack.pack.config_rules)
}