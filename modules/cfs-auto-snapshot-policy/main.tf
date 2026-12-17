################################################################################
### CFS auto snapshot policy
################################################################################
resource "tencentcloud_cfs_auto_snapshot_policy" "this" {
  hour          = var.hour
  policy_name   = var.policy_name
  day_of_week   = var.day_of_week
  day_of_month  = var.day_of_month
  interval_days = var.interval_days
  alive_days    = var.alive_days
}

################################################################################
### CFS auto snapshot policy attachment
################################################################################
resource "tencentcloud_cfs_auto_snapshot_policy_attachment" "this" {
  count = length(var.file_system_ids) > 0 ? 1 : 0

  auto_snapshot_policy_id = tencentcloud_cfs_auto_snapshot_policy.this.id
  file_system_ids         = join(",", var.file_system_ids)
}
