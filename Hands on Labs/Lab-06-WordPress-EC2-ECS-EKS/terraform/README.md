# Terraform: WordPress on EC2, ECS Fargate and EKS

This builds the AWS side of [Lab 6](../README.md). `scripts/deploy.sh terraform` runs it for you, together with the Kubernetes step that Terraform does not do.

## Quick Start

```bash
# From the lab folder: everything, end to end
scripts/deploy.sh terraform
scripts/check.sh terraform
scripts/destroy.sh terraform
```

To look before you build:

```bash
cd terraform
terraform init
terraform plan        # 59 resources on the first run
```

## Files Structure

```
terraform/
├── main.tf                  # Providers and the settings all three platforms share
├── network.tf               # VPC, public and data subnets
├── data.tf                  # RDS, EFS, Secrets Manager and who may reach them
├── ec2.tf                   # Platform 1: one instance
├── user-data.sh.tftpl       # Its first boot: Docker, EFS, WordPress
├── ecs.tf                   # Platform 2: ECS service on Fargate
├── eks.tf                   # Platform 3: EKS Auto Mode cluster
├── https.tf                 # One CloudFront distribution per platform
├── variables.tf             # Inputs, all with defaults
├── outputs.tf               # Addresses and names the scripts read
└── terraform.tfvars.example # Example configuration
```

## Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `region` | `ap-south-1` | With the scripts, set `AWS_REGION` instead |
| `name` | `lab6-wordpress` | Prefix for resource names |
| `vpc_cidr` | `10.61.0.0/16` | Address range of the new network |
| `image` | WordPress 7.0, PHP 8.3 | Same image on all platforms |
| `kubernetes_version` | `1.37` | EKS version |
| `eks_origin` | empty | Filled in by `scripts/deploy.sh` |

## Four Things Worth Reading in the Code

1. **Passwords stay out of the state file.** `data.tf` generates them as `ephemeral` values and stores them with write-only arguments (`secret_string_wo`, `password_wo`). This needs Terraform 1.11 or newer.
2. **"Running" is not "working".** Terraform thinks an instance is done when it boots. `terraform_data.wordpress_ready` waits until WordPress answers, and ECS waits for that. CloudFormation does the same with `cfn-signal`.
3. **Two applies.** Kubernetes creates the EKS load balancer, so Terraform cannot know its name on the first run. The script passes it in as `eks_origin` and applies again.
4. **What Terraform does not delete.** It did not create that load balancer, so it cannot remove it. `scripts/destroy.sh` deletes the Kubernetes namespace first. Do not run `terraform destroy` on its own.

## Terraform and CloudFormation in This Lab

| | Terraform | CloudFormation |
|---|---|---|
| Split | One configuration, several files | Six stacks, connected by exports |
| State | A local file; use S3 for a team | Kept by AWS |
| Three distributions | `for_each` | `Fn::ForEach` |
| Password | Ephemeral value, write-only argument | Generated secret, dynamic reference |
| Wait for WordPress | `terraform_data` with a check | `CreationPolicy` and `cfn-signal` |
| On delete | Database and files are deleted | Keeps a snapshot and the files; the script then deletes both |
