# terraform-tencentcloud-cfs-access-rule

Terraform module which creates **one CFS access group** (permission group) with **multiple access rules** (`tencentcloud_cfs_access_group` + `tencentcloud_cfs_access_rule`).

The following resources are included.

* [Resource: CFS Access Group](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cfs_access_group)
* [Resource: CFS Access Rule](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cfs_access_rule)

Each module call creates exactly one access group; `access_rules` is a list of rules attached to that group in the given order (`count`). The resulting `access_group_id` can be passed to [cfs-instance](../cfs-instance). To create several groups, call this module once per group.

## Usage

```hcl
module "cfs_access_rule" {
  source = "../../tc-modules/modules/cfs-access-rule"

  name        = "credit-lms-staging-pgroup"
  description = "Access group for the LMS staging file system"

  access_rules = [
    {
      auth_client_ip  = "10.217.0.0/20"
      priority        = 1
      rw_permission   = "RW"
      user_permission = "root_squash"
    },
    {
      auth_client_ip = "10.217.48.11"
      priority       = 10
      rw_permission  = "RO"
    }
  ]
}

module "cfs" {
  source = "../../tc-modules/modules/cfs-instance"

  name              = "credit-lms-staging-cfs"
  availability_zone = "ap-johorbahru-1"
  access_group_id   = module.cfs_access_rule.access_group_id
  vpc_id            = "vpc-xxxxxxxx"
  subnet_id         = "subnet-xxxxxxxx"
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name of the access group, 1-64 characters. | string | n/a | yes |
| description | Description of the access group, 1-255 characters. | string | `null` | no |
| access_rules | List of access rules attached to the group; the list order defines the resource index. | list(object) | `[]` | no |

### `access_rules` object attributes

| Name | Description | Type | Default |
|------|-------------|------|---------|
| auth_client_ip | A single IP or CIDR (e.g. `10.1.10.11`, `10.10.1.0/24`); should be the CVM private IP. | string | required |
| priority | Rule priority, 1-100; `1` is the highest. | number | required |
| rw_permission | Read/write permission: `RO`, `RW`. | string | `"RO"` |
| user_permission | User permission: `all_squash`, `no_all_squash`, `root_squash`, `no_root_squash`. | string | `"root_squash"` |

## Outputs

| Name | Description |
|:---:|:---|
| access_group_id | ID of the created access group. |
| access_rule_ids | List of created access rule IDs in the same order as `access_rules`. |

## Notes

* `access_group_id` on a rule is ForceNew; all rules in this module always belong to the single group created by the same module call. All other rule fields (`auth_client_ip`, `priority`, `rw_permission`, `user_permission`) and the group's `name` / `description` are updated in place.
* The provider retries `FailedOperation.PgroupIsUpdating` errors while creating, updating or deleting rules.
* `auth_client_ip` must be a single IP or a single CIDR block of CVM private IPs.
* Access groups can be imported with `terraform import tencentcloud_cfs_access_group.this pgroup-xxxxxxxx`; the access rule resource does not define an importer.
* Rules are created with `count`, so keep the list order stable: inserting or removing an element in the middle shifts the indices and recreates the subsequent rules. Append new rules at the end where possible.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.3.0 |
| tencentcloud | >= 1.81.174 |
