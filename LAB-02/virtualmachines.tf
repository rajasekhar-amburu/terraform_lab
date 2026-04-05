resource "azurerm_public_ip" "tf-rg1-ips" {
  count = var.number_of_ips
  name                = "Public-Ip-${count.index}"
  location            = local.location_name
  resource_group_name = local.resource_group_name
  allocation_method   = "Static"
  depends_on = [ azurerm_resource_group.tf-rg1 ]
}

resource "azurerm_network_interface" "tf-rg1-nics" {
  count = var.number_of_nics
  name                = "vm-nic-${count.index}"
  location            = local.location_name
  resource_group_name = local.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.tf-rg1-vnet1-subnets[count.index].id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.tf-rg1-ips[count.index].id
  }
  depends_on = [ 
    azurerm_public_ip.tf-rg1-ips,
    azurerm_subnet.tf-rg1-vnet1-subnets
    ]
}

resource "azurerm_windows_virtual_machine" "tf-rg1-vnet1-vms" {
  count = var.number_of_vms
  name                = "vm-${count.index}"
  location            = local.location_name
  resource_group_name = local.resource_group_name
  size                = "Standard_B1ms"
  admin_username      = "adminuser"
  admin_password      = var.admin_password
  network_interface_ids = [
    azurerm_network_interface.tf-rg1-nics[count.index].id
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2019-Datacenter"
    version   = "latest"
  }

  depends_on = [ 
    azurerm_network_interface.tf-rg1-nics
  ]
}