#calling the network module
module "network" {
  source = "./modules/network"

  vpc_cidr = var.vpc_cidr
  subnets  = var.subnets
}

# calling the security module
module "security" {
  source = "./modules/security"
    vpc_id = module.network.vpc_id
    bastion_sg_id = module.bastion.bastion_sg_id

}

module "bastion" {
  source = "./modules/bastion"

  vpc_id        = module.network.vpc_id
  public_subnet = module.network.public_subnet_ids[0]
  ami_id        = var.ami_id
  key_name      = aws_key_pair.main.key_name
}

# Create a key pair for EC2 instances before launching them. This key pair will be used to SSH into the instances.
resource "aws_key_pair" "main" {
  key_name   = "3tier-key"
  # The public key is read from a local file so generate it first using `ssh-keygen -t rsa -b 4096 -f ~/.ssh/3tier-key`.
  public_key = file("~/.ssh/3tier-key.pub") 
}

#calling the compute module 
module "compute" {
  source = "./modules/compute"

  # Data coming from the network module
  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  app_subnet_ids    = module.network.app_subnet_ids
  db_subnet_ids     = module.network.db_subnet_ids

  # Data coming from the security module
  alb_sg_id         = module.security.alb_sg_id
  ec2_sg_id         = module.security.ec2_sg_id
  db_sg_id          = module.security.rds_sg_id

  # Data coming from the tfvars file 
  ami_id            = var.ami_id

  # Data coming from the key pair resource
  key_name          = aws_key_pair.main.key_name
}




#generate ansible inventory file 
resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/inventory.tpl", {
    app_private_ips  = module.compute.ec2_private_ips
    bastion_public_ip = module.bastion.bastion_instance_public_ip

  })
  filename = "${path.module}/../Ansible/inventory.ini"
}
