resource "azurerm_virtual_network" "tf-rg1-vnet1" {
  name                = local.vNet_details.vNet1_name
  address_space       = [local.vNet_details.vNet1_address_space]
  location            = local.location_name
  resource_group_name = local.resource_group_name
  depends_on = [ azurerm_resource_group.tf-rg1 ]
}

resource "azurerm_subnet" "tf-rg1-vnet1-subnets" {
  count = var.number_of_subnets
  name                 = "subnet-${count.index}"
  resource_group_name  = local.resource_group_name
  virtual_network_name = local.vNet_details.vNet1_name
  address_prefixes     = ["10.0.${count.index}.0/24"]
  depends_on = [ azurerm_virtual_network.tf-rg1-vnet1 ]
}

resource "azurerm_network_security_group" "tf-rg1-nsg1" {
  name                = local.nsg1_name
  location            = local.location_name
  resource_group_name = local.resource_group_name

  security_rule {
    name                       = "AllowRDP"
    priority                   = 300
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
  depends_on = [ azurerm_virtual_network.tf-rg1-vnet1 ]
}

resource "azurerm_subnet_network_security_group_association" "tf-rg1-vnet1-subnet-nsg-assoc" {
  count = var.number_of_subnets
  subnet_id                 = azurerm_subnet.tf-rg1-vnet1-subnets[count.index].id
  network_security_group_id = azurerm_network_security_group.tf-rg1-nsg1.id
  depends_on = [ 
    azurerm_network_security_group.tf-rg1-nsg1,
    azurerm_subnet.tf-rg1-vnet1-subnets
  ]
}