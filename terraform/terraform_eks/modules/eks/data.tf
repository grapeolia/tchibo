data "aws_ssm_parameter" "vpc_id" {
  name = "/tchibo/${var.env}/network/vpc_id"
}

data "aws_ssm_parameter" "private_subnet_ids" {
  name = "/tchibo/${var.env}/network/private_subnet_ids"
}
