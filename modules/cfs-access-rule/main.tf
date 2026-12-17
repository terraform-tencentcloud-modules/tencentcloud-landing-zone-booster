################################################################################
### CFS access group (permission group)
################################################################################
resource "tencentcloud_cfs_access_group" "this" {
  name        = var.access_group_name
  description = var.access_group_desc
}

################################################################################
### CFS access rules attached to the group
################################################################################
resource "tencentcloud_cfs_access_rule" "this" {
  count = length(var.access_rules)

  access_group_id = tencentcloud_cfs_access_group.this.id
  auth_client_ip  = var.access_rules[count.index].auth_client_ip
  priority        = var.access_rules[count.index].priority
  rw_permission   = var.access_rules[count.index].rw_permission
  user_permission = var.access_rules[count.index].user_permission
}
