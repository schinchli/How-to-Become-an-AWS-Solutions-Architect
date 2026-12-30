#!/bin/bash
# Deploys the lab into the default VPC with CloudFormation and prints the WordPress address.
# Usage: scripts/deploy.sh [stack-name]     (run from the lab folder; takes about 5 minutes)
set -euo pipefail
stack="${1:-lab3-wordpress-ecs}"

vpc=$(aws ec2 describe-vpcs --filters Name=is-default,Values=true --query 'Vpcs[0].VpcId' --output text)
[ "$vpc" != "None" ] || { echo "This region has no default VPC. Create one with: aws ec2 create-default-vpc" >&2; exit 1; }
# Two default subnets in different Availability Zones: a load balancer needs at least two.
subnets=$(aws ec2 describe-subnets --filters "Name=vpc-id,Values=$vpc" Name=default-for-az,Values=true \
  --query 'Subnets[0:2].SubnetId' --output text | tr '\t' ',')

aws cloudformation deploy --stack-name "$stack" --template-file cloudformation/template.yaml \
  --capabilities CAPABILITY_IAM --parameter-overrides "VpcId=$vpc" "SubnetIds=$subnets"
aws cloudformation describe-stacks --stack-name "$stack" \
  --query "Stacks[0].Outputs[?OutputKey=='WordPressUrl'].OutputValue" --output text
