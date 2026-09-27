# Root composition for the dev environment.

terraform {
  backend "s3" {
    key          = "dev/terraform.tfstate"
    region       = "eu-west-1"
    use_lockfile = true
    encrypt      = true
  }
}

module "network" {
  source      = "../../modules/network"
  project     = var.project
  environment = var.environment
  region      = var.region
}

module "security" {
  source      = "../../modules/security"
  project     = var.project
  environment = var.environment
  vpc_id      = module.network.vpc_id
  my_ip_cidr  = var.my_ip_cidr
}

module "compute" {
  source            = "../../modules/compute"
  project           = var.project
  environment       = var.environment
  subnet_id         = module.network.public_subnet_ids[0]
  security_group_id = module.security.security_group_id
  ssh_key_name      = var.key_name
  ssh_public_key    = var.ssh_public_key
}
