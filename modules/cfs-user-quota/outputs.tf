output "user_quota_id" {
  description = "ID of the CFS user quota in `fileSystemId#userType#userId` format."
  value       = tencentcloud_cfs_user_quota.this.id
}
