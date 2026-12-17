################################################################################
### CFS File System Outputs
################################################################################
output "fs_id" {
  description = "Mount root-directory of the file system."
  value       = tencentcloud_cfs_file_system.this.fs_id
}

output "name" {
  description = "Name of the file system."
  value       = tencentcloud_cfs_file_system.this.name
}

output "mount_ip" {
  description = "IP of the mount point."
  value       = tencentcloud_cfs_file_system.this.mount_ip
}

output "capacity" {
  description = "File system capacity in GiB."
  value       = tencentcloud_cfs_file_system.this.capacity
}

output "vpc_id" {
  description = "VPC ID of the mount target."
  value       = tencentcloud_cfs_file_system.this.vpc_id
}

output "subnet_id" {
  description = "Subnet ID of the mount target."
  value       = tencentcloud_cfs_file_system.this.subnet_id
}

output "ccn_id" {
  description = "CCN instance ID of the mount target."
  value       = tencentcloud_cfs_file_system.this.ccn_id
}

output "cidr_block" {
  description = "CCN IP range used by the CFS."
  value       = tencentcloud_cfs_file_system.this.cidr_block
}

output "encrypted" {
  description = "Whether the file system is encrypted."
  value       = tencentcloud_cfs_file_system.this.encrypted
}

output "kms_key_id" {
  description = "KMS key ID used for encryption."
  value       = tencentcloud_cfs_file_system.this.kms_key_id
}

output "cfs_version" {
  description = "File system version (`v1.5`, `v3.1` or `v4.0`)."
  value       = tencentcloud_cfs_file_system.this.cfs_version
}

output "meta_type" {
  description = "Metadata type of the Turbo file system."
  value       = tencentcloud_cfs_file_system.this.meta_type
}

output "scenario" {
  description = "Business scenario of the file system."
  value       = tencentcloud_cfs_file_system.this.scenario
}