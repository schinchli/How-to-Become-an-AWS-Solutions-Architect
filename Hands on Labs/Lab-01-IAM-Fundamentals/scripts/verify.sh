#!/bin/bash
# Prints what each lab user may do, as IAM itself evaluates it. Changes nothing and needs no access keys.
# Usage: scripts/verify.sh [user-prefix]
set -euo pipefail
prefix="${1:-}"
account=$(aws sts get-caller-identity --query Account --output text)
actions=(s3:ListAllMyBuckets ec2:DescribeInstances dynamodb:ListTables lambda:InvokeFunction iam:ListUsers billing:GetBillingData ce:GetCostAndUsage)
printf '%-14s' user; for a in "${actions[@]}"; do printf '%-26s' "$a"; done; echo
for n in 1 2 3 4 5; do
  printf '%-14s' "${prefix}user$n"
  aws iam simulate-principal-policy --policy-source-arn "arn:aws:iam::${account}:user/${prefix}user$n" \
    --action-names "${actions[@]}" --query 'EvaluationResults[].EvalDecision' --output text |
    tr '\t' '\n' | while read -r d; do printf '%-26s' "$d"; done
  echo
done
