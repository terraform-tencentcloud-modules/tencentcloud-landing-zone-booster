# terraform-tencentcloud-scf-function-event-invoke-config

Terraform module which configures the **asynchronous event invoke configuration** of a single SCF function (`tencentcloud_scf_function_event_invoke_config`): the number of retry attempts on user errors and the message retention period.

The following resources are included.

* [Resource: SCF Function Event Invoke Config](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/scf_function_event_invoke_config)

One configuration is created per `function_name` + `namespace` pair; the provider resource ID has the form `function_name#namespace`.

## Usage

```hcl
module "scf_function_event_invoke_config" {
  source = "../../tc-modules/modules/scf-function-event-invoke-config"

  function_name = "my-func"
  namespace     = "default"

  async_trigger_retry_config = [
    { retry_num = 2 }
  ]
  async_trigger_msg_ttl = 24
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| function_name | SCF function name. | string | n/a | yes |
| namespace | SCF function namespace. Defaults to `default` when omitted. | string | `null` | no |
| async_trigger_retry_config | List of async retry configurations, currently `{ retry_num = ... }` (number of retry attempts). | `list(object)` | n/a | yes |
| async_trigger_msg_ttl | Message retention period (`msg_ttl`). | number | n/a | yes |

## Outputs

This module exposes no outputs (`outputs.tf` is empty).

## Notes

* `async_trigger_config` is always created with one block; `retry_config` blocks are generated with a `dynamic` block from `async_trigger_retry_config`, and `msg_ttl` comes from `async_trigger_msg_ttl`.
* Create and Update both call `UpdateFunctionEventInvokeConfig`; Read calls `GetFunctionEventInvokeConfig`. The provider's Delete is a no-op, so removing this module from the configuration does not delete the async configuration on the cloud side.
* An existing configuration can be imported with `terraform import tencentcloud_scf_function_event_invoke_config.invoke_configs <function_name>#<namespace>`.
* The function itself is created by [scf-function](../scf-function).

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| tencentcloud | >= 1.81.0 |
