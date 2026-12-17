# terraform-tencentcloud-scf-reserved-concurrency-config

Terraform module which sets the **reserved concurrency memory quota** of a single SCF function (`tencentcloud_scf_reserved_concurrency_config`).

The following resources are included.

* [Resource: SCF Reserved Concurrency Config](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/scf_reserved_concurrency_config)

One configuration is created per `function_name` + `namespace` pair; the upper limit for the total reserved quota is the user's total concurrency memory minus 12800. Create calls `PutReservedConcurrencyConfig`, Read calls `GetReservedConcurrencyConfig`.

## Usage

```hcl
module "scf_reserved_concurrency" {
  source = "../../tc-modules/modules/scf-reserved-concurrency-config"

  function_name            = "my-func"
  namespace                = "default"
  reserved_concurrency_mem = 256
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| function_name | SCF function name. ForceNew. | string | n/a | yes |
| namespace | SCF function namespace; defaults to `default`. ForceNew. | string | `null` | no |
| reserved_concurrency_mem | Reserved memory quota of the function. ForceNew. | number | n/a | yes |

## Outputs

`outputs.tf` declares ten outputs (`namespace_ids`, `layer_ids`, `layer_versions`, `function_id`, `function_name`, `function_namespace`, `function_status`, `function_trigger_info`, `trigger_config_ids`, `custom_domain_ids`), but they are copy-pasted from the `scf` module and reference resources that this module does not declare. See the known issue in Notes.

## Notes

* **Known issue:** the ten outputs in `outputs.tf` all produce `Error: Reference to undeclared resource`, so `terraform validate` / `terraform plan` on the module fails even though the resource configuration itself is valid. Replace them with the outputs of this module, e.g. `output "id" { value = tencentcloud_scf_reserved_concurrency_config.reserved.id }`, or clear `outputs.tf`.
* All three arguments are ForceNew in the provider; changing any of them replaces the configuration.
* The function itself is created by [scf-function](../scf-function); version-level provisioned concurrency is handled by [scf-provisioned-concurrency-config](../scf-provisioned-concurrency-config).

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| tencentcloud | >= 1.81.0 |
