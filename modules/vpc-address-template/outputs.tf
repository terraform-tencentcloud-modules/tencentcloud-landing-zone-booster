output "address_template_ids" {
  value       = [for t in tencentcloud_address_template.this : t.id]
  description = "List of IDs of the created address templates."
}

output "address_templates" {
  value = {
    for k, t in tencentcloud_address_template.this :
    t.name => t.id
  }
  description = "Map of address template name to its id."
}