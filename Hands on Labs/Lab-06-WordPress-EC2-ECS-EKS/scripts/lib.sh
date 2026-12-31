# Sourced by the other scripts. TOOL says which tool built the lab: cloudformation (default) or terraform.
set -euo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
export AWS_REGION=${AWS_REGION:-ap-south-1} AWS_PAGER="" KUBECONFIG=$ROOT/.kubeconfig
export TF_VAR_region=$AWS_REGION
TOOL=${1:-cloudformation}
case $TOOL in cloudformation|terraform) ;; *) echo "Usage: $0 [cloudformation|terraform]" >&2; exit 1 ;; esac

stack() { local name=$1; shift
  aws cloudformation deploy --stack-name "wp-$name" --template-file "$ROOT/cloudformation/$name.yaml" \
    --capabilities CAPABILITY_IAM CAPABILITY_AUTO_EXPAND --no-fail-on-empty-changeset "$@"; }
out() { aws cloudformation describe-stacks --stack-name "wp-$1" --query "Stacks[0].Outputs[?OutputKey=='$2'].OutputValue" --output text; }
tf() { terraform -chdir="$ROOT/terraform" "$@"; }

# One name for each value, whichever tool built it
value() {
  if [ "$TOOL" = terraform ]; then tf output -raw "$1"; return; fi
  case $1 in
    db_host) out data DbHost ;;               db_secret_arn) out data DbSecretArn ;;
    file_system_id) out data FileSystemId ;;  access_point_id) out data AccessPointId ;;
    cluster_name) out eks ClusterName ;;
    ec2_url) out ec2 Url ;;                   ecs_url) out ecs Url ;;
    ec2_https_url) out https Ec2Url ;;        ecs_https_url) out https EcsUrl ;;  eks_https_url) out https EksUrl ;;
  esac
}
kubeconfig() { aws eks update-kubeconfig --name "$(value cluster_name)" --alias lab6 >/dev/null; }
eks_host() { kubectl -n wordpress get ingress wordpress -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'; }
