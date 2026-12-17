output "role_id" {
  description = "The unique ID of the CAM role"
  value       = try(tencentcloud_cam_role.QcsRole.0.id, null)
}
