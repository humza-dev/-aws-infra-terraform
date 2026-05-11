resource "aws_db_subnet_group" "this" {
  name = "${var.env}-db-subnet-group"
  subnet_ids = var.private_subnet_ids
  tags = {
    Name = "${var.env}-db-subnet-group"
  }
}

resource "aws_security_group" "this" {
  name = "${var.env}-rds-sg"
  description = "RDS security group for ${var.env}"
  vpc_id = var.vpc_id

  ingress {
    description = "my sql app"
    from_port = 3306
    to_port = 3306
    protocol = "tcp"
    security_groups = [var.app_security_group_id]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.env}-rds-sg"
  }
  
}

resource "aws_db_instance" "this" {
  identifier = "${var.env}-env"
  engine = "mysql"
  engine_version = "8.0"
  instance_class = var.instance_class
  allocated_storage = 20
  storage_type = "gp3"
  db_name = var.db_name
  username = var.db_username
  password = var.db_password
  db_subnet_group_name = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.this.id]
  skip_final_snapshot = true
  publicly_accessible = false
  multi_az = false

  tags = {
    Name = "${var.env}-rds"
  }

  
}



