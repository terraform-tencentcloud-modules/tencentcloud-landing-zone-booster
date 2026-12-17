# terraform-tencentcloud-scf-sync-invoke-function

Terraform module which performs a **synchronous invocation** of an existing SCF function (`tencentcloud_scf_sync_invoke_function`) through the `InvokeFunction` API.

The following resources are included.

* [Resource: SCF Sync Invoke Function](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/scf_sync_invoke_function)

Create calls `InvokeFunction` and stores the returned `FunctionRequestId` as the resource ID. The module creates one invocation per module call; call it multiple times (or use `for_each` on the module) for multiple invocations.

## Usage

```hcl
module "scf_sync_invoke_function" {
  source = "../../tc-modules/modules/scf-sync-invoke-function"

  function_name = "my-func"
  namespace     = "default"
  qualifier     = "2"
  event         = jsonencode({ key = "value" })
  log_type      = "Tail"
  routing_key   = jsonencode({ User = "vip" })
}

output "request_id" {
  value = module.scf_sync_invoke_function.function_request_id
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| function_name | SCF function name. | string | n/a | yes |
| namespace | SCF function namespace; `default` is used if left empty. | string | `null` | no |
| qualifier | Version or alias of the function; defaults to `$DEFAULT`. | string | `null` | no |
| event | Function running parameter in JSON format (the event input parameter), max 6 MB. Must be valid JSON. | string | `null` | no |
| log_type | `None` (default) or `Tail`; `Tail` includes up to 4KB of function execution log in the response. Validated by the module. | string | `null` | no |
| routing_key | Traffic routing config in JSON format, e.g. `{k:v}` where both `k` and `v` are strings; up to 1024 bytes. Must be valid JSON. | string | `null` | no |

## Outputs

| Name | Description |
|:---:|:---|
| function_request_id | Function request ID returned by the invocation (the resource ID). |

## Notes

* All arguments are ForceNew and the provider's Read and Delete are no-ops: creating the resource triggers an `InvokeFunction` call exactly once, and changing any input replaces the resource and triggers another invocation. Removing the module from configuration does not undo the invocation.
* Variable validation rejects a `log_type` other than `None`/`Tail`, and invalid JSON in `event` or `routing_key`.
* For `Invoke`-based invocations (including asynchronous `Event` mode), use [scf-invoke-function](../scf-invoke-function); to terminate an asynchronous invocation, use [scf-terminate-async-event](../scf-terminate-async-event).
* The function itself is created by [scf-function](../scf-function).

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| tencentcloud | >= 1.81.0 |
