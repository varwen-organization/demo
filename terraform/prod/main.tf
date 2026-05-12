module "network" {
  source = "./network"

  environment = var.environment
  region      = var.region
}

module "application" {
  source = "./application"

  public_subnet_id = module.network.public_subnet_1_id
  vpc_id           = module.network.vpc_id
  environment      = var.environment
}