output "rg_data" {
    value = {
        name = azurerm_resource_group.tf_rg1.name,
        id = azurerm_resource_group.tf_rg1.id
    }
}

output "vnet_data" {
    value = {
        name = azurerm_virtual_network.tf_vnet1.name,
        id = azurerm_virtual_network.tf_vnet1.id
    }
}