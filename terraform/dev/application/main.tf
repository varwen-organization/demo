################################################################################################################################################################################################################################################
# EC2 & Security Group Configuration                                             
################################################################################################################################################################################################################################################

# Get current AWS AMI for Ubuntu 24.04
data "aws_ami" "ubuntu-latest" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # Limits output to only Canocial AMIs
}

# Create Security Group and Rules for Web Server
resource "aws_security_group" "webserver_sg" {
  name        = join("-", [var.environment, "web-server-sg"])
  vpc_id      = var.vpc_id
  description = "manages security group rules for web-server instances"

  tags = {
    Name = join("-", [var.environment, "web-server-sg"])
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_http_ipv4" {
  security_group_id = aws_security_group.webserver_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "allow_https_ipv4" {
  security_group_id = aws_security_group.webserver_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}

resource "aws_vpc_security_group_ingress_rule" "allow_icmp_ipv4" {
  security_group_id = aws_security_group.webserver_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = -1
  ip_protocol       = "icmp"
  to_port           = -1
}

resource "aws_vpc_security_group_egress_rule" "allow_all_outbound" {
  security_group_id = aws_security_group.webserver_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = -1
}

# Deploy EC2 Instance
resource "aws_instance" "ubuntu_webserver" {
  ami                         = data.aws_ami.ubuntu-latest.id
  instance_type               = "t3a.micro"
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [aws_security_group.webserver_sg.id]
  associate_public_ip_address = true

  user_data_replace_on_change = true
  user_data                   = file("${path.module}/install_apache2.sh")

  tags = {
    Name = join("-", [var.environment, "ubuntu-webserver"])
  }
}