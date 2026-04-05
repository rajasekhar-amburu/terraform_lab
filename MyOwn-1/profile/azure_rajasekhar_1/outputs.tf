output "final_output" {
    value = {
      "envInfo" : {
        "machine_ip_address"    : module.globals.machine_ip_address,
        "current_username"      : module.globals.current_username
      },
      "topoInfo" : {
        "rg_details"            : module.vNet_Subnets.rg_data,
        "vnet_details"          : module.vNet_Subnets.vnet_data
      }
    }
}