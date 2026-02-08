# https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/internet_gateway
# Internet Gateway
resource "aws_internet_gateway" "taaops_igw01" {
  vpc_id = aws_vpc.taaops_vpc01.id

  tags = {
    Name = "${local.name_prefix}-igw01"
  }
}


# EIP for NAT (optional; omit allocation_id to let AWS manage)
resource "aws_eip" "taaops_nat_eip" {
  domain = "vpc"
  tags   = { Name = "taaops_nat_eip" }
}


# Regional NAT Gateway
#https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/nat_gateway
resource "aws_nat_gateway" "taaops_regional_nat_gw" {
  allocation_id = aws_eip.taaops_nat_eip.id
  subnet_id     = aws_subnet.taaops_subnet_public_a.id
  tags = { Name = "taaops-regional-nat-gw" }
  # depends_on = [ aws_internet_gateway.taaops_igw01 ]
}  



# Note: For a production setup, consider using multiple NAT Gateways in different AZs for high availability.
# deploy one NAT per AZ (recommended for HA), NOTE but this increases cost.
# Zonal NAT if Regional does not work in terraform 6.24.0

/*

# ZONAL EIP
resource "aws_eip" "eip_nat_a" { vpc = true }
resource "aws_nat_gateway" "nat_a" {
  allocation_id = aws_eip.eip_nat_a.id
  subnet_id     = aws_subnet.taaops_subnet_public_a.id
  depends_on    = [aws_internet_gateway.taaops_igw01]
}

resource "aws_eip" "eip_nat_b" { vpc = true }
resource "aws_nat_gateway" "nat_b" {
  allocation_id = aws_eip.eip_nat_b.id
  subnet_id     = aws_subnet.taaops_subnet_public_b.id
  depends_on    = [aws_internet_gateway.taaops_igw01]
}

resource "aws_eip" "eip_nat_c" { vpc = true }
resource "aws_nat_gateway" "nat_c" {
  allocation_id = aws_eip.eip_nat_c.id
  subnet_id     = aws_subnet.taaops_subnet_public_c.id
  depends_on    = [aws_internet_gateway.taaops_igw01]
}




# ZONAL NAT
resource "aws_nat_gateway" "taaops_nat_a" {   
  # allocation_id = aws_eip.ecs_nat_eip.id  #  drop allocation_id if you want AWS-managed IPs.
  subnet_id     = aws_subnet.taaops_subnet_public_a.id
  depends_on    = [aws_internet_gateway.taaops_igw01]
}


resource "aws_nat_gateway" "taaops_nat_b" {
  # allocation_id = aws_eip.ecs_nat_eip_b.id
  subnet_id     = aws_subnet.taaops_subnet_public_b.id
  depends_on    = [aws_internet_gateway.taaops_igw01]
  
}

resource "aws_nat_gateway" "taaops_nat_c" {
  # allocation_id = aws_eip.ecs_nat_eip_c.id
  subnet_id     = aws_subnet.taaops_subnet_public_c.id
  depends_on    = [aws_internet_gateway.taaops_igw01]
}

*/
# Zonal NAT Gateways for High Availability

