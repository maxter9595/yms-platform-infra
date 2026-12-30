#!/usr/bin/env bash
set -euo pipefail

# Creates the S3 bucket + DynamoDB table for Terraform remote state.
# Usage: ./scripts/bootstrap-state.sh [bucket] [region]
BUCKET="${1:-yms-platform-tfstate}"
TABLE="${TABLE:-yms-platform-tfstate-lock}"
REGION="${AWS_REGION:-eu-west-1}"

echo ">> Creating state bucket s3://${BUCKET} (region ${REGION})"
aws s3api create-bucket \
  --bucket "${BUCKET}" \
  --region "${REGION}" \
  --create-bucket-configuration LocationConstraint="${REGION}" 2>/dev/null || true

aws s3api put-bucket-versioning \
  --bucket "${BUCKET}" \
  --versioning-configuration Status=Enabled

echo ">> Creating lock table ${TABLE}"
aws dynamodb create-table \
  --table-name "${TABLE}" \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region "${REGION}" 2>/dev/null || true

echo ">> Done. State backend: s3://${BUCKET} + dynamodb ${TABLE}"
