# =============================================================================
# One WordPress on Amazon EC2, Amazon ECS and Amazon EKS, sharing one database
# Terraform Configuration
# =============================================================================

terraform {
  required_version = ">= 1.11" # write-only arguments keep the passwords out of the state file
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = {
      Project   = var.name
      ManagedBy = "Terraform"
    }
  }
}

locals {
  # The same settings for all three platforms
  wordpress_config_extra = "if(($_SERVER['HTTP_CLOUDFRONT_FORWARDED_PROTO']??'')==='https')$_SERVER['HTTPS']='on';define('WP_HOME',(isset($_SERVER['HTTPS'])?'https://':'http://').($_SERVER['HTTP_HOST']??'localhost'));define('WP_SITEURL',WP_HOME);define('MYSQL_CLIENT_FLAGS',MYSQLI_CLIENT_SSL|MYSQLI_CLIENT_SSL_DONT_VERIFY_SERVER_CERT);define('DISALLOW_FILE_MODS',true);"

  # Placeholders on purpose: WordPress then keeps its login salts in the shared database, so every copy accepts the same cookie
  wordpress_salts = {
    for key in ["AUTH_KEY", "SECURE_AUTH_KEY", "LOGGED_IN_KEY", "NONCE_KEY", "AUTH_SALT", "SECURE_AUTH_SALT", "LOGGED_IN_SALT", "NONCE_SALT"] :
    "WORDPRESS_${key}" => "put your unique phrase here"
  }

  # Which security group may reach the database and the files, per platform
  clients = {
    ec2 = aws_security_group.ec2.id
    ecs = aws_security_group.ecs_task.id
    eks = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
  }
}
