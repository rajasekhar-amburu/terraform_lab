locals {
  resource_group_name = "Azure-TestAutomation-Rajasekhar-RG1"
  location_name = "North Europe"
  vNet_details = {
    vNet1_name = "RG1-vNet1"
    vNet1_address_space = "10.0.0.0/16"
  }
  nsg1_name = "RG1-NSG1"
}