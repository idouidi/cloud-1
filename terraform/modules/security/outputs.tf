output "security_group_id" {
  description = "The ID of the security group allowing TLS traffic."
  value       = aws_security_group.allow_tls.id
}
