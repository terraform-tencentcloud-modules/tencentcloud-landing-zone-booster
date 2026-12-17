################################################################################
### CFS CAM role configuration
################################################################################
variable "create_cam_strategy" {
  type        = bool
  default     = false
  description = "Specify whether to create the CFS_QCSRole service role and attach QcloudAccessForCFSRole. Set to false if you've enabled it by using TencentCloud Console."
}

################################################################################
### CFS file system variables
### Source: tencentcloud_cfs_file_system provider schema
################################################################################
# ---------------- Required ----------------
variable "availability_zone" {
  description = "The available zone that the file system locates at. ForceNew."
  type        = string
}

variable "access_group_id" {
  description = "ID of the access group (permission group) bound to the file system."
  type        = string
}

# ---------------- General ----------------
variable "name" {
  description = "Name of the file system. Computed by the provider when omitted."
  type        = string
  default     = null
}

variable "net_interface" {
  description = "Network type. Valid values: `VPC`, `CCN`. Use `VPC` for Standard / High-Performance, `CCN` for Turbo."
  type        = string
  default     = "VPC"
  validation {
    condition     = var.net_interface == null || contains(["VPC", "CCN"], var.net_interface)
    error_message = "net_interface must be one of VPC, CCN."
  }
}

variable "protocol" {
  description = "File system protocol. Valid values: `NFS`, `CIFS`, `TURBO`. `TURBO` is required for the Turbo series. ForceNew."
  type        = string
  default     = "NFS"
  validation {
    condition     = var.protocol == null || contains(["NFS", "CIFS", "TURBO"], var.protocol)
    error_message = "protocol must be one of NFS, CIFS, TURBO."
  }
}

variable "storage_type" {
  description = "Storage type: `SD` (Standard), `HP` (High-Performance), `TB` (Standard Turbo), `TP` (High-Performance Turbo). ForceNew."
  type        = string
  default     = "SD"
  validation {
    condition     = var.storage_type == null || contains(["SD", "HP", "TB", "TP"], var.storage_type)
    error_message = "storage_type must be one of SD, HP, TB, TP."
  }
}

variable "capacity" {
  description = "File system capacity in GiB. Required for Turbo (TB: minimum 40960, increments of 20480; TP: minimum 20480, increments of 10240)."
  type        = number
  default     = null
  validation {
    condition     = var.capacity == null || var.capacity > 0
    error_message = "capacity must be a positive number of GiB."
  }
}

# ---------------- Network ----------------
variable "vpc_id" {
  description = "ID of a VPC network. Required when `net_interface` is `VPC`. ForceNew."
  type        = string
  default     = null
}

variable "subnet_id" {
  description = "ID of a subnet. Required when `net_interface` is `VPC`. ForceNew."
  type        = string
  default     = null
}

variable "mount_ip" {
  description = "IP of the mount point. Computed by the provider when omitted. ForceNew."
  type        = string
  default     = null
}

variable "ccn_id" {
  description = "CCN instance ID. Required when `net_interface` is `CCN`."
  type        = string
  default     = null
}

variable "cidr_block" {
  description = "CCN IP range used by the CFS. Required when `net_interface` is `CCN`; must not conflict with other IP ranges bound to the CCN."
  type        = string
  default     = null
  validation {
    condition     = var.cidr_block == null || can(cidrhost(var.cidr_block, 0))
    error_message = "cidr_block must be a valid CIDR, e.g. 11.0.0.0/24."
  }
}

# ---------------- Encryption ----------------
variable "encrypted" {
  description = "Whether the file system is encrypted. ForceNew."
  type        = bool
  default     = null
}

variable "kms_key_id" {
  description = "ID of the KMS key used for encryption. Only required when a general-purpose file system is encrypted (whitelist feature). ForceNew."
  type        = string
  default     = null
}

# ---------------- Version, metadata and scenario ----------------
variable "cfs_version" {
  description = "File system version: `v1.5` (General Purpose Standard / Performance), `v3.1` (Enhanced variants, requires allowlist), `v4.0` (Turbo / Throughput). ForceNew."
  type        = string
  default     = null
  validation {
    condition     = var.cfs_version == null || contains(["v1.5", "v3.1", "v4.0"], var.cfs_version)
    error_message = "cfs_version must be one of v1.5, v3.1, v4.0."
  }
}

variable "meta_type" {
  description = "Metadata type of the Turbo file system: `basic` (standard metadata) or `enhanced` (enhanced metadata). ForceNew."
  type        = string
  default     = null
  validation {
    condition     = var.meta_type == null || contains(["basic", "enhanced"], var.meta_type)
    error_message = "meta_type must be basic or enhanced."
  }
}

variable "scenario" {
  description = "Business scenario. `AgentSandbox` is required when creating AgentCFS. ForceNew."
  type        = string
  default     = null
  validation {
    condition     = var.scenario == null || contains(["AgentSandbox"], var.scenario)
    error_message = "scenario must be AgentSandbox."
  }
}

variable "tags" {
  description = "A map of tags to assign to the file system."
  type        = map(string)
  default     = {}
}