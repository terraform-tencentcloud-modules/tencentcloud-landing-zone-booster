################################################################################
### CFS snapshot variables
### Source: tencentcloud_cfs_snapshot provider schema
################################################################################
variable "file_system_id" {
  description = "ID of the CFS file system to snapshot (e.g. `cfs-xxxxxxxx`). ForceNew."
  type        = string
}

variable "snapshot_name" {
  description = "Name of the snapshot."
  type        = string
  default     = null
}

variable "tags" {
  description = "A map of tags to assign to the snapshot."
  type        = map(string)
  default     = {}
}
