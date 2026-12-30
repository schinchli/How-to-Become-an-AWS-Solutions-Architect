#!/bin/bash
# Deletes everything scripts/deploy.sh created. Usage: scripts/destroy.sh [stack-name]
set -euo pipefail
stack="${1:-lab3-wordpress-ecs}"
aws cloudformation delete-stack --stack-name "$stack"
aws cloudformation wait stack-delete-complete --stack-name "$stack"
echo "Deleted $stack"
