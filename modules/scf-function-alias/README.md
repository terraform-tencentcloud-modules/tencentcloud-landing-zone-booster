# terraform-tencentcloud-scf-function-alias

Terraform module which creates **SCF function aliases** (`tencentcloud_scf_function_alias`) for one function, including optional traffic routing configuration.

The following resources are included.

* [Resource: SCF Function Alias](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/scf_function_alias)

Aliases are created from the `function_aliases` list and keyed by `name`. `function_name` and `function_version` (the master version pointed to by the aliases) are module-level inputs shared by every alias. `routing_config` supports weight-based and rule-based routing to additional versions.

## Usage

```hcl
module "scf_function_alias" {
  source = "../../tc-modules/modules/scf-function-alias"

  namespace        = "default"
  function_name    = "my-func"
  function_version = "1"

  function_aliases = [
    {
      name        = "prod"
      description = "production alias"
      routing_config = {
        # Random weight-based routing to another version
        additional_version_weights = [
          { version = "2", weight = 0.2 }
        ]
        # Rule-based routing (method: range or exact)
        additional_version_matches = [
          {
            version    = "2"
            key        = "invoke.headers.User"
            method     = "exact"
            expression = "vip"
          }
        ]
      }
    },
    {
      name = "canary"
    }
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| namespace | SCF function namespace. | string | `null` | no |
| function_name | SCF function name. | string | n/a | yes |
| function_version | Master version pointed to by the aliases, e.g. `$LATEST` or `1`. | string | n/a | yes |
| function_aliases | List of alias configurations (see below). | `list(object)` | n/a | yes |

### `function_aliases` object structure

| Name | Description | Required |
|------|-------------|:--------:|
| name | Alias name, unique within the function; used as the `for_each` key. | yes |
| description | Alias description. | no (`""`) |
| routing_config | Optional routing configuration object. | no |
| routing_config.additional_version_weights | Optional list of `{ version = ..., weight = ... }` for random weight-based routing. | no |
| routing_config.additional_version_matches | Optional list of `{ version, key, method, expression }` for rule-based routing; `method` is `range` or `exact`. | no |

## Outputs

| Name | Description |
|:---:|:---|
| alias_id | ID of the function alias. See the known issue in Notes before relying on it. |

## Notes

* `function_aliases` is converted to a map with `for_each = { for a in var.function_aliases : a.name => a }`, so alias names must be unique; removing an alias from the list destroys that alias.
* `routing_config`, `additional_version_weights` and `additional_version_matches` are emitted with nested `dynamic` blocks; omitted optional objects produce no block at all.
* The alias name must contain 1–64 letters, digits, `_` or `-`, and must start with a letter (provider requirement).
* **Known issue:** `outputs.tf` computes `alias_id` as `one(tencentcloud_scf_function_alias.alias[*].id)`. Because `alias` uses `for_each`, this raises `Error: Unsupported attribute ... This object does not have an attribute named "id"` during plan. Use `one([for a in tencentcloud_scf_function_alias.alias : a.id])` (valid only for at most one alias), or switch to a map output such as `{ for k, a in tencentcloud_scf_function_alias.alias : k => a.id }` for multiple aliases.
* The function itself is created by [scf-function](../scf-function); a published version can be created by [scf-function-version](../scf-function-version).

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| tencentcloud | >= 1.81.0 |
