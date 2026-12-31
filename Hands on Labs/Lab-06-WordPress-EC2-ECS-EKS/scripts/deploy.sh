#!/bin/bash
# Builds the whole lab: shared data, EC2, ECS, EKS, HTTPS and the content. Safe to run again.
# Usage: scripts/deploy.sh [cloudformation|terraform]     (20 to 30 minutes)
source "$(dirname "$0")/lib.sh"

# 1. The AWS resources. EC2 installs WordPress into the shared database, so it comes before ECS and EKS.
if [ "$TOOL" = terraform ]; then
  tf init -input=false
  tf apply -input=false -auto-approve
else
  for name in network data ec2 ecs eks; do stack $name; done
fi

# 2. The Kubernetes objects
kubeconfig
FILE_SYSTEM_ID=$(value file_system_id) ACCESS_POINT_ID=$(value access_point_id) DB_HOST=$(value db_host) \
  python3 -c 'import os,sys,re; print(re.sub(r"\$\{(\w+)\}", lambda m: os.environ[m[1]], sys.stdin.read()))' \
  < "$ROOT/kubernetes/wordpress.yaml" > "$ROOT/.rendered.yaml"
kubectl create namespace wordpress --dry-run=client -o yaml | kubectl apply -f -
aws secretsmanager get-secret-value --secret-id "$(value db_secret_arn)" --query SecretString --output text \
  | python3 -c 'import json,sys; print(json.dumps({"apiVersion":"v1","kind":"Secret","metadata":{"name":"wordpress-db","namespace":"wordpress"},"stringData":{"WORDPRESS_DB_PASSWORD":json.load(sys.stdin)["password"]}}))' \
  | kubectl apply -f -
applied=$(kubectl apply -f "$ROOT/.rendered.yaml"); echo "$applied"
# Pods read the ConfigMap only at startup
if grep -q 'configmap/wordpress configured' <<< "$applied"; then kubectl -n wordpress rollout restart deployment/wordpress; fi
kubectl -n wordpress rollout status deployment/wordpress --timeout=10m
kubectl -n wordpress wait ingress/wordpress --for=jsonpath='{.status.loadBalancer.ingress[0].hostname}' --timeout=5m

# 3. HTTPS. Only now does the load balancer that Kubernetes created have a name.
if [ "$TOOL" = terraform ]; then
  echo "eks_origin = \"$(eks_host)\"" > "$ROOT/terraform/eks.auto.tfvars"
  tf apply -input=false -auto-approve
else
  host() { sed 's#^http://##' <<< "$1"; }
  stack https --parameter-overrides "Ec2Origin=$(host "$(value ec2_url)")" "EcsOrigin=$(host "$(value ecs_url)")" "EksOrigin=$(eks_host)"
fi

# 4. A home page and an article, written once to the shared database
in_pod() { kubectl -n wordpress exec -i deployment/wordpress -- "$@"; }
in_pod tee /var/www/html/wp-content/mu-plugins/wordpress-three-ways.php < "$ROOT/content/wordpress-three-ways.php" >/dev/null
in_pod tee /tmp/article.html < "$ROOT/content/article.html" >/dev/null
in_pod tee /tmp/seed.php < "$ROOT/content/seed.php" >/dev/null
in_pod php /tmp/seed.php "$(value ec2_https_url)" "$(value ecs_https_url)" "$(value eks_https_url)" /tmp

"$ROOT/scripts/check.sh" "$TOOL"
