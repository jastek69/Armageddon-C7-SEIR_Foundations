# https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table
# Route Table for Public Subnets
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.taaops_vpc01.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.taaops_igw01.id
  }
  tags = {
    Name = "public_rt"
  }
}

# Associate Public Subnets with Route Table
resource "aws_route_table_association" "taaops_vpc01_public_rt_assoc_a" {
  subnet_id      = aws_subnet.taaops_subnet_public_a.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "taaops_vpc01_public_rt_assoc_b" {
  subnet_id      = aws_subnet.taaops_subnet_public_b.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "taaops_vpc01_public_rt_assoc_c" {
  subnet_id      = aws_subnet.taaops_subnet_public_c.id
  route_table_id = aws_route_table.public_rt.id
}



# Route Table for Private Subnets → NAT Gateway
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.taaops_vpc01.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.taaops_regional_nat_gw.id
  }
  tags = { Name = "private_rt" }
}


# Associate Private Subnets with Route Table
resource "aws_route_table_association" "taaops_vpc01_private_rt_assoc_a" {
  subnet_id      = aws_subnet.taaops_subnet_private_a.id
  route_table_id = aws_route_table.private_rt.id
}

resource "aws_route_table_association" "taaops_vpc01_private_rt_assoc_b" {
  subnet_id      = aws_subnet.taaops_subnet_private_b.id
  route_table_id = aws_route_table.private_rt.id
}

resource "aws_route_table_association" "taaops_vpc01_private_rt_assoc_c" {
  subnet_id      = aws_subnet.taaops_subnet_private_c.id
  route_table_id = aws_route_table.private_rt.id
}
