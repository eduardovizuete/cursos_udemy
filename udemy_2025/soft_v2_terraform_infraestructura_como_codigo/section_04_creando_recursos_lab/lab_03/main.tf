terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "2.67.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "rg_main" {
  name     = var.rg_name
  location = var.location
}

module "vnet" {
  source  = "Azure/vnet/azurerm"
  version = "2.5.0"
  # insert the 2 required variables here
  resource_group_name = var.rg_name
  vnet_location = var.location
  vnet_name = var.vnet_name
  address_space = [var.vnet_cidr_range]
  subnet_prefixes = var.subnet_prefixes
  subnet_names = var.subnet_names
  tags = {
    environment = "dev"
  }

  depends_on = [ azurerm_resource_group.rg_main ]

}
