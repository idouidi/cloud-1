output "instance_id" {
  description = "The ID of the created EC2 instance."
  value       = aws_instance.Cloud-1.id
}

output "instance_public_ip" {
  description = "The public IP address of the created EC2 instance."
  value       = aws_instance.Cloud-1.public_ip
}

output "instance_public_dns" {
  description = "The public DNS name of the created EC2 instance."
  value       = aws_instance.Cloud-1.public_dns
}
