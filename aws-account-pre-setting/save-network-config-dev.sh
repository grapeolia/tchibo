#!/usr/bin/env bash
set -euo pipefail

# ==========================================
# Configuration
# ==========================================
env="dev"
aws_region="eu-central-1"

vpc_cidr="192.168.16.0/20"

subnets_cidr_json=$(cat <<EOF
{
  "public_a": "192.168.16.0/24",
  "public_b": "192.168.17.0/24",
  "private_a": "192.168.18.0/24",
  "private_b": "192.168.19.0/24"
}
EOF
)

# ==========================================
# Write Parameters to AWS SSM
# ==========================================
echo "Saving network config to SSM in ${aws_region} for environment '${env}'..."

# 1. Save VPC CIDR
aws ssm put-parameter \
  --region "${aws_region}" \
  --name "/tchibo/${env}/network/vpc_cidr" \
  --value "${vpc_cidr}" \
  --type "String" \
  --overwrite

# 2. Save Subnets CIDR map as JSON
aws ssm put-parameter \
  --region "${aws_region}" \
  --name "/tchibo/${env}/network/subnets_cidr" \
  --value "${subnets_cidr_json}" \
  --type "String" \
  --overwrite

echo "Done! Parameters saved:"
echo "  - /tchibo/${env}/network/vpc_cidr"
echo "  - /tchibo/${env}/network/subnets_cidr"
