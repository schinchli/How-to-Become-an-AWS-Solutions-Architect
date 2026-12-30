#!/bin/bash
# Deletes everything deploy.sh created, notes and recordings included. Usage: ./destroy.sh
set -euo pipefail
cd "$(dirname "$0")/cdk"
# Deleting many Lambda permissions at once can hit "concurrent update operation"; a second pass clears it.
npx cdk destroy --force || npx cdk destroy --force
# Lambda creates its log groups outside the stack, so they outlive it.
for group in $(aws logs describe-log-groups --log-group-name-prefix /aws/lambda/TodoNotes --query 'logGroups[].logGroupName' --output text); do
  aws logs delete-log-group --log-group-name "$group"
done
rm -f ../outputs.json
git -C .. checkout -- frontend/src/config.js 2>/dev/null || true   # put the placeholder config back
echo "Deleted TodoNotesStack"
