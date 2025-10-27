terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
      version = "4.50.0"
    }
  }
}

provider "azurerm" {
  subscription_id = ""
  tenant_id = ""
  client_id = ""
  client_secret = ""
  
  features {
    
  }
}
locals {
  location = "West Europe"
  azurerm_resource_group_name = "rg-terraform-handson"
  virtual_network = {
    name = "terraform-vnet"
    address_space = "10.0.0.0/16"
  }
  subnet = [
    {
      name = "terraform-app-subnet"
      address_prefix = "10.0.1.0/24"
    },
    {
      name = "terraform-db-subnet"
      address_prefix = "10.0.2.0/24"
    }
    ]
}
resource "azurerm_resource_group" "rgdetails" {
  name     = local.azurerm_resource_group_name
  location = local.location
}
resource "azurerm_virtual_network" "vnetdetails" {
  name                = local.virtual_network.name
  location            = local.location
  resource_group_name = local.azurerm_resource_group_name
  address_space       = [local.virtual_network.address_space]
  depends_on = [ azurerm_resource_group.rgdetails ]
}
resource "azurerm_subnet" "terraform-app-subnet" {
  name                 = local.subnet[0].name
  resource_group_name  = local.azurerm_resource_group_name
  virtual_network_name = local.virtual_network.name
  address_prefixes     = [local.subnet[0].address_prefix]
  depends_on = [ azurerm_virtual_network.vnetdetails ]
}
resource "azurerm_subnet" "terraform-db-subnet" {
  name                 = local.subnet[1].name
  resource_group_name  = local.azurerm_resource_group_name
  virtual_network_name = local.virtual_network.name
  address_prefixes     = [local.subnet[1].address_prefix]
  depends_on = [ azurerm_virtual_network.vnetdetails ]
}
resource "azurerm_network_interface" "terraform-nic" {
  name                = "terraform-nic"
  location            = local.location
  resource_group_name = local.azurerm_resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.terraform-app-subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id = azurerm_public_ip.terraform-public-ip-example.id
  }
  depends_on = [ azurerm_subnet.terraform-app-subnet ]
}
resource "azurerm_public_ip" "terraform-public-ip-example" {
  name                = "terraform-public-ip"
  resource_group_name = local.azurerm_resource_group_name
  location            = local.location
  allocation_method   = "Static"

  depends_on = [ azurerm_resource_group.rgdetails ]
}
resource "azurerm_network_security_group" "terraform-nsg-for-all-subnets" {
  name                = "nsg-for-all-subnets"
  location            = local.location
  resource_group_name = local.azurerm_resource_group_name
  depends_on = [ azurerm_resource_group.rgdetails ]
}
resource "azurerm_subnet_network_security_group_association" "terraform-nsg-appsubnet-association" {
  subnet_id                 = azurerm_subnet.terraform-app-subnet.id
  network_security_group_id = azurerm_network_security_group.terraform-nsg-for-all-subnets.id
}
resource "azurerm_subnet_network_security_group_association" "terraform-nsg-dbsubnet-association" {
  subnet_id                 = azurerm_subnet.terraform-db-subnet.id
  network_security_group_id = azurerm_network_security_group.terraform-nsg-for-all-subnets.id
}
resource "azurerm_network_security_rule" "terraform-nsg-appsubnet-rule" {
  name                        = "terraform-nsg-appsubnet-rule01"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.rgdetails.name
  network_security_group_name = azurerm_network_security_group.terraform-nsg-for-all-subnets.name
  depends_on = [ azurerm_subnet_network_security_group_association.terraform-nsg-appsubnet-association ]
}
resource "azurerm_network_security_rule" "terraform-nsg-dbsubnet-rule" {
  name                        = "terraform-nsg-dbsubnet-rule01"
  priority                    = 100
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.rgdetails.name
  network_security_group_name = azurerm_network_security_group.terraform-nsg-for-all-subnets.name
  depends_on = [ azurerm_subnet_network_security_group_association.terraform-nsg-dbsubnet-association ]
}
resource "azurerm_windows_virtual_machine" "tf-vm-example" {
  name                = "tf-example-vm"
  resource_group_name = local.azurerm_resource_group_name
  location            = local.location
  size                = "Standard_F2"
  admin_username      = "adminuser"
  admin_password      = "P@$$w0rd1234!"
  network_interface_ids = [
    azurerm_network_interface.terraform-nic.id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2016-Datacenter"
    version   = "latest"
  }
}