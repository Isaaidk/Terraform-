terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "dev" {
  name     = "techustart-dev-rg"
  location = var.resource_group_region
}

resource "azurerm_virtual_network" "dev" {
  name                = "techustart-dev-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = var.azure_region
  resource_group_name = azurerm_resource_group.dev.name
}

resource "azurerm_subnet" "dev" {
  name                 = "techustart-dev-subnet"
  resource_group_name  = azurerm_resource_group.dev.name
  virtual_network_name = azurerm_virtual_network.dev.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "dev" {
  name                = "techustart-dev-ip"
  location            = var.azure_region
  resource_group_name = azurerm_resource_group.dev.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_security_group" "dev" {
  name                = "techustart-dev-nsg"
  location            = var.azure_region
  resource_group_name = azurerm_resource_group.dev.name

  security_rule {
    name                       = "Allow-HTTP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_interface" "dev" {
  name                = "techustart-dev-nic"
  location            = var.azure_region
  resource_group_name = azurerm_resource_group.dev.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.dev.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.dev.id
  }
}

resource "azurerm_network_interface_security_group_association" "dev" {
  network_interface_id      = azurerm_network_interface.dev.id
  network_security_group_id = azurerm_network_security_group.dev.id
}

resource "azurerm_linux_virtual_machine" "dev" {
  name                            = "techustart-dev-vm"
  resource_group_name             = azurerm_resource_group.dev.name
  location                        = var.azure_region
  size                            = var.tamano_vm
  admin_username                  = "azureuser"
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.dev.id,
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = var.tamano_vm == "Standard_B2ps_v2" ? "22_04-lts-arm64" : "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(<<-BASH
    #!/bin/bash
    set -e
    sudo apt update && sudo apt install apache2 -y
    sudo systemctl enable --now apache2
  BASH
  )

  depends_on = [
    azurerm_network_interface_security_group_association.dev,
  ]

  lifecycle {
    ignore_changes = [
      admin_ssh_key,
      custom_data,
      identity,
    ]
  }
}
