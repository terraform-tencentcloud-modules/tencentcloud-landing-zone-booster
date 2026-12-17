################################################################################
### SCF service role (SCF_QcsRole)
################################################################################
resource "tencentcloud_cam_role" "QcsRole" {
  count = var.create_cam_strategy ? 1 : 0

  name          = "SCF_QcsRole"
  description   = "This policy is for the SCF service role (scf_QcsRole) to associate, used when working with the workflow service to perform corresponding operations. It includes related operation permissions for TKE."
  document = jsonencode({
    version = "2.0"
    statement = [{
      action    = "name/sts:AssumeRole"
      effect    = "allow"
      principal = {
        service = "scf.qcloud.com"
      }
    }]
  })
}

resource "tencentcloud_cam_role_policy_attachment" "attachment" {
  count = var.create_cam_strategy ? 1 : 0

  role_id   = tencentcloud_cam_role.QcsRole.0.id
  policy_id = "28341895" # QcloudAccessForScfRole
}