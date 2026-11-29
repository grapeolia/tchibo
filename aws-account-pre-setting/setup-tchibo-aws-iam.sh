#!/usr/bin/env bash
set -euo pipefail

role_name="TchiboGitHubTerraformRole"
policy_name="TchiboEKSFullAccess"
state_policy_name="TchiboTerraformNetworkDevStateAccess"
oidc_host="token.actions.githubusercontent.com"
github_subject="repo:grapeolia@98215659/tchibo@1476747363:ref:refs/heads/*"

account_id=$(aws sts get-caller-identity --query Account --output text)
provider_arn="arn:aws:iam::${account_id}:oidc-provider/${oidc_host}"
policy_arn="arn:aws:iam::${account_id}:policy/${policy_name}"
state_bucket_arn="arn:aws:s3:::tchibo-terraform-712589719239-eu-central-1"
state_object_arn="${state_bucket_arn}/tf-state-tchibo/network/dev/terraform.tfstate"

# Treat only NoSuchEntity as missing. Stop on other AWS errors.
iam_exists() {
  local result
  if result=$(aws iam "$@" 2>&1); then
    return 0
  fi
  if [[ "$result" == *'(NoSuchEntity)'* ]]; then
    return 1
  fi
  printf '%s\n' "$result" >&2
  exit 1
}

# 1. Create the EKS policy.
if ! iam_exists get-policy --policy-arn "$policy_arn"; then
  aws iam create-policy --policy-name "$policy_name" \
    --policy-document '{
      "Version": "2012-10-17",
      "Statement": [{
        "Sid": "TchiboEKSFullAccess",
        "Effect": "Allow",
        "Action": "eks:*",
        "Resource": "*"
      }]
    }' >/dev/null
  aws iam wait policy-exists --policy-arn "$policy_arn"
fi

# 2. Create the GitHub OIDC provider.
if ! iam_exists get-open-id-connect-provider --open-id-connect-provider-arn "$provider_arn"; then
  aws iam create-open-id-connect-provider \
    --url "https://$oidc_host" \
    --client-id-list "sts.amazonaws.com" >/dev/null
fi

# 3. Create the role and trust all branches in grapeolia/tchibo.
if ! iam_exists get-role --role-name "$role_name"; then
  aws iam create-role --role-name "$role_name" \
    --assume-role-policy-document "{
      \"Version\": \"2012-10-17\",
      \"Statement\": [{
        \"Effect\": \"Allow\",
        \"Principal\": { \"Federated\": \"$provider_arn\" },
        \"Action\": \"sts:AssumeRoleWithWebIdentity\",
        \"Condition\": {
          \"StringEquals\": { \"$oidc_host:aud\": \"sts.amazonaws.com\" },
          \"StringLike\": { \"$oidc_host:sub\": \"$github_subject\" }
        }
      }]
    }" >/dev/null
  aws iam wait role-exists --role-name "$role_name"
fi

# 4. Attach the policies that are missing.
attached=$(aws iam list-attached-role-policies --role-name "$role_name" \
  --query 'AttachedPolicies[].[PolicyArn]' --output text)

for arn in \
  "arn:aws:iam::aws:policy/AmazonSSMFullAccess" \
  "arn:aws:iam::aws:policy/AmazonVPCFullAccess" \
  "arn:aws:iam::aws:policy/AutoScalingFullAccess" \
  "arn:aws:iam::aws:policy/ElasticLoadBalancingFullAccess" \
  "arn:aws:iam::aws:policy/IAMFullAccess" \
  "arn:aws:iam::aws:policy/AmazonEC2FullAccess" \
  "$policy_arn" "$@"; do
  if [[ $'\n'"$attached"$'\n' != *$'\n'"$arn"$'\n'* ]]; then
    aws iam attach-role-policy --role-name "$role_name" --policy-arn "$arn"
    attached+=$'\n'"$arn"
  fi
done

# 5. Grant access to the dev network state and lock file.
if ! iam_exists get-role-policy \
  --role-name "$role_name" --policy-name "$state_policy_name"; then
  state_policy=$(cat <<JSON
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "$state_bucket_arn"
    },
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject"],
      "Resource": "$state_object_arn"
    },
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"],
      "Resource": "${state_object_arn}.tflock"
    }
  ]
}
JSON
)
  aws iam put-role-policy \
    --role-name "$role_name" \
    --policy-name "$state_policy_name" \
    --policy-document "$state_policy"
fi

role_arn=$(aws iam get-role --role-name "$role_name" --query Role.Arn --output text)
printf 'GitHub Actions role ARN: %s\n' "$role_arn"