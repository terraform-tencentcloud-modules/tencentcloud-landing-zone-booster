# terraform-tencentcloud-scf-trigger

Terraform module which creates **SCF triggers** (`tencentcloud_scf_trigger`) for one function: timer, COS, CKafka or HTTP (Function URL) triggers.

The following resources are included.

* [Resource: SCF Trigger](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/scf_trigger)

Triggers are created from the `triggers` list and keyed by `trigger_name`, falling back to `url-trigger` for `http` triggers (where the provider does not accept a `trigger_name`). `function_name`, `namespace` and `qualifier` are module-level inputs shared by all triggers.

## Usage

```hcl
module "scf_trigger" {
  source = "../../tc-modules/modules/scf-trigger"

  function_name = "my-func"
  namespace     = "default"
  qualifier     = "$LATEST"

  triggers = [
    {
      type            = "timer"
      trigger_name    = "timer-trigger"
      trigger_desc    = "0 */5 * * * * *"
      enable          = "OPEN"
      custom_argument = "arg"
      description     = "timer desc"
    },
    {
      type         = "cos"
      trigger_name = "mybucket.cos.ap-guangzhou.myqcloud.com"
      trigger_desc = jsonencode({ event = "cos:ObjectCreated:*" })
      enable       = "CLOSE"
    },
    {
      # HTTP / Function URL trigger: trigger_name must be omitted
      type         = "http"
      trigger_desc = jsonencode({ AuthType = "NONE" })
    }
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| function_name | SCF function name that the triggers bind to. | string | n/a | yes |
| namespace | SCF function namespace. | string | `"default"` | no |
| qualifier | Function version or alias that the triggers point to. | string | `"$LATEST"` | no |
| triggers | List of trigger configurations (see below). | `list(object)` | n/a | yes |

### `triggers` object structure

| Name | Description | Required |
|------|-------------|:--------:|
| type | Trigger type: `cos`, `timer`, `ckafka`, `http`. | yes |
| trigger_name | Trigger name; must be omitted for `http`, required for other types. For `cos` it must match `<bucket>.cos.<region>.myqcloud.com`. Used as the `for_each` key. | conditional |
| trigger_desc | Trigger description parameter (cron string for `timer`, JSON string for `http`/`cos`/`ckafka`). | no |
| enable | `OPEN` (enabled) or `CLOSE` (disabled). | no |
| custom_argument | User custom parameter, only supported by `timer` triggers. | no |
| description | Trigger description. | no |

## Outputs

| Name | Description |
|:---:|:---|
| trigger_ids | Map of trigger key => trigger ID. |
| trigger_names | Map of trigger key => resolved trigger name. |
| trigger_attributes | Map of trigger key => `trigger_attribute` returned by the API. |
| available_statuses | Map of trigger key => trigger available status. |

## Notes

* `triggers` is converted to a map with `for_each = { for t in var.triggers : coalesce(t.trigger_name, "url-trigger") => t }`, so each trigger name can appear only once; removing a trigger from the list destroys it.
* The provider validates `trigger_name` by type: it must not be set for `http` (the provider uses `url-trigger` internally), it is required for all other types, and `cos` triggers require the `<bucket>.cos.<region>.myqcloud.com` format. Four variable validations in `variables.tf` implement these rules plus the `type` / `enable` value checks.
* **Known issue:** those four validation blocks currently iterate `var.configs`, but the variable is named `var.triggers`. `terraform validate` fails with four `Error: Invalid variable validation condition ... The condition for variable "triggers" must refer to var.triggers`. Replace `var.configs` with `var.triggers` in the four conditions; the rest of the module is valid (verified with `Plan: 3 to add` for timer/cos/http triggers in a temporary copy).
* Do not use this module together with `tencentcloud_scf_trigger_config` or the inline `triggers` block of `tencentcloud_scf_function` — the provider documents these as conflicting. The function itself is created by [scf-function](../scf-function).

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| tencentcloud | >= 1.81.0 |
