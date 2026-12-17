# Create SSM Secret
resource "tencentcloud_ssm_secret" "secret" {
  secret_name = var.secret_name
  description = var.secret_description
  is_enabled  = var.secret_enabled
  
  encrypt_type            = var.encrypt_type
  kms_key_id              = var.kms_key_id
  secret_type             = var.secret_type
  additional_config       = var.additional_config
  recovery_window_in_days = var.recovery_window_in_days

  tags = var.tags

  depends_on = [
    tencentcloud_cam_role.qcs_role,
    tencentcloud_cam_role_policy_attachment.attachment
  ]
}

# Create SSM Secret Version
resource "tencentcloud_ssm_secret_version_v2" "version" {
  secret_name   = tencentcloud_ssm_secret.secret.secret_name
  version_id    = var.secret_version_id
  
  # Only set one of secret_string, secret_string_wo or secret_binary
  secret_binary    = var.secret_binary
  secret_string    = var.secret_string
  secret_string_wo = var.secret_string_wo
}