terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
      version = "2.67.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "example" {
  name     = "example-resource-group"
  location = "West Europe"
}

output "output-example" {
  value = azurerm_resource_group.example.id
}

output "output-example-2" {
  value = azurerm_resource_group.example.name
}

# dependencias y graphs
#dependencia implicita
resource "azurerm_resource_group" "rg2" {
  name = "rg2"
  location = "West Europe"
  tags = {
    dependency = azurerm_resource_group.example.name
  }
}

#dependencia explicita
resource "azurerm_resource_group" "rg3" {
  name = "rg3"
  location = "West Europe"
  depends_on = [ 
    azurerm_resource_group.rg2 
  ]
}

# variables
variable "image_id" {
  type = string
  default = "abc"
}

variable "docker_ports" {
  type = list(object({
    internal = number
    external = number
    protocol = string
  }))
  default = [ 
    {
      internal = 5000
      external = 4000
      protocol = "tcp"
    }
  ]
}

variable "project_name" {
  type = string
  description = "Nombre del grupo de recursos"
  validation {
    condition = length(var.project_name) > 4
    error_message = "El nombre del grupo de recursos es muy corto."
  }
}

resource "azurerm_resource_group" "example_variables" {
  name = var.project_name
  location = "West Europe"
}

# interpolacion cadenas
resource "azurerm_resource_group" "example_variables_2" {
  name = "${var.project_name}_secondary"
  location = "West Europe"
}

# local values
locals {
  rg1 = azurerm_resource_group.example_variables_2.id
  tag = "development"
}

resource "azurerm_resource_group" "example_variables_3" {
  name     = "${var.project_name}_tertiary"
  location = "West Europe"
  tags = {
    team = local.tag
  }
}

# count property
resource "azurerm_resource_group" "example_variables_4" {
  count = 3
  name     = "${var.project_name}_four_${count.index}"
  location = "West Europe"
  tags = {
    team = local.tag
  }
}
  
# for_each property
locals {
  names = {
    name01 = "name01"
    name02 = "name02"
    name03 = "name03"
  }
}  

resource "azurerm_resource_group" "example_variables_5" {
  for_each = local.names
  name     = "${each.value}_five"
  location = "West Europe"
  tags = {
    team = local.tag
  }
}

# tipos de datos y operadores
locals {
  t_string = "Test"
  t_number = 823.23
  t_bool = true
  t_list = [
    "element 1",
    89223,
    true
  ]
  t_map = {
    type = "client"
  }

  customer = {
    name = "Hector Perez",
    age = 50,
    list_address = {
      home = "Avenue 1"
      office = "Avenue 2"
    }
  }
}

output "c_phone" {
  value = local.customer.list_address.office
}

locals {
  t_operations = 1 / 1
}

locals {
  t_logical = (5 < 3) && (3 < 2)
}

variable "rg_count" {
  type = number
}

locals {
  min_rg_number = 3
  rg_no = var.rg_count > 0 ? var.rg_count : local.min_rg_number 
}

resource "azurerm_resource_group" "example_variables_6" {
  count = local.rg_no
  name = "rg_${count.index}"
  location = "West Europe"
}

# iteraciones en terraform
locals {
  nameList = ["Jorge", "Hector", "Ana"]
  mayus = [for i in local.nameList: upper(i)]
  a_name = [for i in local.nameList: i if substr(i,0,1) == "A"]
}

output "mayus" {
  value = local.mayus
}

output "filtered" {
  value = local.a_name
}

data "azurerm_resource_group" "example" {
  name = "Pruebas_RF"
}

output "test" {
  value = data.azurerm_resource_group.example.id
}

data "azurerm_storage_account" "storage" {
  name = "audioapps"
  resource_group_name = "AudioApps"
}

output "test2" {
  value = data.azurerm_storage_account.storage.location
}