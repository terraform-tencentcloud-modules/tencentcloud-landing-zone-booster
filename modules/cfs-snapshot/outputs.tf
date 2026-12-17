output "snapshot_id" {
  description = "ID of the created CFS snapshot."
  value       = tencentcloud_cfs_snapshot.this.id
}