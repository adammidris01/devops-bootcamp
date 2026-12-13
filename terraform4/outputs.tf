output "rackula_url" {
  description = "Public URL for the Rackula web UI"
  value       = "http://${module.my_server.public_ip}:8080"
}

output "server_id" {
  description = "EC2 instance ID"
  value       = module.my_server.id
}

output "ssm_command" {
  description = "SSM Session Manager command for the EC2 instance"
  value       = "aws ssm start-session --target ${module.my_server.id}"
}
