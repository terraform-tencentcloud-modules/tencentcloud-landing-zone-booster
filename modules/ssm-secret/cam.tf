resource "tencentcloud_cam_role" "qcs_role" {
  count = var.create_cam_strategy ? 1 : 0

  name          = "SSM_QCSRole"
  description   = "SSM permissions (including but not limited to): KMS(add/query KMS CMK, decrypt, encrypt, create data key)."
  document = jsonencode({
    version = "2.0"
    statement = [{
      action    = "name/sts:AssumeRole"
      effect    = "allow"
      principal = {
        service = "ssm.qcloud.com"
      }
    }]
  })
}

data "tencentcloud_cam_policies" "policy" {
  name = "QcloudAccessForSSMRole"
}

resource "tencentcloud_cam_role_policy_attachment" "attachment" {
  count = var.create_cam_strategy ? 1 : 0

  role_id   = tencentcloud_cam_role.qcs_role.0.id
  policy_id = data.tencentcloud_cam_policies.policy.policy_list.0.policy_id
}