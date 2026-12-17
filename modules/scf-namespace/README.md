# terraform-tencentcloud-scf-namespace

Terraform module which creates **SCF namespaces** (`tencentcloud_scf_namespace`) for isolating functions, triggers and other SCF resources.

The following resources are included.

* [Resource: SCF Namespace](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/scf_namespace)

Namespaces are created from the `namespaces` list and keyed by `namespace`. The default namespace (`default`) already exists, so it does not need to be created by this module.

## Usage

```hcl
module "scf_namespace" {
  source = "../../tc-modules/modules/scf-namespace"

  namespaces = [
    {
      namespace   = "staging"
      description = "staging functions"
    },
    {
      namespace = "prod"
    }
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| namespaces | List of namespace configurations (see below). | `list(object)` | n/a | yes |

### `namespaces` object structure

| Name | Description | Required |
|------|-------------|:--------:|
| namespace | Name of the SCF namespace; used as the `for_each` key. ForceNew. | yes |
| description | Description of the namespace. | no |

## Outputs

| Name | Description |
|:---:|:---|
| namespace_ids | Map of namespace name => namespace ID. |

## Notes

* `namespaces` is converted to a map with `for_each = { for n in var.namespaces : n.namespace => n }`, so names must be unique; removing a namespace from the list destroys it.
* `namespace` is ForceNew in the provider; renaming a namespace replaces the resource. `description` can be updated in place (`UpdateNamespace`).
* Create calls `CreateNamespace`, Read calls `ListNamespaces`, Delete calls `DeleteNamespace`; `create_time`, `modify_time` and `type` are computed by the provider but not exposed as outputs by this module.
* The namespace name can be passed as `namespace` to [scf-function](../scf-function) and the other SCF modules.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| tencentcloud | >= 1.81.0 |
