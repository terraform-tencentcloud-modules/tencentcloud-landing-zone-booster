# terraform-tencentcloud-cfs-file-system

Terraform module which creates a single **TencentCloud Cloud File Storage (CFS)** file system (`tencentcloud_cfs_file_system`), plus an optional `CFS_QCSRole` CAM service role used by DataFlow.

The following resources are included.

* [Resource: CFS File System](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cfs_file_system)
* [Resource: CAM Role](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_role)
* [Resource: CAM Role Policy Attachment](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_role_policy_attachment)
* [Data Source: CAM Policies](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/data-sources/cam_policies)

The module exposes the full argument set of the provider resource: network type (`VPC` / `CCN`), protocol, storage type, capacity, encryption, file system version, metadata type, business scenario, tags and create/update timeouts. Use `VPC` with `vpc_id` / `subnet_id` for Standard (`SD`) and High-Performance (`HP`) file systems; use `CCN` with `ccn_id` / `cidr_block` plus `protocol = "TURBO"`, `storage_type` = `TB` / `TP` and `capacity` for the Turbo series. To create multiple file systems, call this module once per instance.

## Usage

### Standard NFS CFS

```hcl
module "cfs" {
  source = "../../tc-modules/modules/cfs-file-system"

  name              = "credit-lms-staging-cfs"
  availability_zone = "ap-guangzhou-3"
  access_group_id   = "pgroup-xxxxxxxx"
  protocol          = "NFS"
  storage_type      = "SD"
  vpc_id            = "vpc-xxxxxxxx"
  subnet_id         = "subnet-xxxxxxxx"

  encrypted = true

  tags = {
    Environment = "staging"
    Product     = "boostcredit"
  }
}
```

### Standard Turbo CFS (CCN)

```hcl
module "cfs_turbo" {
  source = "../../tc-modules/modules/cfs-file-system"

  name              = "credit-lms-staging-turbo"
  availability_zone = "ap-guangzhou-6"
  access_group_id   = "pgroup-xxxxxxxx"
  net_interface     = "CCN"
  protocol          = "TURBO"
  storage_type      = "TB"
  capacity          = 40960
  ccn_id            = "ccn-xxxxxxxx"
  cidr_block        = "11.0.0.0/24"

  # Optional version / metadata / scenario attributes (provider >= 1.83.50)
  cfs_version = "v4.0"
  meta_type   = "enhanced"
  scenario    = "AgentSandbox"

  # Turbo creation / expansion may take longer than the provider default of 20m
  create_timeout = "30m"
  update_timeout = "30m"
}
```

### Enabling the CFS service role

```hcl
module "cfs_with_role" {
  source = "../../tc-modules/modules/cfs-file-system"

  availability_zone   = "ap-guangzhou-3"
  access_group_id     = "pgroup-xxxxxxxx"
  vpc_id              = "vpc-xxxxxxxx"
  subnet_id           = "subnet-xxxxxxxx"
  create_cam_strategy = true
}
```

If `CFS_QCSRole` was already enabled in the TencentCloud console, leave `create_cam_strategy = false` (default).

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| create_cam_strategy | Create `CFS_QCSRole` and attach `QcloudAccessForCFSRole`. Set to `false` if already enabled in the console. | bool | `false` | no |
| availability_zone | The available zone that the file system locates at. ForceNew. | string | n/a | yes |
| access_group_id | ID of the access group (permission group) bound to the file system. | string | n/a | yes |
| name | Name of the file system. Computed when omitted. | string | `null` | no |
| net_interface | Network type: `VPC`, `CCN`. | string | `"VPC"` | no |
| protocol | File system protocol: `NFS`, `CIFS`, `TURBO`. ForceNew. | string | `"NFS"` | no |
| storage_type | Storage type: `SD`, `HP`, `TB`, `TP`. ForceNew. | string | `"SD"` | no |
| capacity | Capacity in GiB; required for Turbo (`TB`: >= 40960 in 20480 increments, `TP`: >= 20480 in 10240 increments). | number | `null` | no |
| vpc_id | ID of a VPC network; required with `net_interface = "VPC"`. ForceNew. | string | `null` | no |
| subnet_id | ID of a subnet; required with `net_interface = "VPC"`. ForceNew. | string | `null` | no |
| mount_ip | IP of the mount point. Computed when omitted. ForceNew. | string | `null` | no |
| ccn_id | CCN instance ID; required with `net_interface = "CCN"`. | string | `null` | no |
| cidr_block | CCN IP range used by the CFS; required with `net_interface = "CCN"`, must be a valid CIDR and not conflict with other CCN ranges. | string | `null` | no |
| encrypted | Whether the file system is encrypted. ForceNew. | bool | `null` | no |
| kms_key_id | KMS key ID used for encryption; requires `encrypted = true`, only needed for encrypted general-purpose file systems (whitelist feature). ForceNew. | string | `null` | no |
| cfs_version | File system version: `v1.5`, `v3.1` (enhanced, requires allowlist), `v4.0` (Turbo / Throughput). ForceNew. | string | `null` | no |
| meta_type | Metadata type of the Turbo file system: `basic`, `enhanced`. ForceNew. | string | `null` | no |
| scenario | Business scenario; `AgentSandbox` is required when creating AgentCFS. ForceNew. | string | `null` | no |
| tags | A map of tags to assign to the file system. | map(string) | `{}` | no |
| create_timeout | Override the provider create timeout, e.g. `30m`. | string | `null` (`20m`) | no |
| update_timeout | Override the provider update timeout, e.g. `30m`. | string | `null` (`20m`) | no |

