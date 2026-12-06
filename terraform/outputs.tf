output "service_plan_ids" {
  description = "Map of App Service Plan IDs."
  value       = { for k, m in module.app_service_plans : k => m.id }
}

output "vm_ids" {
  description = "Map of Linux VM IDs."
  value       = { for k, m in module.linux_vms : k => m.vm_id }
}
