/* This terraform code will deploy 2 VMs
VM-1 : Windows Server VM in Subnet-A within RG-1, vNet-1
VM-2 : Linux VM in Subnet-B within RG-1, vNet-2

Note : Able to ping Linux VM IP from Windows VM but not able
to ping Windows VM IP from Linux VM. Need to check if any other NSG config to be changed.
*/
locals {
    resource_group_name = "Azure-TestAutomation-Rajasekhar-RG1"
    location_name = "North Europe"
    vNet1_details = {
        vNet_name = "RG1-vNet1"
        vNet_address_space = "10.0.0.0/16"
        subnet1_details = {
            subnet1_name = "RG1-vNet1-Subnet-A"
            subnet1_address_prefix = "10.0.0.0/24"
        }
        subnet2_details = {
            subnet2_name = "RG1-vNet1-Subnet-B"
            subnet2_address_prefix = "10.0.1.0/24"
        }
    }
    nsg1_name = "RG1-NSG1"
    nsg2_name = "RG1-NSG2"
}

resource "azurerm_resource_group" "tf-rg1" {
  name     = local.resource_group_name
  location = local.location_name
  tags = {
    environment = "TestAutomation"
    owner = "Rajasekhar Amburu"
  }
}

resource "azurerm_virtual_network" "tf-rg1-vnet1" {
  name                = local.vNet1_details.vNet_name
  address_space       = [local.vNet1_details.vNet_address_space]
  location            = local.location_name
  resource_group_name = local.resource_group_name
  depends_on = [ 
    azurerm_resource_group.tf-rg1 
  ]
}

resource "azurerm_subnet" "tf-rg1-vnet1-subnet1" {
  name                 = local.vNet1_details.subnet1_details.subnet1_name
  resource_group_name  = local.resource_group_name
  virtual_network_name = local.vNet1_details.vNet_name
  address_prefixes     = [local.vNet1_details.subnet1_details.subnet1_address_prefix]
  depends_on = [ 
    azurerm_virtual_network.tf-rg1-vnet1
  ]
}

resource "azurerm_public_ip" "tg-rg1-ip1" {
  name                    = "rg1-ip1"
  location                = local.location_name
  resource_group_name     = local.resource_group_name
  allocation_method       = "Static"
  depends_on = [ 
    azurerm_resource_group.tf-rg1 
  ]
}

resource "azurerm_network_interface" "tf-rg1-nic1" {
  name                = "rg1-vnet1-nic1"
  location            = local.location_name
  resource_group_name = local.resource_group_name

  ip_configuration {
    name                          = "rg1-vnet1-nic1-ip1-config"
    subnet_id                     = azurerm_subnet.tf-rg1-vnet1-subnet1.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.tg-rg1-ip1.id
  }

  depends_on = [ 
    azurerm_subnet.tf-rg1-vnet1-subnet1,
    azurerm_public_ip.tg-rg1-ip1
  ]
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
  depends_on = [ 
    azurerm_resource_group.tf-rg1,
    azurerm_network_interface.tf-rg1-nic1
  ]
}

resource "azurerm_subnet_network_security_group_association" "tf-rg1-subnet1-nsg1-assoc" {
  subnet_id                 = azurerm_subnet.tf-rg1-vnet1-subnet1.id
  network_security_group_id = azurerm_network_security_group.tf-rg1-nsg1.id
  depends_on = [ 
    azurerm_network_security_group.tf-rg1-nsg1,
    azurerm_network_interface.tf-rg1-nic1
  ]
}

resource "azurerm_windows_virtual_machine" "tf-win-vm1" {
  name                = "Win19DC-VM-1"
  resource_group_name = local.resource_group_name
  location            = local.location_name
  size                = "Standard_D2s_V3"
  admin_username      = "windowsuser"
  admin_password      = var.admin_password
  network_interface_ids = [
    azurerm_network_interface.tf-rg1-nic1.id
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
    azurerm_subnet_network_security_group_association.tf-rg1-subnet1-nsg1-assoc
   ]
}


resource "azurerm_subnet" "tf-rg1-vnet1-subnet2" {
  name                 = local.vNet1_details.subnet2_details.subnet2_name
  resource_group_name  = local.resource_group_name
  virtual_network_name = local.vNet1_details.vNet_name
  address_prefixes     = [local.vNet1_details.subnet2_details.subnet2_address_prefix]
  depends_on = [ 
    azurerm_virtual_network.tf-rg1-vnet1
  ]
}

