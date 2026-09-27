# TODO(Task 1.3): Add typed variables used by this environment.

variable "region" {
  type        = string
  description = "la region"
  default     = "eu-west-1"
}
variable "environment" {
  type        = string
  description = "l'environnement"
  default     = "dev"
}

variable "project" {
  type        = string
  description = "le projet"
  default     = "cloud-1"
}

variable "my_ip_cidr" {
  type        = string
  description = "Your current IP address in CIDR notation (e.g., 1.2.3.4/32). Used to restrict SSH access to your IP."

  validation {
    condition     = can(cidrhost(var.my_ip_cidr, 0))
    error_message = "my_ip_cidr must be a valid CIDR block, for example 203.0.113.10/32."
  }
}

variable "key_name" {
  type        = string
  description = "Existing EC2 key pair name to attach to the instance for SSH access."
}

variable "ssh_public_key" {
  type        = string
  description = "The SSH public key to upload to AWS"
}
