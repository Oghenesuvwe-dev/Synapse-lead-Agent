# Synapse Deployment Guide

## Prerequisites
- AWS CLI configured
- SAM CLI installed
- Appropriate AWS permissions

## Fresh Deployment

```bash
# 1. Clone repository
git clone <repo-url>
cd synapse-project

# 2. Deploy infrastructure
cd infra
sam build -t monolith-template.yaml
sam deploy --stack-name synapse-monolith --capabilities CAPABILITY_IAM

# 3. Create secrets
aws secretsmanager create-secret \
  --name "Synapse/SuiteCRM" \
  --secret-string '{
    "url": "http://synapse.suiteondemand.com",
    "client_id": "a0ed866a-ec33-5f46-5a13-68e974d1f5ba",
    "client_secret": "hackathon"
  }'

# 4. Update environment variables in template if needed
# Edit monolith-template.yaml:
# - SES_FROM_EMAIL
# - SES_TO_EMAIL  
# - SLACK_WEBHOOK_URL

# 5. Test deployment
curl -X POST <API_GATEWAY_URL>/webhook \
  -H "Content-Type: application/json" \
  -d '{"text":"Test lead from TechCorp"}'
```

## Cost Management

### Enter Zero-Cost Standby
```bash
./scripts/standby-mode.sh
```
- Deletes all AWS resources
- Cost: $0.00/month
- Preserves CloudFormation templates

### Redeploy from Standby
```bash
./scripts/deploy.sh
```
- Recreates all resources (~3 minutes)
- Requires secrets recreation (see step 3 above)

## Troubleshooting

### Common Issues
1. **Secrets not found**: Recreate with step 3 above
2. **Permission denied**: Check AWS CLI permissions
3. **Stack exists**: Use different stack name or delete existing

### Cleanup
```bash
# Complete cleanup
aws cloudformation delete-stack --stack-name synapse-monolith
aws secretsmanager delete-secret --secret-id "Synapse/SuiteCRM" --force-delete-without-recovery
```