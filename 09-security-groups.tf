# https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group
# Security Groups for Load Balancer, EC2 Application Instances, and Database Instances


# Load Balancer Security Group
resource "aws_security_group" "taaops_alb01_sg443" {
  name        = "taaops-LB01-sg443"
  description = "Security group for Load Balancer"
  vpc_id      = aws_vpc.taaops_vpc01.id

  
  # For ingress: refer to cloudfront.tf aws_security_group_rules 
  

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "taaops_LB01-sg01-443"
    Service = "application1"
    Owner   = "Blackneto"
    Planet  = "Taa"
  }

}



# EC2 Instances Security Group
resource "aws_security_group" "taaops_ec2_app_sg" {
  name        = "ec2_app_sg"
  description = "Security group for EC2 application instances"
  vpc_id      = aws_vpc.taaops_vpc01.id

  ingress {
    description     = "HTTP from load balancer"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.taaops_alb01_sg443.id]
  }

  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_ssh_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [ "0.0.0.0/0"] 
  }
}


resource "aws_security_group" "taaops_rds_sg" {
  name        = "taaops-rds-sg"
  description = "Security group for Database instances"
  vpc_id      = aws_vpc.taaops_vpc01.id

  ingress {
    description     = "MySQL from app servers"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.taaops_ec2_app_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"] 
  }
}


resource "aws_security_group" "taaops_lambda_asm_sg" {
  name        = "taaops-lambda-asm-sg"
  description = "Security group for Lambda ASM access"
  vpc_id      = aws_vpc.taaops_vpc01.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# SSM VPC Endpoint Security Group
resource "aws_security_group" "ssm_endpoints_sg" {
  name        = "ssm-endpoints-sg"
  description = "Security group for SSM interface endpoints"
  vpc_id      = aws_vpc.taaops_vpc01.id

  ingress {
    description = "HTTPS from VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.taaops_vpc01.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}


# Couldwatch logs security group
resource "aws_security_group" "taaops_vpc_cw_sg01" {
  name        = "cloudwatch-logs-sg"
  description = "Security group for CloudWatch Logs VPC endpoint"
  vpc_id      = aws_vpc.taaops_vpc01.id

  ingress {
    description = "HTTPS from VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.taaops_vpc01.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}


/*
SPLUNK SECURITY GROUP
resource "aws_security_group" "ecs_splunk_sg" {
  name        = "splunk_security_group"
  description = "Security group for Splunk server, UI, HEC, indexer ports"
  vpc_id      = aws_vpc.taaops_vpc01.id

  ingress {
    description     = "Splunk Web UI from load balancer"
    from_port       = 8000
    to_port         = 8000
    protocol        = "tcp"
    security_groups = [aws_security_group.taaops_alb01_sg443.id]
  }

  ingress {
    description     = "Splunk HEC from load balancer"
    from_port       = 8088
    to_port         = 8088
    protocol        = "tcp"
    security_groups = [aws_security_group.taaops_alb01_sg443.id]
  }

  ingress {
    description     = "Splunk Indexer from load balancer"
    from_port       = 9997
    to_port         = 9997
    protocol        = "tcp"
    security_groups = [aws_security_group.taaops_alb01_sg443.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
*/ 
