################################################################################
### Locals
# The input address list is split into chunks of `addresses_per_template`
# (default 20) because a single TencentCloud address template has a hard limit
# on the number of entries it can hold. Each chunk becomes its own template.
################################################################################
locals {
  # Total number of chunks needed to hold all addresses.
  chunk_count = ceil(length(var.addresses) / var.addresses_per_template)

  # Map of chunk suffix (e.g. "01") to the slice of addresses for that chunk.
  address_chunks = {
    for i in range(local.chunk_count) :
    format("%s-%s", var.address_template_name, format("%02d", i + 1)) => slice(
      var.addresses,
      i * var.addresses_per_template,
      min((i + 1) * var.addresses_per_template, length(var.addresses)),
    )
  }
}

################################################################################
### Address templates
################################################################################
resource "tencentcloud_address_template" "this" {
  for_each = local.address_chunks

  name      = each.key
  addresses = each.value
}