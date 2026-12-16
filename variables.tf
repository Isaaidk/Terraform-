variable "azure_region" {
  description = "Región de Azure donde se crearán los recursos."
  type        = string
  default     = "eastus"
}

variable "resource_group_region" {
  description = "Región del grupo de recursos de Azure."
  type        = string
  default     = "eastus"
}

variable "tamano_vm" {
  description = "Tamaño de la máquina virtual Linux."
  type        = string
  default     = "Standard_B1s"
}

variable "ssh_public_key" {
  description = "Clave pública SSH para acceder a la máquina virtual."
  type        = string
  sensitive   = true
}
