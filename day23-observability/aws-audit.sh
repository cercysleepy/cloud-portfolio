#!/bin/bash
REGION=$(aws configure get region)
echo "=== AWS Audit ($REGION) ==="

echo "--- Running EC2 Instances ---"
aws ec2 describe-instances \
  --filters "Name=instance-state-name,Values=running" \
  --query "Reservations[*].Instances[*].[InstanceId,InstanceType,Tags[?Key=='Name'].Value|[0]]" \
  --output table

echo "--- Load Balancers ---"
aws elbv2 describe-load-balancers \
  --query "LoadBalancers[*].[LoadBalancerName,State.Code]" \
  --output table

echo "--- S3 Buckets ---"
aws s3 ls

echo "--- Lambda Functions ---"
aws lambda list-functions \
  --query "Functions[*].[FunctionName,Runtime]" \
  --output table
