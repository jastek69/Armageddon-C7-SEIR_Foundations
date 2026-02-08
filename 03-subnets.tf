########################## Public subnets ##########################


resource "aws_subnet" "taaops_subnet_public_a" {
  vpc_id = aws_vpc.taaops_vpc01.id
  # step 1: make VPC
  # step 2: get VPC ID
  # step 3: add VPC ID into vpc_id argument in this subnet 
  # which VPC to create subnet in

  cidr_block              = var.public_subnet_cidrs[0]
  availability_zone       = var.azs[0] # specify AZ 
  map_public_ip_on_launch = true         # allow public IPs to be assigned 

  tags = {
    Name = "public-subnet-us-west-2a"
  }
}


resource "aws_subnet" "taaops_subnet_public_b" {
  vpc_id                  = aws_vpc.taaops_vpc01.id
  cidr_block              = var.public_subnet_cidrs[1]
  availability_zone       = var.azs[1] # specify AZ 
  map_public_ip_on_launch = true         # allow public IPs to be assigned 

  tags = {
    Name = "public-subnet-us-west-2b"
  }
}


resource "aws_subnet" "taaops_subnet_public_c" {
  vpc_id                  = aws_vpc.taaops_vpc01.id
  cidr_block              = var.public_subnet_cidrs[2]
  availability_zone       = var.azs[2] # specify AZ 
  map_public_ip_on_launch = true         # allow public IPs to be assigned 

  tags = {
    Name = "public-subnet-us-west-2c"
  }
}



########################## Private subnets ##########################

resource "aws_subnet" "taaops_subnet_private_a" {
  vpc_id                  = aws_vpc.taaops_vpc01.id
  cidr_block              = var.private_subnet_cidrs[0]
  availability_zone       = var.azs[0] # specify AZ 
  map_public_ip_on_launch = false

  tags = {
    Name = "private-subnet-us-west-2a"
  }
}


resource "aws_subnet" "taaops_subnet_private_b" {
  vpc_id                  = aws_vpc.taaops_vpc01.id
  cidr_block              = var.private_subnet_cidrs[1]
  availability_zone       = var.azs[1] # specify AZ 
  map_public_ip_on_launch = false
  tags = {
    Name = "private-subnet-us-west-2b"
  }
}


resource "aws_subnet" "taaops_subnet_private_c" {
  vpc_id                  = aws_vpc.taaops_vpc01.id
  cidr_block              = var.private_subnet_cidrs[2]
  availability_zone       = var.azs[2] # specify AZ 
  map_public_ip_on_launch = false

  tags = {
    Name = "private-subnet-us-west-2c"
  }
}
