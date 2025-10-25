# Azure Resources

# Resource Group
resource "azurerm_resource_group" "rg" {
  count = var.azure_subscription_id != "" ? 1 : 0
  
  name     = "infra-automation-rg"
  location = "East US"

  tags = {
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

# Virtual Network
resource "azurerm_virtual_network" "vnet" {
  count = var.azure_subscription_id != "" && var.azure_vnet_cidr != "" ? 1 : 0
  
  name                = "infra-automation-vnet"
  address_space       = [var.azure_vnet_cidr]
  location            = azurerm_resource_group.rg[0].location
  resource_group_name = azurerm_resource_group.rg[0].name

  tags = {
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_subnet" "subnet" {
  count = var.azure_subscription_id != "" && var.azure_vnet_cidr != "" ? 1 : 0
  
  name                 = "infra-automation-subnet"
  resource_group_name  = azurerm_resource_group.rg[0].name
  virtual_network_name = azurerm_virtual_network.vnet[0].name
  address_prefixes     = [cidrsubnet(var.azure_vnet_cidr, 8, 1)]
}

# Network Interface
resource "azurerm_network_interface" "nic" {
  count = var.azure_subscription_id != "" && var.azure_vm_size != "" ? 1 : 0
  
  name                = "infra-automation-nic"
  location            = azurerm_resource_group.rg[0].location
  resource_group_name = azurerm_resource_group.rg[0].name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet[0].id
    private_ip_address_allocation = "Dynamic"
  }

  tags = {
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

# Linux Virtual Machine
resource "azurerm_linux_virtual_machine" "vm" {
  count = var.azure_subscription_id != "" && var.azure_vm_size != "" ? 1 : 0
  
  name                = "infra-automation-vm"
  resource_group_name = azurerm_resource_group.rg[0].name
  location            = azurerm_resource_group.rg[0].location
  size                = var.azure_vm_size
  admin_username      = "azureuser"
  
  network_interface_ids = [
    azurerm_network_interface.nic[0].id,
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = file("~/.ssh/id_rsa.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  tags = {
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

# Storage Account
resource "azurerm_storage_account" "storage" {
  count = var.azure_subscription_id != "" && var.azure_storage_account != "" ? 1 : 0
  
  name                     = var.azure_storage_account
  resource_group_name      = azurerm_resource_group.rg[0].name
  location                 = azurerm_resource_group.rg[0].location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  tags = {
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}
