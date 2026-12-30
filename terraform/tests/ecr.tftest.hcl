mock_provider "aws" {}

run "three_repositories_with_scan_and_lifecycle" {
  command = plan

  module {
    source = "../modules/ecr"
  }

  variables {
    repository_names = ["orchestrator", "assistant", "gateway"]
  }

  assert {
    condition     = length(aws_ecr_repository.this) == 3
    error_message = "Expected exactly 3 ECR repositories"
  }

  assert {
    condition     = aws_ecr_repository.this["orchestrator"].name == "yms/orchestrator"
    error_message = "orchestrator repo should be named yms/orchestrator"
  }

  assert {
    condition     = aws_ecr_repository.this["assistant"].name == "yms/assistant"
    error_message = "assistant repo should be named yms/assistant"
  }

  assert {
    condition     = aws_ecr_repository.this["gateway"].name == "yms/gateway"
    error_message = "gateway repo should be named yms/gateway"
  }

  assert {
    condition     = alltrue([for r in aws_ecr_repository.this : r.image_scanning_configuration[0].scan_on_push])
    error_message = "All repositories must have scan_on_push enabled"
  }

  assert {
    condition     = length(aws_ecr_lifecycle_policy.this) == 3
    error_message = "Expected 3 lifecycle policies (one per repository)"
  }
}
