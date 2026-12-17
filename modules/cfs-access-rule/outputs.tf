################################################################################
### CFS access group outputs
################################################################################
output "access_group_id" {
  description = "ID of the created access group (e.g. `pgroup-xxxxxxxx`)."
  value       = tencentcloud_cfs_access_group.this.id
}

################################################################################
### CFS access rule outputs
################################################################################
output "access_rule_ids" {
  description = "List of created access rule IDs in the same order as `access_rules`."
  value       = tencentcloud_cfs_access_rule.this[*].id
}
