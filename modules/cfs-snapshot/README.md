# terraform-tencentcloud-cfs-snapshot

Terraform module which creates a **snapshot** of a TencentCloud Cloud File Storage (CFS) file system (`tencentcloud_cfs_snapshot`).

The following resources are included.

* [Resource: CFS Snapshot](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cfs_snapshot)

The snapshot is created from an existing file system (`file_system_id`) and can optionally be named and tagged. The resource ID is the snapshot ID returned by `CreateCfsSnapshot`.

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

module "cfs_snapshot" {
  source = "../../tc-modules/modules/cfs-snapshot"

  file_system_id = module.cfs.file_system_id
  snapshot_name  = "credit-lms-staging-baseline"

  tags = {
    Environment = "staging"
    Product     = "boostcredit"
    createdBy   = "terraform"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| file_system_id | ID of the CFS file system to snapshot. ForceNew. | string | n/a | yes |
| snapshot_name | Name of the snapshot. | string | `null` | no |
| tags | A map of tags to assign to the snapshot. | map(string) | `{}` | no |

## Outputs

| Name | Description |
|:---:|:---|
| snapshot_id | ID of the created CFS snapshot. |

## Notes

* `file_system_id` is ForceNew: changing it destroys and recreates the snapshot.
* `snapshot_name` and `tags` can be updated in place (`UpdateCfsSnapshotAttribute` / `ModifyResourceTags`).
* Create calls `CreateCfsSnapshot` and waits until the snapshot reaches `available`; delete calls `DeleteCfsSnapshot` and waits until the snapshot disappears.
* Import an existing snapshot with `terraform import tencentcloud_cfs_snapshot.this <snapshot_id>`.
* The CFS service must be activated (see [cfs-sign-up](../cfs-sign-up)) and the target file system must exist (see [cfs-instance](../cfs-instance)). For scheduled snapshots, see the CFS auto snapshot policy resources.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.1.0 |
| tencentcloud | >= 1.81.174 |
