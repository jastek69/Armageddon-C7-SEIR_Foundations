resource "aws_vpc" "taaops_vpc01" {              # VPC ID: aws_vpc.TOKYO_VPC.id  
  cidr_block       = var.vpc_cidr
  enable_dns_support = true
  enable_dns_hostnames = true
  
  tags = {
    Name = "${local.name_prefix}-vpc01"    
  }
}
