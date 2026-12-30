locals {
  oidc_issuer = trimprefix(var.oidc_provider_url, "https://")
}

resource "aws_iam_role" "this" {
  for_each = toset(var.services)

  name = "yms-${each.key}-irsa"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.oidc_provider_arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${local.oidc_issuer}:sub" = "system:serviceaccount:${var.namespace}:${each.key}"
          }
        }
      }
    ]
  })

  tags = merge(var.tags, { Name = "yms-${each.key}-irsa" })
}

resource "aws_iam_role_policy" "secrets" {
  for_each = toset(var.services)
  name     = "secrets-read"
  role     = aws_iam_role.this[each.key].name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
        Resource = var.rds_secret_arn == "" ? "*" : var.rds_secret_arn
      }
    ]
  })
}

output "role_arns" {
  description = "IRSA role ARNs keyed by service name"
  value = {
    for name, role in aws_iam_role.this : name => role.arn
  }
}

output "oidc_issuer" {
  description = "OIDC issuer (without https://)"
  value       = local.oidc_issuer
}
