data "external" "user_process_details" {
  program = ["../../modules/globals/get_user_data.ssh"]
}

output "subscription_data" {
  value = var.subscription_details
}

output "location_data" {
  value = var.location_name
}