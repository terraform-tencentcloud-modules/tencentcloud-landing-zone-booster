################################################################################
### CFS snapshot
################################################################################
resource "tencentcloud_cfs_snapshot" "this" {
  file_system_id = var.file_system_id
  snapshot_name  = var.snapshot_name
  tags           = var.tags
}
