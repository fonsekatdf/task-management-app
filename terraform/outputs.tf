output "resource_group_name" {
  value = data.azurerm_resource_group.main.name
}

output "vm_public_ip" {
  value = azurerm_public_ip.main.ip_address
}

output "vm_name" {
  value = azurerm_linux_virtual_machine.main.name
}

output "ssh_command" {
  value = "ssh -i ~/.ssh/task_management_azure ${var.admin_username}@${azurerm_public_ip.main.ip_address}"
}
