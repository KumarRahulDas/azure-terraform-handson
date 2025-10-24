terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
      version = "4.50.0"
    }
  }
}

provider "azurerm" {
  # Configuration options
  subscription_id = ""
  tenant_id = ""
  client_id = ""
  client_secret = ""
  features {
    
  }
}
resource "azurerm_resource_group" "rgdetails" {
  name     = "rg-terraform-handson"
  location = "West Europe"
}

resource "azurerm_storage_account" "storagedetails" {
  name                     = "tfstoragehandson"
  resource_group_name      = "rg-terraform-handson"
  location                 = "West Europe"
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind = "StorageV2"

}
resource "azurerm_storage_container" "containerdetails" {
  name                  = "data"
  storage_account_id    = azurerm_storage_account.storagedetails.id
  container_access_type = "blob"
}

resource "azurerm_storage_blob" "blobdetails" {
  name                   = "tfblobfile.txt"
  storage_account_name   = "tfstoragehandson"
  storage_container_name = "data"
  type                   = "Block"
  source = "demo.txt"
  depends_on = [ azurerm_storage_container.containerdetails ]
}