output "machine_ip_address" {
  value = data.external.user_process_details.result.ip
}

output "current_username" {
  value = data.external.user_process_details.result.username
}