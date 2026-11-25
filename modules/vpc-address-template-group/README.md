## terraform-tencentcloud-vpc-address-template-group

Terraform module which creates a **TencentCloud address template group** (`tencentcloud_address_template_group`).

The following resources are included.

* [Resource: Address Template Group](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/address_template_group)

An address template group aggregates multiple address templates into a single reference so they can be reused together in security groups and other firewall rules. This module is typically paired with the [vpc-address-template](../vpc-address-template) module: that module splits a large address list into chunked templates (each capped at 20 entries), and this module groups those templates.

Because a single TencentCloud address template group also has a hard limit on the number of member templates it can hold, the input `template_ids` is automatically split into chunks of `templates_per_group` (default 20). Each chunk is created as a separate group with a numeric suffix (e.g. `credit-vpc-allowlist-group-01`, `-02`).

## Usage

```hcl
module "vpc_address_template" {
  source = "../vpc-address-template"

  address_template_name = "credit-vpc-allowlist"
  addresses = [
    "10.0.0.0/24",
    "10.0.1.0/24",
    "10.0.0.1-10.0.0.100"
    # ... more than 20 entries are auto chunked into multiple templates
  ]
}

module "vpc_address_template_group" {
  source = "../vpc-address-template-group"

  group_name  = "credit-vpc-allowlist-group"
  template_ids = module.vpc_address_template.address_template_ids
  # template_ids are auto chunked into groups of 20 (templates_per_group)
}
```

You can also pass an explicit list of already-existing template IDs:

```hcl
module "vpc_address_template_group" {
  source = "../vpc-address-template-group"

  group_name = "credit-vpc-allowlist-group"
  template_ids = [
    "ipm-xxxxxxxx",
    "ipm-yyyyyyyy"
    # ... more than 20 IDs are auto chunked into multiple groups
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| group_name | Name prefix of the TencentCloud address template groups to create. A numeric suffix is appended for each chunk (e.g. name-01). | string | n/a | yes |
| template_ids | List of address template IDs to include in the address template groups. | list(string) | n/a | yes |
| templates_per_group | Maximum number of template IDs per address template group. The input list is split into chunks of this size. | number | `20` | no |

## Outputs

| Name | Description |
|:---:|:---|
| address_template_group_ids | List of IDs of the created address template groups. |
| address_template_group_names | List of names of the created address template groups. |
| address_template_groups | Map of address template group name to its id and member template IDs. |

## Authors

Created and maintained by [TencentCloud](https://github.com/terraform-tencentcloud-modules/terraform-tencentcloud-vpc-address-template-group)

## License

Mozilla Public License Version 2.0.
See LICENSE for full details.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.1.0 |
| tencentcloud | >= 1.82.61 |
