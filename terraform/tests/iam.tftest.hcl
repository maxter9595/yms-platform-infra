mock_provider "aws" {}

run "irsa_roles_and_trust" {
  command = plan

  module {
    source = "../modules/iam"
  }

  variables {
    cluster_name      = "yms-dev"
    oidc_provider_arn = "arn:aws:iam::123456789012:oidc-provider/oidc.eks.eu-west-1.amazonaws.com/id/ABCDE"
    oidc_provider_url = "https://oidc.eks.eu-west-1.amazonaws.com/id/ABCDE"
    services          = ["orchestrator", "assistant", "gateway"]
    namespace         = "yms"
  }

  assert {
    condition     = length(aws_iam_role.this) == 3
    error_message = "Expected 3 IRSA roles (one per service)"
  }

  assert {
    condition     = aws_iam_role.this["orchestrator"].name == "yms-orchestrator-irsa"
    error_message = "Orchestrator IRSA role should be named yms-orchestrator-irsa"
  }

  assert {
    condition     = aws_iam_role.this["assistant"].name == "yms-assistant-irsa"
    error_message = "Assistant IRSA role should be named yms-assistant-irsa"
  }

  assert {
    condition     = aws_iam_role.this["gateway"].name == "yms-gateway-irsa"
    error_message = "Gateway IRSA role should be named yms-gateway-irsa"
  }

  assert {
    condition     = strcontains(aws_iam_role.this["orchestrator"].assume_role_policy, "system:serviceaccount:yms:orchestrator")
    error_message = "Trust policy must scope to system:serviceaccount:yms:orchestrator"
  }

  assert {
    condition     = strcontains(aws_iam_role.this["orchestrator"].assume_role_policy, "sts:AssumeRoleWithWebIdentity")
    error_message = "Trust policy must use sts:AssumeRoleWithWebIdentity"
  }

  assert {
    condition     = strcontains(aws_iam_role_policy.secrets["orchestrator"].policy, "secretsmanager:GetSecretValue")
    error_message = "Secrets policy must grant secretsmanager:GetSecretValue"
  }
}

run "rds_secret_scoped" {
  command = plan

  module {
    source = "../modules/iam"
  }

  variables {
    cluster_name      = "yms-prod"
    oidc_provider_arn = "arn:aws:iam::123456789012:oidc-provider/oidc.eks.eu-west-1.amazonaws.com/id/PROD"
    oidc_provider_url = "https://oidc.eks.eu-west-1.amazonaws.com/id/PROD"
    services          = ["orchestrator"]
    namespace         = "yms"
    rds_secret_arn    = "arn:aws:secretsmanager:eu-west-1:123456789012:secret:yms-prod-rds-password"
  }

  assert {
    condition     = strcontains(aws_iam_role_policy.secrets["orchestrator"].policy, "arn:aws:secretsmanager:eu-west-1:123456789012:secret:yms-prod-rds-password")
    error_message = "Secrets policy must scope Resource to the provided rds_secret_arn"
  }
}
