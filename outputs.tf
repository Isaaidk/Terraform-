output "public_ip_address" {
  description = "Dirección IP pública de la máquina virtual."
  value       = azurerm_public_ip.dev.ip_address
}
