#!/bin/bash
# Deletes everything scripts/deploy.sh created, including the database, its snapshots and the files.
# Usage: scripts/destroy.sh [cloudformation|terraform]     (about 20 minutes)
source "$(dirname "$0")/lib.sh"

# The Ingress made a load balancer that neither tool knows about. It must go first, or the network cannot be deleted.
if cluster=$(value cluster_name 2>/dev/null) && [ -n "$cluster" ]; then
  kubeconfig
  kubectl delete namespace wordpress --ignore-not-found --timeout=10m
  # Kubernetes objects outside the namespace still point at the file system
  kubectl delete pv wp-content --ignore-not-found --timeout=2m
fi

if [ "$TOOL" = terraform ]; then
  tf destroy -input=false -auto-approve
  rm -f "$ROOT/terraform/eks.auto.tfvars"
else
  # Look these up while the stack still exists
  resource() { aws cloudformation describe-stack-resource --stack-name wp-data --logical-resource-id "$1" --query StackResourceDetail.PhysicalResourceId --output text 2>/dev/null || true; }
  fs=$(resource FileSystem) db=$(resource Database)
  for group in https "ec2 ecs eks" data network; do
    for name in $group; do aws cloudformation delete-stack --stack-name "wp-$name"; done
    for name in $group; do aws cloudformation wait stack-delete-complete --stack-name "wp-$name"; echo "Deleted wp-$name"; done
  done
  # The template keeps the files and takes a last snapshot of the database. In a lab, delete both.
  if [ -n "$fs" ]; then aws efs delete-file-system --file-system-id "$fs"; echo "Deleted file system $fs"; fi
  if [ -n "$db" ]; then
    for snap in $(aws rds describe-db-snapshots --db-instance-identifier "$db" --snapshot-type manual --query 'DBSnapshots[].DBSnapshotIdentifier' --output text); do
      aws rds delete-db-snapshot --db-snapshot-identifier "$snap" >/dev/null; echo "Deleted snapshot $snap"
    done
  fi
fi
rm -f "$ROOT/.kubeconfig" "$ROOT/.rendered.yaml"
