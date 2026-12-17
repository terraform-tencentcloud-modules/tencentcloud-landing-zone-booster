# terraform-tencentcloud-cfs-auto-snapshot-policy

Terraform module which creates **one CFS auto snapshot policy** and optionally **binds it to several file systems** (`tencentcloud_cfs_auto_snapshot_policy` + `tencentcloud_cfs_auto_snapshot_policy_attachment`).

The following resources are included.

* [Resource: CFS Auto Snapshot Policy](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cfs_auto_snapshot_policy)
* [Resource: CFS Auto Snapshot Policy Attachment](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cfs_auto_snapshot_policy_attachment)

The policy schedule is defined by `hour` plus exactly one of `day_of_week`, `day_of_month` or `interval_days`. `file_system_ids` is a list of file system IDs; the module joins it into the comma-separated `file_system_ids` string required by the attachment resource, and only creates the attachment when the list is non-empty.

## Usage

```hcl
module "cfs" {
  source = "../../tc-modules/modules/cfs-instance"

  name              = "credit-lms-staging-cfs"
  availability_zone = "ap-johorbahru-1"
  access_group_id   = "pgroup-xxxxxxxx"
  vpc_id            = "vpc-xxxxxxxx"
  subnet_id         = "subnet-xxxxxxxx"
}

module "cfs_auto_snapshot_policy" {
  source = "../../tc-modules/modules/cfs-auto-snapshot-policy"

  policy_name  = "credit-lms-staging-daily"
  day_of_week  = "1,2,3,4,5"
  hour         = "2"
  alive_days   = 7

  file_system_ids = [module.cfs.file_system_id]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| hour | The time point when to repeat the snapshot operation (e.g. `2,3`). | string | n/a | yes |
| policy_name | Name of the auto snapshot policy. Computed when omitted. | string | `null` | no |
| day_of_week | The day of the week on which to repeat the snapshot operation (e.g. `1,2`). | string | `null` | no |
| day_of_month | The specific day (1-31) of the month on which to create a snapshot (e.g. `2,3,4`). | string | `null` | no |
| interval_days | The snapshot interval, in days. | number | `null` | no |
| alive_days | Snapshot retention period, in days. | number | `null` | no |
| file_system_ids | List of CFS file system IDs to bind; empty means no attachment. | list(string) | `[]` | no |

## Outputs

| Name | Description |
|:---:|:---|
| auto_snapshot_policy_id | ID of the created auto snapshot policy. |
| policy_name | Name of the auto snapshot policy. |
| attachment_id | ID of the attachment (`autoSnapshotPolicyId#fileSystemIds`), or `null` if unbound. |

## Notes

* Use exactly one schedule mode: `day_of_week` (weekly), `day_of_month` (monthly) or `interval_days` (interval-based). `hour` is always required. The provider does not enforce the mutual exclusion, so it must be respected in configuration.
* `policy_name`, `hour`, `day_of_week`, `day_of_month`, `interval_days` and `alive_days` are updated in place through `UpdateAutoSnapshotPolicy`.
* Both attachment arguments are ForceNew and the resource has no Update: changing `file_system_ids` replaces the whole attachment (unbind + rebind). Create calls `BindAutoSnapshotPolicy`, delete calls `UnbindAutoSnapshotPolicy`.
* The attachment ID is `autoSnapshotPolicyId#fileSystemIds`, so the order of `file_system_ids` is part of the identity; keep the list order stable.
* Import: `terraform import tencentcloud_cfs_auto_snapshot_policy.this asp-xxxxxxxx` and `terraform import tencentcloud_cfs_auto_snapshot_policy_attachment.this autoSnapshotPolicyId#fileSystemIds`.
* The CFS service must be activated (see [cfs-sign-up](../cfs-sign-up)) and the target file systems must exist (see [cfs-instance](../cfs-instance)).

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.3.0 |
| tencentcloud | >= 1.81.174 |
