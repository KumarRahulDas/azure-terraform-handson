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