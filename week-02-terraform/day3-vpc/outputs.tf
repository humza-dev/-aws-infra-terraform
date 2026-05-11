output "vpc_id" {
  value = module.vpc_dev.vpc_id

}

output "private_subnet" {
    value = module.vpc_dev.private_subnet_ids

}

output "public_subnet" {
    value = module.vpc_dev.public_subnet_ids
}


output "bastion_public_ip" {
  value = module.bastion_server.public_ip
}

output "app_private" {
  value =  module.app.private_ip

    
}

output "rds_endpoint" {
  
  value =  module.rds.endpoint
}
