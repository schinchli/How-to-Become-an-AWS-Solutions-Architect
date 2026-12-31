# -----------------------------------------------------------------------------
# Shared state: RDS for posts, EFS for wp-content, Secrets Manager for passwords
# -----------------------------------------------------------------------------

# Generated during apply and handed straight to Secrets Manager. Never written to the state file.
ephemeral "random_password" "generated" {
  for_each = { db = 32, admin = 24 }
  length   = each.value
  special  = false
}

resource "aws_secretsmanager_secret" "this" {
  for_each                = { db = "wordpress", admin = "wpadmin" }
  name_prefix             = "${var.name}-${each.key}-"
  recovery_window_in_days = 0 # a lab: delete at once
}

resource "aws_secretsmanager_secret_version" "this" {
  for_each                 = { db = "wordpress", admin = "wpadmin" }
  secret_id                = aws_secretsmanager_secret.this[each.key].id
  secret_string_wo         = jsonencode({ username = each.value, password = ephemeral.random_password.generated[each.key].result })
  secret_string_wo_version = 1
}

# Read back what was stored, so a second apply can never give the database a different password
ephemeral "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret_version.this["db"].secret_id
}

resource "aws_security_group" "data" {
  for_each    = { db = "MySQL", efs = "NFS" }
  name_prefix = "${var.name}-${each.key}-"
  description = "${each.value}, opened for each platform below"
  vpc_id      = aws_vpc.this.id
}

resource "aws_vpc_security_group_ingress_rule" "db" {
  for_each                     = local.clients
  security_group_id            = aws_security_group.data["db"].id
  referenced_security_group_id = each.value
  description                  = "MySQL from ${each.key}"
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
}

resource "aws_vpc_security_group_ingress_rule" "efs" {
  for_each                     = local.clients
  security_group_id            = aws_security_group.data["efs"].id
  referenced_security_group_id = each.value
  description                  = "NFS from ${each.key}"
  ip_protocol                  = "tcp"
  from_port                    = 2049
  to_port                      = 2049
}

resource "aws_db_subnet_group" "this" {
  name_prefix = "${var.name}-"
  subnet_ids  = aws_subnet.data[*].id
}

resource "aws_db_instance" "this" {
  identifier_prefix       = "${var.name}-"
  engine                  = "mysql"
  engine_version          = "8.4"
  instance_class          = "db.t4g.micro"
  allocated_storage       = 20
  storage_type            = "gp3"
  storage_encrypted       = true
  db_name                 = "wordpress"
  username                = "wordpress"
  password_wo             = jsondecode(ephemeral.aws_secretsmanager_secret_version.db.secret_string).password
  password_wo_version     = 1
  db_subnet_group_name    = aws_db_subnet_group.this.name
  vpc_security_group_ids  = [aws_security_group.data["db"].id]
  publicly_accessible     = false
  backup_retention_period = 1
  skip_final_snapshot     = true # a lab: set to false to keep the posts
}

resource "aws_efs_file_system" "this" {
  encrypted       = true
  throughput_mode = "elastic"
  tags            = { Name = var.name }
}

resource "aws_efs_mount_target" "this" {
  count           = 2
  file_system_id  = aws_efs_file_system.this.id
  subnet_id       = aws_subnet.data[count.index].id
  security_groups = [aws_security_group.data["efs"].id]
}

# User 33 is www-data in the WordPress image
resource "aws_efs_access_point" "this" {
  file_system_id = aws_efs_file_system.this.id
  posix_user {
    uid = 33
    gid = 33
  }
  root_directory {
    path = "/wp-content"
    creation_info {
      owner_uid   = 33
      owner_gid   = 33
      permissions = "755"
    }
  }
}
