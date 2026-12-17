# terraform-tencentcloud-scf-provisioned-concurrency-config

Terraform module which configures **provisioned concurrency** for published versions of one SCF function (`tencentcloud_scf_provisioned_concurrency_config`), either statically or with concurrency-utilization-based autoscaling and scheduled actions.

The following resources are included.

* [Resource: SCF Provisioned Concurrency Config](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/scf_provisioned_concurrency_config)

Configurations are created from the `configs` list and keyed by `qualifier` (the function version number, which cannot be `$LATEST`). `function_name` and `namespace` are module-level inputs shared by all configurations.

## Usage

```hcl
module "scf_provisioned_concurrency" {
  source = "../../tc-modules/modules/scf-provisioned-concurrency-config"

  function_name = "my-func"
  namespace     = "default"

  configs = [
    {
      # Static provisioned concurrency + a scheduled scaling action
      qualifier                           = "1"
      version_provisioned_concurrency_num = 5
      trigger_actions = [
        {
          trigger_name                        = "scale-up"
          trigger_provisioned_concurrency_num = 10
          trigger_cron_config                 = "0 0 8 * * * *"
        }
      ]
    },
    {
      # Utilization-tracking autoscaling
      qualifier                           = "2"
      version_provisioned_concurrency_num = 0
      provisioned_type                    = "ConcurrencyUtilizationTracking"
      tracking_target                     = 0.7
      min_capacity                        = 1
      max_capacity                        = 10
    }
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| function_name | SCF function name. | string | n/a | yes |
| namespace | SCF function namespace. Defaults to `default` when omitted. | string | `null` | no |
| configs | List of provisioned concurrency configurations (see below). | `list(object)` | n/a | yes |

### `configs` object structure

| Name | Description | Required |
|------|-------------|:--------:|
| qualifier | Function version number (not `$LATEST`); used as the `for_each` key. | yes |
| version_provisioned_concurrency_num | Provisioned concurrency amount. Must be `0` for `ConcurrencyUtilizationTracking`. | yes |
| provisioned_type | `Default` (static) or `ConcurrencyUtilizationTracking` (autoscaling by concurrency utilization). | no (`"Default"`) |
| tracking_target | Target concurrency utilization, range `(0,1)`. Required for autoscaling. | no |
| min_capacity | Minimum number of instances, cannot be smaller than `1`. Required for autoscaling. | no |
| max_capacity | Maximum number of instances. Required for autoscaling. | no |
| trigger_actions | Optional list of scheduled scaling actions (see below). | no |
| trigger_actions.trigger_name | Scheduled action name. | yes |
| trigger_actions.trigger_provisioned_concurrency_num | Target provisioned concurrency of the scheduled action. | yes |
| trigger_actions.trigger_cron_config | Cron expression with seven space-separated fields. | yes |
| trigger_actions.provisioned_type | Provision type of the action. | no (`"Default"`) |

## Outputs

This module exposes no outputs (`outputs.tf` is empty).

## Notes

* `configs` is converted to a map with `for_each = { for c in var.configs : c.qualifier => c }`, so each version can appear only once; removing a config from the list destroys that provisioned concurrency configuration.
* Three variable validations enforce the provider's autoscaling contract: `provisioned_type` is limited to `Default` / `ConcurrencyUtilizationTracking`; for `ConcurrencyUtilizationTracking` the `tracking_target`, `min_capacity` and `max_capacity` are all required and `version_provisioned_concurrency_num` must be `0`.
* `trigger_actions` blocks are generated with a `dynamic` block; omitting it produces no scheduled actions.
* All resource arguments are ForceNew in the provider: Create calls `PutProvisionedConcurrencyConfig`, Delete calls `DeleteProvisionedConcurrencyConfig`, Read calls `GetProvisionedConcurrencyConfig`.
* A published function version can be created by [scf-function-version](../scf-function-version); fixed reserved concurrency is handled by [scf-reserved-concurrency-config](../scf-reserved-concurrency-config).

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| tencentcloud | >= 1.81.0 |
