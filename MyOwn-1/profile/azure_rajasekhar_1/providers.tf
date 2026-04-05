module "globals" {
  source               = "../../modules/globals"
  subscription_details = var.azure_subscription_details
}

provider "azurerm" {
  subscription_id = module.globals.subscription_data["subscription_id"]
  tenant_id = module.globals.subscription_data["tenant_id"]
  client_id = module.globals.subscription_data["client_id"]
  client_secret = module.globals.subscription_data["client_secret"]
  features {
  }
}