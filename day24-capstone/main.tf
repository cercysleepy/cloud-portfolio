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

data "aws_vpc" "cercy_vpc" {
  filter {
    name   = "tag:Name"
    values = ["cercy-vpc"]
  }
}

data "aws_subnet" "public" {
  filter {
    name   = "tag:Name"
    values = ["cercy-public-subnet"]
  }
}

data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
}

resource "aws_security_group" "capstone_sg" {
  name        = "day24-capstone-sg"
  description = "Allow HTTP inbound for Capstone container"
  vpc_id      = data.aws_vpc.cercy_vpc.id

  ingress {
    description = "Allow public HTTP traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow outbound package and Docker image pulls"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "capstone_app" {
  ami                         = data.aws_ami.al2023.id
  instance_type               = "t3.micro"
  subnet_id                   = data.aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.capstone_sg.id]
  associate_public_ip_address = true

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }

  user_data = <<-EOF
              #!/bin/bash
              dnf install -y docker
              systemctl enable --now docker
              mkdir -p /opt/web
              echo "<h1>Cercy's Cloud Engineer Capstone (Docker + Terraform on AWS)</h1>" > /opt/web/index.html
              docker run -d --name capstone --restart always -p 80:80 -v /opt/web/index.html:/usr/share/nginx/html/index.html:ro nginx:alpine
              EOF

  tags = {
    Name = "day24-capstone-app"
  }
}

output "capstone_url" {
  value = "http://${aws_instance.capstone_app.public_ip}"
}
