locals {
  name_suffix                    = "tf-${var.env}"
  public_subnet_assign_public_ip = true
  vpc_name                       = "tchibo-vpc-${local.name_suffix}"
  cluster_name                   = "tchibo-cluster-${local.name_suffix}"
  vpc_cidr                       = data.aws_ssm_parameter.vpc_cidr.value
  subnets_cidr                   = jsondecode(data.aws_ssm_parameter.subnets_cidr.value)
}


resource "aws_vpc" "this" {
  cidr_block = local.vpc_cidr

  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    "Name" = local.vpc_name
  }
}

# Public subnets
resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = local.subnets_cidr.public_a
  availability_zone       = "${var.aws_region}a" # "eu-central-1a"
  map_public_ip_on_launch = local.public_subnet_assign_public_ip

  tags = {
    Name                                          = "tchibo-subnet-public-a-${local.name_suffix}",
    "kubernetes.io/role/elb"                      = "1",
    "kubernetes.io/cluster/${local.cluster_name}" = "shared"
  }
}

resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = local.subnets_cidr.public_b
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = local.public_subnet_assign_public_ip

  tags = {
    Name                                          = "tchibo-subnet-public-b-${local.name_suffix}",
    "kubernetes.io/role/elb"                      = "1",
    "kubernetes.io/cluster/${local.cluster_name}" = "shared"
  }
}

# Private subnets
resource "aws_subnet" "private_a" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.subnets_cidr.private_a
  availability_zone = "${var.aws_region}a" # "eu-central-1a"

  tags = {
    Name                                          = "tchibo-subnet-private-a-${local.name_suffix}",
    "kubernetes.io/role/internal-elb"             = "1",
    "kubernetes.io/cluster/${local.cluster_name}" = "shared"
  }
}

resource "aws_subnet" "private_b" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.subnets_cidr.private_b
  availability_zone = "${var.aws_region}b"

  tags = {
    Name                                          = "tchibo-subnet-private-b-${local.name_suffix}",
    "kubernetes.io/role/internal-elb"             = "1",
    "kubernetes.io/cluster/${local.cluster_name}" = "shared"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "tchibo-igw-${local.name_suffix}"
  }
}

### Route tables && associations
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "tchibo-rt-public-${local.name_suffix}"
  }
}

resource "aws_eip" "eip" {
  domain = "vpc"
  tags = {
    "Name" = "tchibo-eip-${local.name_suffix}"
  }
}


resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.eip.id
  subnet_id     = aws_subnet.public_a.id

  tags = {
    Name = "tchibo-nat-${local.name_suffix}"
  }

  # To ensure proper ordering, it is recommended to add an explicit dependency
  # on the Internet Gateway for the VPC.
  depends_on = [aws_internet_gateway.igw]
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = {
    Name = "tchibo-rt-private-${local.name_suffix}"
  }
}

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private_a" {
  subnet_id      = aws_subnet.private_a.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "private_b" {
  subnet_id      = aws_subnet.private_b.id
  route_table_id = aws_route_table.private.id
}

resource "aws_ssm_parameter" "vpc_id" {
  name  = "/tchibo/${var.env}/network/vpc_id"
  type  = "String"
  value = aws_vpc.this.id
}

resource "aws_ssm_parameter" "private_subnet_ids" {
  name = "/tchibo/${var.env}/network/private_subnet_ids"
  type = "String"

  value = jsonencode([
    aws_subnet.private_a.id,
    aws_subnet.private_b.id,
  ])
}
