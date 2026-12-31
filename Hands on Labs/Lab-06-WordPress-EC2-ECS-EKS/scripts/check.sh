#!/bin/bash
# Are all three sites up, and is each one served by the right platform? Exits 1 if not.
# Usage: scripts/check.sh [cloudformation|terraform]
source "$(dirname "$0")/lib.sh"
fail=0
while read -r key want; do
  url=$(value "$key")
  # A new load balancer name can take a few minutes to resolve
  for _ in {1..20}; do
    html=$(curl -fsSL -m 20 "$url/" 2>/dev/null || true)
    if grep -q "Served by $want" <<< "$html"; then s=OK; break; fi
    s=FAIL; sleep 15
  done
  [ $s = OK ] || fail=1
  printf '%-5s %-28s %s\n' "$s" "$want" "$url"
done <<< "ec2_https_url Amazon EC2
ecs_https_url Amazon ECS on AWS Fargate
eks_https_url Amazon EKS"
exit $fail
