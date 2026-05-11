variable "vpc_cidr" {
    type = string
    description = "CIDR block for vpc"
  
}

variable "env" {
    type = string
    description = "environment name"
}

variable "public_subnet_cidrs" {
    description = "map of public subnets : name => {cidr,az}"
    type = map(object({
      cidr = string
      az = string
    }))
    #type = list(string)

}

variable "private_subnet_cidrs" {
    #type = list(string)
    type = map(object({
        cidr = string
        az = string
    }))

    description = "private subnets cidrs"
}
