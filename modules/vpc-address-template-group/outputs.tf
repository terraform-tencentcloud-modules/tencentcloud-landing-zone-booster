output "address_template_group_ids" {
  value       = [for g in tencentcloud_address_template_group.this : g.id]
  description = "List of IDs of the created address template groups."
}

output "address_template_groups" {
  value = {
    for k, g in tencentcloud_address_template_group.this :
    g.name => g.id
  }
  description = "Map of address template group name to its id and member template IDs."
}