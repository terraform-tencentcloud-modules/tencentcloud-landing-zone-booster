resource "tencentcloud_cam_role" "QcsRole" {
  count = var.create_cam_strategy ? 1 : 0

  name        = "CFS_QCSRole"
  description = "This policy associates the Cloud File Storage (CFS) service role (CFS_QCSRole) to execute corresponding operations when using DataFlow. It includes operation permissions related to the Cloud Log Service (CLS) and Cloud Object Storage (COS)."
  document = jsonencode({
    version = "2.0"
    statement = [{
      action = "sts:AssumeRole"
      effect = "allow"
      principal = {
        service = "cfs.cloud.tencent.com"
      }
    }]
  })
}

resource "tencentcloud_cam_role_policy_attachment" "attachment" {
  count = var.create_cam_strategy ? 1 : 0

  role_id   = tencentcloud_cam_role.QcsRole.0.id
  policy_id = "19042704" # QcloudAccessForCFSRole
}