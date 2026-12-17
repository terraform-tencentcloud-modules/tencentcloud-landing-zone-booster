# terraform-tencentcloud-scf-terminate-async-event

Terraform module which **terminates an in-progress asynchronous invocation** of an SCF function (`tencentcloud_scf_terminate_async_event`).

The following resources are included.

* [Resource: SCF Terminate Async Event](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/scf_terminate_async_event)

Create calls `TerminateAsyncEvent` with the target `invoke_request_id`; the provider stores that ID as the resource ID. One termination is issued per module call.

## Usage

```hcl
module "scf_terminate_async_event" {
  source = "../../tc-modules/modules/scf-terminate-async-event"

  function_name     = "my-func"
  invoke_request_id = "9de9405a-e33a-498d-bb59-e80b7bed1191"
  namespace         = "default"
  grace_shutdown    = true
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| function_name | SCF function name. ForceNew. | string | n/a | yes |
| invoke_request_id | ID of the invocation request to terminate. ForceNew. | string | n/a | yes |
| namespace | SCF function namespace. ForceNew. | string | `null` | no |
| grace_shutdown | Whether to enable grace shutdown; when `true`, a SIGTERM signal is sent to the specified request. ForceNew. | bool | `false` | no |

## Outputs

| Name | Description |
|:---:|:---|
| invoke_request_id | Terminated invocation request ID (the resource ID). |

## Notes

* All four arguments are ForceNew and the provider's Read and Delete are no-ops: creating the resource triggers a `TerminateAsyncEvent` call exactly once, and changing any input replaces the resource and issues the termination again. Removing the module from configuration does not undo the termination.
* `grace_shutdown = true` sends a SIGTERM signal to the request; see [Sending termination signal](https://www.tencentcloud.com/document/product/583/63969).
* The asynchronous invocation itself is created by [scf-invoke-function](../scf-invoke-function) with `invocation_type = "Event"`; the function is created by [scf-function](../scf-function).

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| tencentcloud | >= 1.81.0 |
