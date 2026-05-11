data "aws_ami" "al2023"{
    most_recent = true
    owners = ["amazon"]
    filter{
        name = "name"
        values = ["al2023-ami-*-x86_64"]
    }

}
resource "aws_security_group" "this" {
    name = "${var.env}-${var.name}-sg"
    description = "SG for ${var.name}"
    vpc_id = var.vpc_id

    ingress{
        description = "SSH"
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = [var.allow_ssh_from]
    }

    egress {
        description = "All outbound"
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
        Name = "${var.env}-${var.name}-sg"
    }
  
}


resource "aws_instance" "this" {
    ami = data.aws_ami.al2023.id
    instance_type = var.instance_type
    subnet_id = var.subnet_id
    vpc_security_group_ids = [aws_security_group.this.id]
    associate_public_ip_address = var.is_public
    key_name = var.key_name

    tags = {
      Name = "${var.env}-${var.name}"
    }
  
}
