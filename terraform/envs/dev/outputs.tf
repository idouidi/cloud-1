output "instance_id" {
  description = "The EC2 instance ID."
  value       = module.compute.instance_id
}

output "instance_public_ip" {
  description = "The EC2 public IP address to use with Ansible."
  value       = module.compute.instance_public_ip
}

output "instance_public_dns" {
  description = "The EC2 public DNS name."
  value       = module.compute.instance_public_dns
}
