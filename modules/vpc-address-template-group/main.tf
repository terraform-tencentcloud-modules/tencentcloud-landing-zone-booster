################################################################################
### Locals
# The input template ID list is split into chunks of `templates_per_group`
# (default 20) because a single TencentCloud address template group has a hard
# limit on the number of member templates it can hold. Each chunk becomes its
# own group.
################################################################################
locals {
  # Total number of chunks needed to hold all template IDs.
  chunk_count = ceil(length(var.template_ids) / var.templates_per_group)

  # Map of chunk suffix (e.g. "01") to the slice of template IDs for that chunk.
  template_chunks = {
    for i in range(local.chunk_count) :
    format("%s-%s", var.group_name, format("%02d", i + 1)) => slice(
      var.template_ids,
      i * var.templates_per_group,
      min((i + 1) * var.templates_per_group, length(var.template_ids)),
    )
  }
}

################################################################################
### Address template groups
# A group aggregates multiple address templates (e.g. the chunked templates
# produced by the vpc-address-template module) into a single reference that can
# be used by security groups and other firewall rules.
################################################################################
resource "tencentcloud_address_template_group" "this" {
  for_each = local.template_chunks

  name         = each.key
  template_ids = each.value
}