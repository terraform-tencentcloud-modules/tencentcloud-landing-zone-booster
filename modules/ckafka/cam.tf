# QcloudKMSAccessForCVMRole
resource "tencentcloud_cam_role" "QcsRole" {
  count       = var.create_kms_strategy ? 1 : 0
  name        = "CKafka_QCSLinkedRoleInKmsAccess"
  document    = <<EOF
{
  "statement": [
    {
      "action":"sts:AssumeRole",
      "effect":"allow",
      "principal":{
        "service":"kmsAccess.ckafka.cloud.tencent.com"
      }
    }
  ],
  "version":"2.0"
}
EOF
  description = "The current role is related to the CKafka service, which will access your KMS service resources within policy-permitted scope."
}

resource "tencentcloud_cam_role_policy_attachment" "role_policies" {
  count = var.create_kms_strategy ? 1 : 0

  role_id   = lookup(tencentcloud_cam_role.QcsRole.0, "id")
  policy_id = "276998408" # QcloudAccessForCKafkaLinkedRoleInKmsAccess
}