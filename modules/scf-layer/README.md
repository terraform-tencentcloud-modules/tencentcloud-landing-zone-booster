# terraform-tencentcloud-scf-layer

Terraform module which publishes **SCF layers** (`tencentcloud_scf_layer`) from a COS object or a local zip file.

The following resources are included.

* [Resource: SCF Layer](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/scf_layer)

Layers are created from the `layers` list and keyed by `layer_name`. Each layer always has one `content` block; the published `layer_version`, `code_sha_256` and `status` are computed by the provider and exposed as map outputs.

## Usage

```hcl
module "scf_layer" {
  source = "../../tc-modules/modules/scf-layer"

  layers = [
    {
      layer_name          = "my-layer"
      compatible_runtimes = ["Python3.6", "Python3.7"]
      description         = "shared dependencies"
      license_info        = "MIT"
      content = {
        cos_bucket_name   = "cos-1234567890"
        cos_object_name   = "layer.zip"
        cos_bucket_region = "ap-guangzhou"
      }
    },
    {
      layer_name          = "local-layer"
      compatible_runtimes = ["Nodejs10.15"]
      content = {
        zip_file = "./layers/local-layer.zip"
      }
    }
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| layers | List of layer configurations (see below). | `list(object)` | n/a | yes |

### `layers` object structure

| Name | Description | Required |
|------|-------------|:--------:|
| layer_name | Name of the layer; used as the `for_each` key. | yes |
| compatible_runtimes | Compatible runtimes, e.g. `["Python3.6", "Python3.7"]`. | yes |
| description | Description of the layer. | no |
| license_info | License info of the layer. | no |
| content | Source code of the layer (see below). | yes |
| content.cos_bucket_name | COS bucket name, e.g. `cos-1234567890`. Conflicts with `zip_file`. | no |
| content.cos_object_name | COS object name, must end with `.zip` or `.jar`. Conflicts with `zip_file`. | no |
| content.cos_bucket_region | COS bucket region. Conflicts with `zip_file`. | no |
| content.zip_file | Local zip file path. Conflicts with the `cos_*` fields. | no |

## Outputs

| Name | Description |
|:---:|:---|
| layer_ids | Map of layer name => layer ID. |
| layer_versions | Map of layer name => published layer version. |
| layer_code_sha_256 | Map of layer name => code SHA-256. |
| layer_status | Map of layer name => current layer status. |

## Notes

* `layers` is converted to a map with `for_each = { for l in var.layers : l.layer_name => l }`, so layer names must be unique; removing a layer from the list destroys it.
* `content` is a single required block (`MaxItems: 1`); supply either the three `cos_*` fields together or `zip_file`, never both — the provider declares `ConflictsWith` between them.
* `cos_object_name` must have the `.zip` or `.jar` suffix (provider validation).
* To bind layers to a function, pass `layer_name` and `layer_version` into the `layers` block of [scf-function](../scf-function).

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| tencentcloud | >= 1.81.0 |
