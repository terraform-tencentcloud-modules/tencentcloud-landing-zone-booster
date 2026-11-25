################################################################################
### Query the current effective origin ACL of the TEO zone
################################################################################
data "tencentcloud_teo_origin_acl" "this" {
  count = var.zone_id != null ? 1 : 0

  zone_id = var.zone_id
}

################################################################################
### Locals: flatten the origin ACL IP ranges (IPv4 + IPv6) into an address list
################################################################################
locals {
  # When `zone_id` is set, query the current effective origin ACL of the TEO
  # zone; otherwise fall back to the explicitly provided address lists.
  use_teo_query = var.zone_id != null

  # Extract IPv4 / IPv6 subnets from the TEO origin ACL when querying, or use
  # the provided parameters directly.
  teo_ipv4    = try(data.tencentcloud_teo_origin_acl.this[0].origin_acl_info[0].current_origin_acl[0].entire_addresses[0].ipv4, [])
  teo_ipv6    = try(data.tencentcloud_teo_origin_acl.this[0].origin_acl_info[0].current_origin_acl[0].entire_addresses[0].ipv6, [])
  teo_version = try(data.tencentcloud_teo_origin_acl.this[0].origin_acl_info[0].current_origin_acl[0].version, "")

  ipv4_addresses = tolist(local.use_teo_query ? local.teo_ipv4 : var.origin_ipv4_addresses)
  ipv6_addresses = tolist(local.use_teo_query ? local.teo_ipv6 : var.origin_ipv6_addresses)

  # Total number of chunks needed to hold all ipv4 addresses.
  ipv4_chunk_count = ceil(length(local.ipv4_addresses) / var.addresses_per_template)
  ipv4_address_chunks = {
    # Map of chunk suffix (e.g. "01") to the slice of addresses for that chunk.
    for i in range(local.ipv4_chunk_count) :
    format("%s-%s-%s", var.address_template_name, "ipv4", format("%02d", i + 1)) => slice(
      local.ipv4_addresses,
      i * var.addresses_per_template,
      min((i + 1) * var.addresses_per_template, length(local.ipv4_addresses)),
    )
  }

  # Total number of chunks needed to hold all ipv6 addresses.
  ipv6_chunk_count = ceil(length(local.ipv6_addresses) / var.addresses_per_template)
  ipv6_address_chunks = {
    # Map of chunk suffix (e.g. "01") to the slice of addresses for that chunk.
    for i in range(local.ipv6_chunk_count) :
    format("%s-%s-%s", var.address_template_name, "ipv6", format("%02d", i + 1)) => slice(
      local.ipv6_addresses,
      i * var.addresses_per_template,
      min((i + 1) * var.addresses_per_template, length(local.ipv6_addresses)),
    )
  }

  # Collected template IDs for each address family.
  ipv4_template_ids = [for t in tencentcloud_address_template.ipv4 : t.id]
  ipv6_template_ids = [for t in tencentcloud_address_template.ipv6 : t.id]

  # A single TencentCloud address template group has a hard limit on the number
  # of member templates it can hold, so the template ID list is split into
  # chunks of `templates_per_group` (default 20). Each chunk becomes its own
  # group.
  # Total number of chunks needed to hold all ipv4 addresses.
  ipv4_group_chunk_count = ceil(length(local.ipv4_template_ids) / var.templates_per_group)
  ipv4_group_chunks = {
    for i in range(local.ipv4_group_chunk_count) :
    format("%s-%s-%s", var.address_template_name, "ipv4-group", format("%02d", i + 1)) => slice(
      local.ipv4_template_ids,
      i * var.templates_per_group,
      min((i + 1) * var.templates_per_group, length(local.ipv4_template_ids)),
    )
  }

  # Total number of chunks needed to hold all ipv6 addresses.
  ipv6_group_chunk_count = ceil(length(local.ipv6_template_ids) / var.templates_per_group)
  ipv6_group_chunks = {
    for i in range(local.ipv6_group_chunk_count) :
    format("%s-%s-%s", var.address_template_name, "ipv6-group", format("%02d", i + 1)) => slice(
      local.ipv6_template_ids,
      i * var.templates_per_group,
      min((i + 1) * var.templates_per_group, length(local.ipv6_template_ids)),
    )
  }
}

################################################################################
### Address template built from the TEO origin ACL IP ranges
################################################################################
resource "tencentcloud_address_template" "ipv4" {
  for_each = local.ipv4_address_chunks

  name      = each.key
  addresses = each.value
}

resource "tencentcloud_address_template" "ipv6" {
  for_each = local.ipv6_address_chunks

  name      = each.key
  addresses = each.value
}

################################################################################
### Address template group
################################################################################
resource "tencentcloud_address_template_group" "ipv4" {
  for_each = local.ipv4_group_chunks

  name         = format("%s-%s", each.key, local.teo_version)
  template_ids = each.value
}

resource "tencentcloud_address_template_group" "ipv6" {
  for_each = local.ipv6_group_chunks

  name         = format("%s-%s", each.key, local.teo_version)
  template_ids = each.value
}