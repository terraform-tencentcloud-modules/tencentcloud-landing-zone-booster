## terraform-teo-origin-address-template

Terraform component which queries the **TEO origin ACL** IP ranges of a site and creates a **TencentCloud address template** (`tencentcloud_address_template`) from them.

The following resources / data sources are included.

* [Data Source: TEO Origin ACL](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/data-sources/teo_origin_acl)
* [Resource: Address Template](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/address_template)

The component reads the **current effective** origin ACL (`origin_acl_info[0].current_origin_acl[0].entire_addresses`), merges its `ipv4` and `ipv6` subnets into a single address list, and writes them into an address template. This is typically used to allow-list TEO edge nodes on an origin firewall (e.g. CVM security groups / CLB).

> When origin protection is not enabled for the zone, the origin ACL lists are empty and the address template will be created with an empty `addresses` list.

## Usage

```hcl
module "teo_origin_address_template" {
  source = "../../tc-modules/components/security/teo/origin-address-template"

  zone_id                   = "zone-3fkff38fyw8s"
  address_template_name     = "teo-origin-acl"
  address_template_description = "Address template generated from TEO origin ACL IP ranges."
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| zone_id | The TEO site (zone) ID whose origin ACL IP ranges will be queried. | string | n/a | yes |
| address_template_name | Name of the TencentCloud address template to create from the origin ACL IP ranges. | string | n/a | yes |
| address_template_description | Description of the TencentCloud address template. | string | `"Address template generated from TEO origin ACL IP ranges."` | no |

## Outputs

| Name | Description |
|:---:|:---|
| address_template_id | ID of the created address template. |
| addresses | Combined list of IPv4 and IPv6 addresses from the TEO origin ACL. |
| ipv4_addresses | IPv4 subnets extracted from the TEO origin ACL. |
| ipv6_addresses | IPv6 subnets extracted from the TEO origin ACL. |
| origin_acl_status | Origin protection status. Valid values: online, offline, updating. |

## Authors

Created and maintained by [TencentCloud](https://github.com/terraform-tencentcloud-modules/terraform-teo-origin-address-template)

## License

Mozilla Public License Version 2.0.
See LICENSE for full details.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.1.0 |
| tencentcloud | >= 1.82.61 |
