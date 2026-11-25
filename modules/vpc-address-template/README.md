## terraform-tencentcloud-vpc-address-template

Terraform module which creates a **TencentCloud address template** (`tencentcloud_address_template`).

The following resources are included.

* [Resource: Address Template](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/address_template)

An address template groups IP addresses / CIDR blocks / IP ranges so they can be reused as a single reference in security groups, network ACLs and other firewall rules.

## Usage

```hcl
module "vpc_address_template" {
  source = "git::https://github.com/terraform-tencentcloud-modules/terraform-tencentcloud-vpc-address-template.git"

  address_template_name       = "credit-vpc-allowlist"
  address_template_description = "Allowlist for internal VPC CIDRs."
  # Input addresses are split into chunks of `addresses_per_template` (default 20)
  # and each chunk is created as a separate address template with a numeric suffix,
  # e.g. credit-vpc-allowlist-01, credit-vpc-allowlist-02.
  addresses = [
    "10.0.0.0/24",
    "10.0.1.0/24",
    "10.0.0.1-10.0.0.100"
    # ... up to more than 20 addresses; they will be auto chunked
  ]

  tags = {
    env = "nonprod"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| address_template_name | Name prefix of the TencentCloud address templates to create. A numeric suffix is appended for each chunk (e.g. name-01). | string | n/a | yes |
| addresses | List of IP addresses / CIDR blocks / IP ranges to include in the address templates. | list(string) | n/a | yes |
| addresses_per_template | Maximum number of addresses per address template. The input list is split into chunks of this size. | number | `20` | no |
| address_template_description | Description of the TencentCloud address templates. | string | `""` | no |
| tags | A map of tags to assign to the address templates. | map(string) | `{}` | no |

## Outputs

| Name | Description |
|:---:|:---|
| address_template_ids | List of IDs of the created address templates. |

## Authors

Created and maintained by [TencentCloud](https://github.com/terraform-tencentcloud-modules/terraform-tencentcloud-vpc-address-template)

## License

Mozilla Public License Version 2.0.
See LICENSE for full details.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.1.0 |
| tencentcloud | >= 1.82.61 |
