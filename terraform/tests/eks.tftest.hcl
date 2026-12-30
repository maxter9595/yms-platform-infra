mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"eks.amazonaws.com\"},\"Action\":\"sts:AssumeRole\"}]}"
    }
  }
}

run "cluster_node_group_and_oidc" {
  command = plan

  module {
    source = "../modules/eks"
  }

  variables {
    cluster_name   = "yms-dev"
    subnet_ids     = ["subnet-111", "subnet-222", "subnet-333"]
    instance_types = ["t3.medium"]
    desired_size   = 2
    min_size       = 1
    max_size       = 4
  }

  assert {
    condition     = aws_eks_cluster.this.version == "1.30"
    error_message = "Cluster must use Kubernetes 1.30"
  }

  assert {
    condition     = aws_eks_node_group.this.node_group_name == "yms-dev-workers"
    error_message = "Node group name should be <cluster_name>-workers"
  }

  assert {
    condition     = aws_eks_node_group.this.ami_type == "AL2023_x86_64_STANDARD"
    error_message = "Node group must use Amazon Linux 2023"
  }

  assert {
    condition     = aws_eks_node_group.this.scaling_config[0].desired_size == 2
    error_message = "Node group desired_size should be passed through"
  }

  assert {
    condition     = contains(aws_iam_openid_connect_provider.this.client_id_list, "sts.amazonaws.com")
    error_message = "OIDC provider client_id_list should contain sts.amazonaws.com"
  }

  assert {
    condition     = length(aws_iam_openid_connect_provider.this.thumbprint_list) == 1
    error_message = "OIDC provider should have exactly one thumbprint"
  }
}
