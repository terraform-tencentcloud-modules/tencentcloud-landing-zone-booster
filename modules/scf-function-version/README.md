# terraform-tencentcloud-scf-function-version

Terraform module which publishes a **version** of an existing SCF function (`tencentcloud_scf_function_version`).

The following resources are included.

* [Resource: SCF Function Version](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/scf_function_version)

Create calls `PublishVersion`; the published version number is computed by the provider and exposed as `function_version`. This module creates one version per module call; call it multiple times to publish more versions.

## Usage

```hcl
module "scf_function_version" {
  source = "../../tc-modules/modules/scf-function-version"

  function_name = "my-func"
  namespace     = "default"
  description   = "release v1"
}

output "version" {
  value = module.scf_function_version.function_version
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| function_name | Name of the released function. ForceNew. | string | n/a | yes |
| namespace | SCF function namespace. ForceNew. | string | `null` | no |
| description | Description of the released version. ForceNew. | string | `null` | no |

## Outputs

| Name | Description |
|:---:|:---|
| function_version | Version of the released function (e.g. `1`), computed by the provider. |

## Notes

* All three inputs are ForceNew in the provider; changing any of them replaces the version resource.
* The resource ID has the form `functionName#namespace#functionVersion`; an existing version can be imported with `terraform import tencentcloud_scf_function_version.this <function_name>#<namespace>#<function_version>`.
* Deleting the resource calls `DeleteFunction` for that specific version; it does not delete `$LATEST` or the function itself.
* The function itself is created by [scf-function](../scf-function); aliases and traffic routing are configured by [scf-function-alias](../scf-function-alias).

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| tencentcloud | >= 1.81.0 |
