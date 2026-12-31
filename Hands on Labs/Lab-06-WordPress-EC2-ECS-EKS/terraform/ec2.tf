# -----------------------------------------------------------------------------
# Platform 1: Amazon EC2. One server, one container. You own the operating system.
# It also installs WordPress into the shared database, so ECS and EKS wait for it.
# -----------------------------------------------------------------------------

data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_security_group" "ec2" {
  name_prefix = "${var.name}-ec2-"
  description = "HTTP from the internet, no SSH (use Session Manager)"
  vpc_id      = aws_vpc.this.id
  ingress {
    protocol    = "tcp"
    from_port   = 80
    to_port     = 80
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_iam_role" "ec2" {
  name_prefix = "${var.name}-ec2-"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "ec2.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "ec2_secrets" {
  name = "ReadWordPressSecrets"
  role = aws_iam_role.ec2.id
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "secretsmanager:GetSecretValue", Resource = values(aws_secretsmanager_secret.this)[*].arn }]
  })
}

resource "aws_iam_instance_profile" "ec2" {
  name_prefix = "${var.name}-ec2-"
  role        = aws_iam_role.ec2.name
}

resource "aws_instance" "wordpress" {
  ami                         = data.aws_ssm_parameter.al2023.insecure_value
  instance_type               = "t3.small"
  iam_instance_profile        = aws_iam_instance_profile.ec2.name
  subnet_id                   = aws_subnet.public[0].id
  vpc_security_group_ids      = [aws_security_group.ec2.id]
  user_data_replace_on_change = true # user data runs only on first boot
  user_data = templatefile("${path.module}/user-data.sh.tftpl", {
    region       = var.region
    image        = var.image
    file_system  = aws_efs_file_system.this.id
    access_point = aws_efs_access_point.this.id
    db_host      = aws_db_instance.this.address
    db_secret    = aws_secretsmanager_secret.this["db"].arn
    admin_secret = aws_secretsmanager_secret.this["admin"].arn
    config_extra = local.wordpress_config_extra
    salts        = local.wordpress_salts
  })
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }
  root_block_device {
    volume_size = 20
    volume_type = "gp3"
    encrypted   = true
  }
  tags = { Name = "${var.name}-ec2" }

  # A newer Amazon Linux image must not replace a running server
  lifecycle {
    ignore_changes = [ami]
  }
  depends_on = [
    aws_efs_mount_target.this, aws_route_table_association.public,
    aws_vpc_security_group_ingress_rule.db, aws_vpc_security_group_ingress_rule.efs,
    aws_iam_role_policy.ec2_secrets, aws_iam_role_policy_attachment.ec2_ssm,
  ]
}

# Terraform thinks a server is done when it boots. This waits until WordPress really answers.
resource "terraform_data" "wordpress_ready" {
  triggers_replace = [aws_instance.wordpress.id]
  provisioner "local-exec" {
    command = "for i in $(seq 90); do curl -fsS -m 5 -o /dev/null http://${aws_instance.wordpress.public_dns}/ 2>/dev/null && exit 0; sleep 10; done; echo 'WordPress did not answer in 15 minutes' >&2; exit 1"
  }
}
