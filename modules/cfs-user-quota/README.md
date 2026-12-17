# terraform-tencentcloud-cfs-user-quota

Terraform module which sets a **user / group quota** on a TencentCloud Cloud File Storage (CFS) file system (`tencentcloud_cfs_user_quota`).

The following resources are included.

* [Resource: CFS User Quota](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cfs_user_quota)

A quota is identified by the triple `file_system_id` + `user_type` (`Uid` or `Gid`) + `user_id`, which also forms the resource ID (`fileSystemId#userType#userId`). The optional `capacity_hard_limit` (GB) and `file_hard_limit` (file count) cap the capacity and number of files that the user or group may consume.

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

module "cfs_user_quota" {
  source = "../../tc-modules/modules/cfs-user-quota"

  file_system_id = module.cfs.file_system_id
  user_type      = "Uid"
  user_id        = "2159973417"

  capacity_hard_limit = 10
  file_hard_limit     = 10000
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| file_system_id | ID of the CFS file system on which the quota is set. | string | n/a | yes |
| user_type | Quota type: `Uid`, `Gid`. | string | n/a | yes |
| user_id | Info of UID/GID, i.e. the user or group the quota applies to. | string | n/a | yes |
| capacity_hard_limit | Capacity hard limit in GB. | number | `null` | no |
| file_hard_limit | File (inode) count hard limit. | number | `null` | no |

## Outputs

| Name | Description |
|:---:|:---|
| user_quota_id | ID of the quota in `fileSystemId#userType#userId` format. |

## Notes

* All arguments are immutable in the provider: `Update` rejects any change of `file_system_id`, `user_type`, `user_id`, `capacity_hard_limit` or `file_hard_limit` with `argument '<name>' cannot be changed`, and the schema does not mark them ForceNew. To change a quota, remove it from state (`terraform state rm` or `terraform destroy -target`) and create it again.
* The resource ID is `fileSystemId#userType#userId`; import an existing quota with `terraform import tencentcloud_cfs_user_quota.this fileSystemId#userType#userId`.
* Create calls `SetUserQuota`, read calls `DescribeUserQuota`, and delete calls `DeleteUserQuota`. The CFS service must be activated (see [cfs-sign-up](../cfs-sign-up)) and the target file system must exist (see [cfs-instance](../cfs-instance)).
* Only one quota can exist per `(file_system_id, user_type, user_id)` triple; use a separate module call for each quota.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.1.0 |
| tencentcloud | >= 1.81.174 |
