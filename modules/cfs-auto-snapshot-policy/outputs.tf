################################################################################
### CFS auto snapshot policy outputs
################################################################################
output "auto_snapshot_policy_id" {
  description = "ID of the created auto snapshot policy (e.g. `asp-xxxxxxxx`)."
  value       = tencentcloud_cfs_auto_snapshot_policy.this.id
}

output "policy_name" {
  description = "Name of the auto snapshot policy."
  value       = tencentcloud_cfs_auto_snapshot_policy.this.policy_name
}

################################################################################
### CFS auto snapshot policy attachment outputs
################################################################################
output "attachment_id" {
  description = "ID of the attachment in `autoSnapshotPolicyId#fileSystemIds` format, or `null` when no file systems are bound."
  value       = one([for a in tencentcloud_cfs_auto_snapshot_policy_attachment.this : a.id])
}