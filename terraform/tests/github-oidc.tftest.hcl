mock_provider "aws" {}

run "trust_policy_scoped_to_main" {
  command = apply

  module {
    source = "../modules/github-oidc"
  }

  variables {
    github_org   = "maxter9595"
    repo_pattern = "*"
    branch       = "main"
    role_name    = "github-actions-dev"
  }

  assert {
    condition     = aws_iam_role.github_actions.name == "github-actions-dev"
    error_message = "IAM role name should equal var.role_name"
  }

  assert {
    condition     = aws_iam_openid_connect_provider.github.url == "https://token.actions.githubusercontent.com"
    error_message = "OIDC provider URL should be token.actions.githubusercontent.com"
  }

  assert {
    condition     = contains(aws_iam_openid_connect_provider.github.client_id_list, "sts.amazonaws.com")
    error_message = "OIDC provider client_id_list should contain sts.amazonaws.com"
  }

  assert {
    condition     = strcontains(aws_iam_role.github_actions.assume_role_policy, "repo:maxter9595/*:ref:refs/heads/main")
    error_message = "Trust policy must be scoped to repo:maxter9595/*:ref:refs/heads/main"
  }

  assert {
    condition     = strcontains(aws_iam_role.github_actions.assume_role_policy, "sts:AssumeRoleWithWebIdentity")
    error_message = "Trust policy must use sts:AssumeRoleWithWebIdentity"
  }
}
