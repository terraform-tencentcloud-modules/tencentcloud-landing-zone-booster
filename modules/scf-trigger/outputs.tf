################################################################################
### Trigger Outputs
################################################################################
output "trigger_ids" {
  description = "Map of trigger key => trigger ID"
  value = {
    for k, v in tencentcloud_scf_trigger.triggers : k => v.id
  }
}

output "trigger_names" {
  description = "Map of trigger key => resolved trigger name"
  value = {
    for k, v in tencentcloud_scf_trigger.triggers : k => v.trigger_name
  }
}

output "trigger_attributes" {
  description = "Map of trigger key => trigger description attribute returned by the API"
  value = {
    for k, v in tencentcloud_scf_trigger.triggers : k => v.trigger_attribute
  }
}

output "available_statuses" {
  description = "Map of trigger key => trigger available status"
  value = {
    for k, v in tencentcloud_scf_trigger.triggers : k => v.available_status
  }
}