resource "azurerm_public_ip" "tg-rg1-ip2" {
  name                    = "rg1-ip2"
  location                = local.location_name
  resource_group_name     = local.resource_group_name
  allocation_method       = "Static"
  depends_on = [ 
    azurerm_resource_group.tf-rg1
  ]
}

resource "azurerm_network_interface" "tf-rg1-nic2" {
  name                = "rg1-vnet1-nic2"
  location            = local.location_name
  resource_group_name = local.resource_group_name

  ip_configuration {
    name                          = "rg1-vnet1-nic2-ip2-config"
    subnet_id                     = azurerm_subnet.tf-rg1-vnet1-subnet2.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.tg-rg1-ip2.id
  }

  depends_on = [ 
    azurerm_subnet.tf-rg1-vnet1-subnet2,
    azurerm_public_ip.tg-rg1-ip2
  ]
}

resource "azurerm_network_security_group" "tf-rg1-nsg2" {
  name                = local.nsg2_name
  location            = local.location_name
  resource_group_name = local.resource_group_name

  security_rule {
    name                       = "AllowSSH"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
    depends_on = [ 
    azurerm_resource_group.tf-rg1,
    azurerm_network_interface.tf-rg1-nic2
  ]
}

resource "azurerm_subnet_network_security_group_association" "tf-rg1-subnet2-nsg2-assoc" {
  subnet_id                 = azurerm_subnet.tf-rg1-vnet1-subnet2.id
  network_security_group_id = azurerm_network_security_group.tf-rg1-nsg2.id
  depends_on = [ 
    azurerm_resource_group.tf-rg1,
    azurerm_network_security_group.tf-rg1-nsg2,
    azurerm_network_interface.tf-rg1-nic2
  ]
}

# RSA key of size 4096 bits
resource "tls_private_key" "rsa-linux-key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_file" "tf-linux-pem-key" {
  filename = "linuxkey.pem"
  content = tls_private_key.rsa-linux-key.private_key_pem
  file_permission = "0600"
  depends_on = [ 
    tls_private_key.rsa-linux-key
  ]
}

resource "azurerm_linux_virtual_machine" "tf-linux-vm2" {
  name                = "Linux-VM2"
  resource_group_name = local.resource_group_name
  location            = local.location_name
  size                = "Standard_D2s_v3"
  admin_username      = "linuxuser"
  network_interface_ids = [
    azurerm_network_interface.tf-rg1-nic2.id
  ]

  admin_ssh_key {
    username   = "linuxuser"
    public_key = tls_private_key.rsa-linux-key.public_key_openssh
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  depends_on = [ 
    azurerm_subnet_network_security_group_association.tf-rg1-subnet2-nsg2-assoc,
    azurerm_network_interface.tf-rg1-nic2,
    local_file.tf-linux-pem-key
   ]
}

output "subnet1-details" {
  value = azurerm_subnet.tf-rg1-vnet1-subnet1
  depends_on = [ 
    azurerm_subnet.tf-rg1-vnet1-subnet1
 ]
}

output "ip1-details" {
  value = azurerm_public_ip.tg-rg1-ip1
  depends_on = [ 
    azurerm_public_ip.tg-rg1-ip1 
  ]
}

output "nic1-details" {
    value = azurerm_network_interface.tf-rg1-nic1
    depends_on = [ 
        azurerm_windows_virtual_machine.tf-win-vm1
    ]
}

output "subnet2-details" {
  value = azurerm_subnet.tf-rg1-vnet1-subnet2
  depends_on = [ 
    azurerm_subnet.tf-rg1-vnet1-subnet2
 ]
}

output "ip2-details" {
  value = azurerm_public_ip.tg-rg1-ip2
  depends_on = [ 
    azurerm_public_ip.tg-rg1-ip2
  ]
}

output "nic2-details" {
    value = azurerm_network_interface.tf-rg1-nic2
    depends_on = [ 
        azurerm_linux_virtual_machine.tf-linux-vm2
    ]
}

output "linux_ssh_public_key_openssh" {
  description = "Public key only; private key stays in state/local file from apply — never commit real keys."
  value       = tls_private_key.rsa-linux-key.public_key_openssh
  depends_on = [
    tls_private_key.rsa-linux-key,
    azurerm_linux_virtual_machine.tf-linux-vm2
  ]
}