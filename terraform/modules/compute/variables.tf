variable "subnet_id" {
  type        = string
  description = "The ID of the subnet where the EC2 instance will be launched."

}

variable "security_group_id" {
  type        = string
  description = "The ID of the security group to associate with the EC2 instance."
}

variable "ssh_key_name" {
  type        = string
  description = "The EC2 key pair name to attach to the instance for SSH access."
}

variable "project" {
  type        = string
  description = "The project name to use in resource naming."

}
variable "environment" {
  type        = string
  description = "The environment name to use in resource naming."

}
variable "ssh_public_key" {
  type        = string
  description = "The SSH public key to be used for EC2 instance access. This should be in the format 'ssh-rsa AAAAB3...'."
}
