# terraform-tencentcloud-cfs-sign-up

Terraform module which activates (signs up for) the **TencentCloud Cloud File Storage (CFS)** service for the current account by creating a `tencentcloud_cfs_sign_up_cfs_service` resource.

The following resources are included.

* [Resource: CFS Sign Up CFS Service](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cfs_sign_up_cfs_service)

CFS has to be activated once before file systems and other CFS resources can be created. The provider calls `SignUpCfsService` on create and `DescribeCfsServiceStatus` on read; the resource has no configurable arguments, only the computed `cfs_service_status` attribute (`creating` = activating, `created` = activated). This module is typically applied before the [cfs](../cfs) module.

## Usage

```hcl
module "cfs_sign_up" {
  source = "../../tc-modules/modules/cfs-sign-up"
}

output "cfs_service_status" {
  value = module.cfs_sign_up.cfs_status
}
```

To make the activation an explicit dependency of a CFS file system:

```hcl
module "cfs" {
  source = "../../tc-modules/modules/cfs"

  name              = "credit-lms-staging-cfs"
  availability_zone = "ap-johorbahru-1"
  access_group_id   = "pgroup-xxxxxxxx"
  vpc_id            = "vpc-xxxxxxxx"
  subnet_id         = "subnet-xxxxxxxx"

  depends_on = [module.cfs_sign_up]
}
```

## Inputs

This module has no input variables; `tencentcloud_cfs_sign_up_cfs_service` only exposes computed attributes.

## Outputs

| Name | Description |
|:---:|:---|
| cfs_status | Current status of the CFS service for this user. Valid values: `creating` (activating), `created` (activated). |

## Notes

* Delete is a no-op in the provider: `terraform destroy` removes the resource from state but does **not** deactivate the CFS service.
* The resource ID equals `cfs_service_status`, so it can be imported with `terraform import tencentcloud_cfs_sign_up_cfs_service.sign_up_cfs_service <status>`.
* The resource is created once per Terraform state; subsequent applies only refresh `cfs_service_status` through `DescribeCfsServiceStatus`.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.1.0 |
| tencentcloud | >= 1.81.174 |
