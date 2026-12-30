#!/usr/bin/env bash
set -euo pipefail

# Destroys all Terraform-managed resources for an environment.
# Usage: ./scripts/teardown.sh [dev|staging|prod]
ENV="${1:-dev}"

if [[ ! -d "terraform/environments/${ENV}" ]]; then
  echo "Unknown environment: ${ENV}" >&2
  exit 1
fi

cd "terraform/environments/${ENV}"
terraform init -reconfigure
terraform destroy -auto-approve

echo ">> Teardown of ${ENV} complete."
