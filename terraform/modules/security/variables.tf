variable "project" {
  description = "The name of the project. Used for tagging and naming resources."
  type        = string
}
variable "vpc_id" {
  description = "The ID of the VPC where the security group will be created."
  type        = string
}
variable "environment" {
  description = "The environment (e.g., dev, staging, prod). Used for tagging and naming resources."
  type        = string
}
variable "my_ip_cidr" {
  description = "Your current IP address in CIDR notation (e.g., 1.2.3.4/32). Used to restrict SSH access to your IP."
  type        = string

  validation {
    condition     = can(cidrhost(var.my_ip_cidr, 0))
    error_message = "my_ip_cidr must be a valid CIDR block, for example 203.0.113.10/32."
  }
}
