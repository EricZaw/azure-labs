output "resource_group" {
  value = azurerm_resource_group.lab.name
}

output "vm_private_ip" {
  value = azurerm_network_interface.app01.private_ip_address
}