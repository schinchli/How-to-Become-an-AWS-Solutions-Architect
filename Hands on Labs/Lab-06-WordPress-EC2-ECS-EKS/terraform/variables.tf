# =============================================================================
# Variables
# =============================================================================

variable "region" {
  description = "AWS Region for everything except CloudFront, which is global"
  type        = string
  default     = "ap-south-1"
}

variable "name" {
  description = "Prefix for the names of the resources"
  type        = string
  default     = "lab6-wordpress"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,18}[a-z0-9]$", var.name))
    error_message = "Use 3 to 20 lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "vpc_cidr" {
  description = "Address range of the network, a /16"
  type        = string
  default     = "10.61.0.0/16"
}

variable "image" {
  description = "WordPress container image, the same on all three platforms"
  type        = string
  default     = "public.ecr.aws/docker/library/wordpress:7.0-php8.3-apache"
}

variable "kubernetes_version" {
  description = "Kubernetes version of the EKS cluster"
  type        = string
  default     = "1.37"
}

variable "eks_origin" {
  description = "Name of the load balancer that the Kubernetes Ingress creates. scripts/deploy.sh fills it in; empty means no CloudFront for EKS yet."
  type        = string
  default     = ""
}
