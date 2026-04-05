module "globals" {
  source = "../../globals"
}


resource "azurerm_resource_group" "tf_rg1" {
  name = var.rg_name
  location = module.globals.location_data
}


resource "azurerm_virtual_network" "tf_vnet1" {
  name                = var.vNet_name
  address_space       = [var.vNet_Address_Space]
  location            = module.globals.location_data
  resource_group_name = var.rg_name
  depends_on = [
    resource.azurerm_resource_group.tf_rg1
  ]
}