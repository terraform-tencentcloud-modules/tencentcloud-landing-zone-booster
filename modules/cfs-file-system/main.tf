################################################################################
### CFS file system
################################################################################
locals {
  # Provider defaults when the caller passes null explicitly
  net_interface = coalesce(var.net_interface, "VPC")
  protocol      = coalesce(var.protocol, "NFS")
  storage_type  = coalesce(var.storage_type, "SD")
}

resource "tencentcloud_cfs_file_system" "this" {
  # General
  name              = var.name
  availability_zone = var.availability_zone
  access_group_id   = var.access_group_id
  net_interface     = var.net_interface
  protocol          = var.protocol
  storage_type      = var.storage_type
  capacity          = var.capacity

  # Network
  vpc_id     = var.vpc_id
  subnet_id  = var.subnet_id
  mount_ip   = var.mount_ip
  ccn_id     = var.ccn_id
  cidr_block = var.cidr_block

  # Encryption
  encrypted  = var.encrypted
  kms_key_id = var.kms_key_id

  # Version, metadata and scenario
  cfs_version = var.cfs_version
  meta_type   = var.meta_type
  scenario    = var.scenario

  tags = var.tags

  depends_on = [
    tencentcloud_cam_role.QcsRole,
    tencentcloud_cam_role_policy_attachment.attachment
  ]

  lifecycle {
    precondition {
      condition = (
        local.net_interface == "VPC" ? (var.vpc_id != null && var.subnet_id != null) :
        (var.ccn_id != null && var.cidr_block != null)
      )
      error_message = "net_interface VPC requires vpc_id and subnet_id; net_interface CCN requires ccn_id and cidr_block."
    }

    precondition {
      condition     = var.kms_key_id == null || var.encrypted == true
      error_message = "kms_key_id requires encrypted = true."
    }

    precondition {
      condition     = !contains(["TB", "TP"], local.storage_type) || local.protocol == "TURBO"
      error_message = "Turbo file systems (TB/TP) require protocol = TURBO."
    }

    precondition {
      condition     = !contains(["TB", "TP"], local.storage_type) || local.net_interface == "CCN"
      error_message = "Turbo file systems (TB/TP) require net_interface = CCN."
    }

    precondition {
      condition     = !contains(["TB", "TP"], local.storage_type) || var.capacity != null
      error_message = "capacity is required for Turbo file systems (TB/TP)."
    }

    precondition {
      condition     = local.storage_type != "TB" || (var.capacity == null || var.capacity % 20480 == 0)
      error_message = "For TB (Standard Turbo), capacity must be a multiple of 20480 GiB (minimum 40960 GiB)."
    }

    precondition {
      condition     = local.storage_type != "TP" || (var.capacity == null || var.capacity % 10240 == 0)
      error_message = "For TP (High-Performance Turbo), capacity must be a multiple of 10240 GiB (minimum 20480 GiB)."
    }
  }
}
