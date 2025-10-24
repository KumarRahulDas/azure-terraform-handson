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
}
resource "azurerm_resource_group" "rgdetails" {
  name     = local.azurerm_resource_group_name
  location = local.location
}
