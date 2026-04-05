resource "azurerm_resource_group" "tf-rg1" {
  name = local.resource_group_name
  location = local.location_name
  tags = {
    owner = "Rajasekhar Amburu"
    team = "TestAutomation"
    email-id = "raju.svne@gmail.com"
  }
}