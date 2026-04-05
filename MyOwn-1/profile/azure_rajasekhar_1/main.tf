resource "random_id" "random_id_data" {
  byte_length = 2
}

locals {
  rg_name = "Azure-TA-Rajasekhar-RG1-${random_id.random_id_data.hex}"
  vNet_name = "Azure-TA-Rajasekhar-RG1-${random_id.random_id_data.hex}-vNet1"
}

module "vNet_Subnets_Config" {
  source = "../../modules/azure/vNet_Subnets"
  rg_name = local.rg_name
  vNet_name = local.vNet_name
  vNet_Address_Space = var.vNet_Address_Space
}