## Outputs

| Name | Description |
|:---:|:---|
| file_system_id | ID of the created CFS file system (e.g. `cfs-xxxxxxxx`). |
| fs_id | Mount root-directory of the file system. |
| name | Name of the file system. |
| create_time | Create time of the file system. |
| mount_ip | IP of the mount point. |
| capacity | File system capacity in GiB. |
| availability_zone | Availability zone of the file system. |
| access_group_id | Access group bound to the file system. |
| net_interface | Network type (`VPC` / `CCN`). |
| protocol | File system protocol. |
| storage_type | Storage type. |
| vpc_id | VPC ID of the mount target. |
| subnet_id | Subnet ID of the mount target. |
| ccn_id | CCN instance ID of the mount target. |
| cidr_block | CCN IP range used by the file system. |
| encrypted | Whether the file system is encrypted. |
| kms_key_id | KMS key ID used for encryption. |
| cfs_version | File system version. |
| meta_type | Metadata type of the Turbo file system. |
| scenario | Business scenario. |
| tags | Tags assigned to the file system. |
| role_id | ID of `CFS_QCSRole`, or `null` when `create_cam_strategy = false`. |

## Notes

* `cfs_version`, `meta_type` and `scenario` were added to `tencentcloud_cfs_file_system` in provider **v1.83.50**; `version.tf` therefore requires `>= 1.83.50`. `required_version` is `>= 1.2.0` because the cross-field checks use `lifecycle.precondition`.
* Variable validations restrict `net_interface`, `protocol`, `storage_type`, `cfs_version`, `meta_type`, `scenario`, `capacity` and `cidr_block` to the provider's documented values. All of them are null-tolerant, so callers may pass `null` explicitly; `locals` resolve the provider defaults (`VPC`, `NFS`, `SD`) for the preconditions.
* Seven `lifecycle.precondition` checks enforce the create-time contract: `VPC` needs `vpc_id` / `subnet_id` and `CCN` needs `ccn_id` / `cidr_block`; `kms_key_id` needs `encrypted = true`; Turbo (`TB`/`TP`) needs `protocol = TURBO`, `net_interface = CCN` and `capacity` in the documented increments (20480 GiB for `TB`, 10240 GiB for `TP`). The minimum capacities (40960 / 20480 GiB) are documented but not enforced, since the provider's own Turbo examples use smaller values.
* ForceNew arguments (change recreates the file system): `availability_zone`, `protocol`, `storage_type`, `vpc_id`, `subnet_id`, `mount_ip`, `encrypted`, `kms_key_id`, `cfs_version`, `meta_type`, `scenario`.
* `ccn_id`, `cidr_block`, `net_interface`, `encrypted`, `kms_key_id`, `cfs_version`, `meta_type` and `scenario` are listed as `immutableArgs` by the provider's Update function: they are **not** ForceNew, so changing them yields an in-place update in the plan that fails at apply with `argument <name> cannot be changed`.
* `name`, `access_group_id`, `tags` and `capacity` are updated in place; a capacity change calls `ScaleUpFileSystem` and waits for `LifeCycleState = available` using the update timeout (20m by default). Create and update timeouts can be overridden with `create_timeout` / `update_timeout`.
* `create_cam_strategy` gates the role, the `tencentcloud_cam_policies` data source and the policy attachment with `count = var.create_cam_strategy ? 1 : 0`. With `false`, no CAM API read happens and `role_id` is `null`; with `true`, the preset policy `QcloudAccessForCFSRole` is looked up by name during plan and requires CAM read permissions. `depends_on` orders the file system after the role and its attachment.
* The provider reads back network attributes from the mount target, so `vpc_id`, `subnet_id`, `mount_ip`, `ccn_id`, `cidr_block`, `net_interface` and `fs_id` are `Optional + Computed` and appear as `(known after apply)` on creation.
* Verified with a locally built provider `v1.83.50`: `terraform fmt -check`, `terraform validate`, and `terraform plan` for Standard NFS (VPC) and Turbo (CCN, `v4.0` / `enhanced` / `AgentSandbox`, 30m timeouts) both give `Plan: 1 to add`; 13 negative cases fail with the intended validation / precondition messages. The `create_cam_strategy = true` plan needs real credentials because of the CAM policy data source.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.2.0 |
| tencentcloud | >= 1.83.50 |
