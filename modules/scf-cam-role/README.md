# terraform-tencentcloud-scf-cam-role

Terraform module which creates the SCF service-linked CAM role `SCF_QcsRole` and attaches the managed policy `QcloudAccessForScfRole` (`tencentcloud_cam_role` / `tencentcloud_cam_role_policy_attachment`).

The following resources are included.

* [Resource: CAM Role](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_role)
* [Resource: CAM Role Policy Attachment](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_role_policy_attachment)
* [Data Source: CAM Policies](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/data-sources/cam_policies)

The role trust policy allows `scf.qcloud.com` to assume the role via `name/sts:AssumeRole`. The policy is looked up by name with `data.tencentcloud_cam_policies.policy`, so no policy ID needs to be supplied.

## Usage

```hcl
module "scf_cam_role" {
  source = "../../tc-modules/modules/scf-cam-role"

  create_cam_strategy = true
}

output "scf_role_id" {
  value = module.scf_cam_role.role_id
}
```

If the service role has already been enabled in the TencentCloud console, disable creation and keep the module for reference:

```hcl
module "scf_cam_role" {
  source = "../../tc-modules/modules/scf-cam-role"

  create_cam_strategy = false
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| create_cam_strategy | Whether to create the SCF service role and attach its policy. Set to `false` if the role has already been enabled in the TencentCloud console. | bool | `true` | no |

## Outputs

| Name | Description |
|:---:|:---|
| role_id | The unique ID of the CAM role, or `null` when `create_cam_strategy = false`. |

## Notes

* `create_cam_strategy` controls both `tencentcloud_cam_role.qcs_role` and `tencentcloud_cam_role_policy_attachment.attachment` via `count`; when it is `false`, no resources are created and `role_id` is `null`.
* `data.tencentcloud_cam_policies.policy` is read on every plan regardless of `create_cam_strategy`, because it is a data source without a `count`.
* The role name (`SCF_QcsRole`), trust document, and policy name (`QcloudAccessForScfRole`) are hard-coded in `main.tf`; they are not exposed as inputs.
* CAM role names are unique within an account. If `SCF_QcsRole` already exists, use `create_cam_strategy = false` to avoid a name conflict.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| tencentcloud | >= 1.81.0 |
