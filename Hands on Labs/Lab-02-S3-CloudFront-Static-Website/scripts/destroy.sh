#!/bin/bash
# Deletes everything scripts/deploy.sh created. Usage: scripts/destroy.sh [stack-name]
set -euo pipefail
stack="${1:-lab2-static-website}"
bucket=$(aws cloudformation describe-stacks --stack-name "$stack" --query "Stacks[0].Outputs[?OutputKey=='BucketName'].OutputValue" --output text)
aws s3 rm "s3://$bucket" --recursive   # CloudFormation will not delete a bucket that still holds files
aws cloudformation delete-stack --stack-name "$stack"
aws cloudformation wait stack-delete-complete --stack-name "$stack"
echo "Deleted $stack"
