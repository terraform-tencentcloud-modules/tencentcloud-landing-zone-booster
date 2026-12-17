# terraform-tencentcloud-scf-invoke-function

Terraform module which **invokes** an existing SCF function (`tencentcloud_scf_invoke_function`), supporting both synchronous (`RequestResponse`) and asynchronous (`Event`) invocations.

The following resources are included.

* [Resource: SCF Invoke Function](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/scf_invoke_function)

Create calls the `Invoke` API and stores the returned `FunctionRequestId` as the resource ID. The module creates one invocation per module call; call it multiple times (or use `for_each` on the module) for multiple invocations.

## Usage

```hcl
module "scf_invoke_function" {
  source = "../../tc-modules/modules/scf-invoke-function"

  function_name   = "my-func"
  namespace       = "default"
  invocation_type = "RequestResponse"
  qualifier       = "2"
  client_context  = jsonencode({ key = "value" })
  log_type        = "Tail"
  routing_key     = jsonencode({ User = "vip" })
}

output "request_id" {
  value = module.scf_invoke_function.function_request_id
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| function_name | SCF function name. | string | n/a | yes |
| namespace | SCF function namespace. | string | `null` | no |
| invocation_type | `RequestResponse` (synchronous, default and recommended) or `Event` (asynchronous). Synchronous invocations have a max timeout of 300s. Validated by the module. | string | `null` | no |
| qualifier | Version or alias of the function; defaults to `$LATEST`. | string | `null` | no |
| client_context | Function running parameter in JSON format (the event input parameter). Max 6 MB for synchronous, 128 KB for asynchronous invocations. Must be valid JSON. | string | `null` | no |
| log_type | Log type; should be null for async invocations. | string | `null` | no |
| routing_key | Traffic routing config in JSON format, e.g. `{k:v}` where both `k` and `v` are strings; up to 1024 bytes. Must be valid JSON. | string | `null` | no |

## Outputs

| Name | Description |
|:---:|:---|
| function_request_id | Function request ID returned by the invocation (the resource ID). |

## Notes

* All arguments are ForceNew and the provider's Read and Delete are no-ops: creating the resource triggers an `Invoke` call exactly once, and changing any input replaces the resource and triggers another invocation. Removing the module from configuration does not undo the invocation.
* Variable validation rejects an `invocation_type` other than `RequestResponse`/`Event`, and invalid JSON in `client_context` or `routing_key`.
* For a purely synchronous invocation via the `InvokeFunction` API, use [scf-sync-invoke-function](../scf-sync-invoke-function); to terminate an asynchronous invocation, use [scf-terminate-async-event](../scf-terminate-async-event).
* The function itself is created by [scf-function](../scf-function).

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| tencentcloud | >= 1.81.0 |
