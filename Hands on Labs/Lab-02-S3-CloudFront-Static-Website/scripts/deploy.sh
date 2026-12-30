#!/bin/bash
# Deploys the lab with CloudFormation, uploads the website and prints its address.
# Usage: scripts/deploy.sh [stack-name]     (run from the lab folder)
set -euo pipefail
stack="${1:-lab2-static-website}"
out() { aws cloudformation describe-stacks --stack-name "$stack" --query "Stacks[0].Outputs[?OutputKey=='$1'].OutputValue" --output text; }

aws cloudformation deploy --stack-name "$stack" --template-file cloudformation/template.yaml
aws s3 sync website "s3://$(out BucketName)/" --delete
# The edge keeps the old copy for up to a day; this makes an update visible at once.
aws cloudfront create-invalidation --distribution-id "$(out DistributionId)" --paths "/*" --query Invalidation.Status --output text
echo "Website: $(out WebsiteUrl)"
