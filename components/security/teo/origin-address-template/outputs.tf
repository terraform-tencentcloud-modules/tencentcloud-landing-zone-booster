output "ipv4_address_ids" {
  value       = [for t in tencentcloud_address_template.ipv4 : t.id]
  description = "IPv4 subnets extracted from the TEO origin ACL."
}

output "ipv6_address_ids" {
  value       = [for t in tencentcloud_address_template.ipv6 : t.id]
  description = "IPv6 subnets extracted from the TEO origin ACL."
}

output "ip_address_ids" {
  value = concat(
    [for t in tencentcloud_address_template.ipv4 : t.id],
    [for t in tencentcloud_address_template.ipv6 : t.id],
  )
  description = "IDs of the IPv4 and IPv6 address templates built from the TEO origin ACL."
}

output "ipv4_group_ids" {
  value       = [for g in tencentcloud_address_template_group.ipv4 : g.id]
  description = "IDs of the IPv4 address template groups built from the TEO origin ACL."
}

output "ipv6_group_ids" {
  value       = [for g in tencentcloud_address_template_group.ipv6 : g.id]
  description = "IDs of the IPv6 address template groups built from the TEO origin ACL."
}

output "ip_group_ids" {
  value = concat(
    [for g in tencentcloud_address_template_group.ipv4 : g.id],
    [for g in tencentcloud_address_template_group.ipv6 : g.id],
  )
  description = "ID groups of the IPv4 and IPv6 address templates built from the TEO origin ACL."
}
