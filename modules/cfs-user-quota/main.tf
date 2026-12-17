################################################################################
### CFS user quota
################################################################################
resource "tencentcloud_cfs_user_quota" "this" {
  file_system_id      = var.file_system_id
  user_type           = var.user_type
  user_id             = var.user_id
  capacity_hard_limit = var.capacity_hard_limit
  file_hard_limit     = var.file_hard_limit
}
