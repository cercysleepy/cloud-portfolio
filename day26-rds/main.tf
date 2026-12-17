terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-southeast-2"
}

variable "db_password" {
  description = "Master password for the RDS PostgreSQL database"
  type        = string
  sensitive   = true
}

data "aws_vpc" "cercy_vpc" {
  filter {
    name   = "tag:Name"
    values = ["cercy-vpc"]
  }
}

data "aws_subnet" "private_1" {
  filter {
    name   = "tag:Name"
    values = ["cercy-private-subnet"]
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  second_az = [
    for az in data.aws_availability_zones.available.names : az
    if az != data.aws_subnet.private_1.availability_zone
  ][0]
}

resource "aws_subnet" "private_2" {
  vpc_id            = data.aws_vpc.cercy_vpc.id
  cidr_block        = "10.0.4.0/24"
  availability_zone = local.second_az

  tags = {
    Name = "cercy-private-subnet-2"
  }
}

resource "aws_db_subnet_group" "rds_subnets" {
  name       = "day26-rds-subnet-group"
  subnet_ids = [data.aws_subnet.private_1.id, aws_subnet.private_2.id]
}

resource "aws_security_group" "rds_sg" {
  name        = "day26-rds-sg"
  description = "Allow PostgreSQL only inside cercy-vpc"
  vpc_id      = data.aws_vpc.cercy_vpc.id

  ingress {
    description = "PostgreSQL from VPC only"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.cercy_vpc.cidr_block]
  }
}

resource "aws_db_instance" "lab_db" {
  identifier             = "cercy-day26-postgres"
  engine                 = "postgres"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  storage_encrypted      = true
  db_name                = "cloudlab"
  username               = "labadmin"
  password               = var.db_password
  db_subnet_group_name   = aws_db_subnet_group.rds_subnets.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  publicly_accessible    = false
  skip_final_snapshot    = true
}

output "db_endpoint" {
  value = aws_db_instance.lab_db.endpoint
}

output "db_private_check" {
  value = "publicly_accessible=${aws_db_instance.lab_db.publicly_accessible}"
}
