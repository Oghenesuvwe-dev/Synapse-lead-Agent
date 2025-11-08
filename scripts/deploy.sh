#!/bin/bash

# Synapse AWS Resources - Quick Deploy
# Redeploys from standby mode in ~3 minutes

set -e

STACK_NAME="synapse-monolith"
REGION="us-east-1"

echo "🚀 Deploying Synapse from standby mode..."

# Build and deploy using SAM
cd infra
sam build -t monolith-template.yaml
sam deploy --stack-name $STACK_NAME --region $REGION --capabilities CAPABILITY_IAM --no-confirm-changeset

echo "✅ Synapse deployed and ready!"
echo "🌐 API URL: $(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`WebhookApiUrl`].OutputValue' --output text)"
echo "🔑 Next: Create secrets with 'aws secretsmanager create-secret --name Synapse/SuiteCRM --secret-string {...}'"