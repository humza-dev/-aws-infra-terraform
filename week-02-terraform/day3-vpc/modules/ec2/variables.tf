variable "env"{
    type = string

}

variable "vpc_id"{

type = string
description = "VPC launch into"
}

variable "subnet_id"{
type = string
description = "subnet to launch into"
}

variable "instance_type" {
  type = string
  default = "t3.micro"
}

variable "name"{
    description = "name of instance"
    type = string

}

variable "allow_ssh_from" {
    type = string
    description = "cidr allowed to ssh"
    default = "0.0.0.0/0"
}

variable "is_public" {
  type = bool
  default = false
  description = "Should the instance get a public IP"
}

variable "key_name" {
  type = string
  description = "EC2 key-pair"
  default = null
  
}