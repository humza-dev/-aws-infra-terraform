variable "env" {
  type = string

}

variable "vpc_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
  description = "subnets for db subnet group"
}
variable "app_security_group_id" {
    type = string
    description = "sg of app server allowed to connect "
  
}

variable "db_name" {
  type = string
  default = "appdb"
}

variable "db_username" {
  type = string
  default = "dbadmin"
}

variable "db_password" {
    type = string
    sensitive = true
}

variable "instance_class" {
    type = string
    default = "db.t3.micro"
  
}