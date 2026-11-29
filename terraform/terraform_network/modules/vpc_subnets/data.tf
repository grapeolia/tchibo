data "aws_ssm_parameter" "vpc_cidr" {
  name = "/tchibo/${var.env}/network/vpc_cidr"
}

data "aws_ssm_parameter" "subnets_cidr" {
  name = "/tchibo/${var.env}/network/subnets_cidr"
}
