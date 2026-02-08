resource "aws_vpc_endpoint" "ssm" {
  vpc_id              = aws_vpc.taaops_vpc01.id
  service_name        = "com.amazonaws.${data.aws_region.current.name}.ssm"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids = [
    aws_subnet.taaops_subnet_private_a.id,
    aws_subnet.taaops_subnet_private_b.id,
    aws_subnet.taaops_subnet_private_c.id,
  ]

  security_group_ids = [aws_security_group.ssm_endpoints_sg.id]

  tags = {
    Name = "ssm-endpoint"
  }
}

resource "aws_vpc_endpoint" "ec2messages" {
  vpc_id              = aws_vpc.taaops_vpc01.id
  service_name        = "com.amazonaws.${data.aws_region.current.name}.ec2messages"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids = [
    aws_subnet.taaops_subnet_private_a.id,
    aws_subnet.taaops_subnet_private_b.id,
    aws_subnet.taaops_subnet_private_c.id,
  ]

  security_group_ids = [aws_security_group.ssm_endpoints_sg.id]

  tags = {
    Name = "ec2messages-endpoint"
  }
}

resource "aws_vpc_endpoint" "ssmmessages" {
  vpc_id              = aws_vpc.taaops_vpc01.id
  service_name        = "com.amazonaws.${data.aws_region.current.name}.ssmmessages"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids = [
    aws_subnet.taaops_subnet_private_a.id,
    aws_subnet.taaops_subnet_private_b.id,
    aws_subnet.taaops_subnet_private_c.id,
  ]

  security_group_ids = [aws_security_group.ssm_endpoints_sg.id]

  tags = {
    Name = "ssmmessages-endpoint"
  }
}


############################################
# VPC Endpoint - CloudWatch Logs (Interface)
############################################

# Explanation: CloudWatch Logs for taaops
resource "aws_vpc_endpoint" "taaops_vpce_logs01" {
  vpc_id              = aws_vpc.taaops_vpc01.id
  service_name        = "com.amazonaws.${data.aws_region.taaops_region01.name}.logs"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids = [
    aws_subnet.taaops_subnet_private_a.id,
    aws_subnet.taaops_subnet_private_b.id,
    aws_subnet.taaops_subnet_private_c.id,
  ]
  security_group_ids = [aws_security_group.taaops_vpc_cw_sg01.id]

  tags = {
    Name = "${local.taaops_prefix}-vpce-logs01"
  }
}
