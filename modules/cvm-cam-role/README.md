# terraform-tencentcloud-cvm-cam-role

Terraform module which creates the CVM service-linked CAM role `CVM_QcsRole` and attaches the preset policy `QcloudKMSAccessForCVMRole` (`tencentcloud_cam_role` / `tencentcloud_cam_role_policy_attachment`). This role is required when CVM accesses KMS on behalf of the user, e.g. for CVM instance disk encryption.

The following resources are included.

* [Resource: CAM Role](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_role)
* [Resource: CAM Role Policy Attachment](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cam_role_policy_attachment)

The role trust policy is a hard-coded `version: "2.0"` document that allows `cvm.qcloud.com` to assume the role via `name/sts:AssumeRole`. The policy is attached by its numeric ID `951635`, so no policy lookup data source is used.

## Usage

```hcl
module "cvm_cam_role" {
  source = "../../tc-modules/modules/cvm-cam-role"

  create_qcs_role = true
}

output "cvm_role_id" {
  value = module.cvm_cam_role.role_id
}
```

If the service role has already been enabled in the TencentCloud console, disable creation to avoid a role name conflict:

```hcl
module "cvm_cam_role" {
  source = "../../tc-modules/modules/cvm-cam-role"

  create_qcs_role = false
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| create_qcs_role | Whether to create the CVM service role and attach the KMS access policy; set to `false` when the role was enabled via the console. | bool | `true` | no |

## Outputs

| Name | Description |
|:---:|:---|
| role_id | The unique ID of the CAM role, or `null` when `create_qcs_role = false`. |

## Notes

* `create_qcs_role` gates both `tencentcloud_cam_role.QcsRole` and `tencentcloud_cam_role_policy_attachment.attachment` with `count = var.create_qcs_role ? 1 : 0`. With `false`, no resources are created and `role_id` evaluates to `null` via `try(tencentcloud_cam_role.QcsRole.0.id, null)`.
* The attachment uses `role_id = tencentcloud_cam_role.QcsRole.0.id`, so the policy is attached to the role created by this module only; `policy_id` is the hard-coded string `"951635"` (`QcloudKMSAccessForCVMRole`).
* The role name (`CVM_QcsRole`), trust document and description are hard-coded in `main.tf` and are not exposed as inputs. The trust document is written as a heredoc JSON string; the provider's `document` attribute has a `DiffSuppressFunc` that compares parsed JSON, so formatting differences do not cause a diff.
* `name` on `tencentcloud_cam_role` and `role_id` / `policy_id` on `tencentcloud_cam_role_policy_attachment` are all `ForceNew` in the provider. The attachment resource ID is `<role_id>#<policy_id>`.
* CAM role names are unique within an account. The provider's create path treats `RoleNameInUse` as a non-retryable error, so use `create_qcs_role = false` if `CVM_QcsRole` already exists (for example after enabling the role in the console).
* A more configurable generic role module is available at [cam-role](../cam-role); other service-linked roles are provided by [scf-cam-role](../scf-cam-role), [cam-role-with-oidc](../cam-role-with-oidc) and [cam-role-with-saml](../cam-role-with-saml).

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 0.13 |
| tencentcloud | > 1.18.1 |
