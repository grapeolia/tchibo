#!/usr/bin/env bash
set -euo pipefail

account_id="712589719239"
region="eu-central-1"
bucket="tchibo-terraform-712589719239-eu-central-1"

current_account=$(aws sts get-caller-identity --query Account --output text)
if [[ "$current_account" != "$account_id" ]]; then
  printf 'Expected AWS account %s, but logged in to %s.\n' \
    "$account_id" "$current_account" >&2
  exit 1
fi

if result=$(aws s3api head-bucket \
  --bucket "$bucket" --region "$region" \
  --expected-bucket-owner "$account_id" 2>&1); then
  echo "Bucket already exists."
elif [[ "$result" == *'(404)'* || "$result" == *'(NotFound)'* ]]; then
  aws s3api create-bucket \
    --bucket "$bucket" --region "$region" \
    --create-bucket-configuration "LocationConstraint=$region"
else
  printf '%s\n' "$result" >&2
  exit 1
fi

versioning=$(aws s3api get-bucket-versioning \
  --bucket "$bucket" --region "$region" \
  --expected-bucket-owner "$account_id" \
  --query Status --output text)

if [[ "$versioning" == "Enabled" ]]; then
  echo "Bucket versioning is already enabled."
else
  aws s3api put-bucket-versioning \
    --bucket "$bucket" --region "$region" \
    --expected-bucket-owner "$account_id" \
    --versioning-configuration Status=Enabled
  echo "Bucket versioning enabled."
fi