#!/bin/bash

# Synapse AWS Resources - True Standby Mode
# Deletes everything, keeps only CloudFormation templates (free)

set -e

STACK_NAME="synapse-monolith-v3"
REGION="us-east-1"

echo "🔄 Putting Synapse resources in true standby mode..."

# Delete S3 bucket contents first
echo "🗑️ Emptying S3 bucket..."
BUCKET_NAME=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`ScraperBucketName`].OutputValue' --output text 2>/dev/null || echo "")
if [ ! -z "$BUCKET_NAME" ]; then
    aws s3 rm s3://$BUCKET_NAME --recursive --region $REGION || true
fi

# Delete the CloudFormation stack completely
echo "📦 Deleting CloudFormation stack..."
aws cloudformation delete-stack --stack-name $STACK_NAME --region $REGION

# Wait for stack deletion
echo "⏳ Waiting for stack deletion..."
aws cloudformation wait stack-delete-complete --stack-name $STACK_NAME --region $REGION

echo "✅ True standby mode activated!"
echo "💰 Cost: $0.00/month (CloudFormation templates are free)"
echo "🚀 Redeploy with: ./scripts/deploy.sh"