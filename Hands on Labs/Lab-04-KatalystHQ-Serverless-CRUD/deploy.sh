#!/bin/bash
# Deploys the backend with CDK, builds the React app against it and uploads it.
# Usage: ./deploy.sh     (needs Node.js 20+, the AWS CLI and jq; takes about 8 minutes the first time)
set -euo pipefail
cd "$(dirname "$0")"
for tool in node npm aws jq; do command -v "$tool" >/dev/null || { echo "$tool is required" >&2; exit 1; }; done

region="${AWS_REGION:-${AWS_DEFAULT_REGION:-$(aws configure get region || true)}}"
# The web ACL is attached to CloudFront, and CloudFront-scope web ACLs exist only in us-east-1.
[ "$region" = "us-east-1" ] || { echo "Deploy this lab in us-east-1 (current region: ${region:-not set})" >&2; exit 1; }
account=$(aws sts get-caller-identity --query Account --output text)

(cd cdk && npm install --no-audit --no-fund
 npx cdk bootstrap "aws://$account/$region"          # once per account and region; a no-op afterwards
 npx cdk deploy --require-approval never --outputs-file ../outputs.json)

out() { jq -r ".TodoNotesStack.$1" outputs.json; }
cat > frontend/src/config.js <<CONFIG
// Written by deploy.sh from the stack outputs. These are identifiers, not secrets.
export const awsConfig = {
  region: '$region',
  userPoolId: '$(out UserPoolId)',
  userPoolClientId: '$(out UserPoolClientId)',
  identityPoolId: '$(out IdentityPoolId)',
  apiEndpoint: '$(out ApiEndpoint)',
  audioBucket: '$(out AudioBucketName)',
};
CONFIG

(cd frontend && npm install --no-audit --no-fund && npm run build)
aws s3 sync frontend/build/ "s3://$(out WebsiteBucketName)" --delete
aws cloudfront create-invalidation --distribution-id "$(out DistributionId)" --paths "/*" --query Invalidation.Status --output text
echo "Application: $(out CloudFrontURL)"
