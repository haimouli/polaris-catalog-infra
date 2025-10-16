# S3 Buckets Summary

## Overview
Created 3 S3 buckets for the Polaris Catalog infrastructure:

## Buckets

### 1. Iceberg Warehouse Bucket
**Name:** `polaris-catalog-iceberg-warehouse-dev`  
**ARN:** `arn:aws:s3:::polaris-catalog-iceberg-warehouse-dev`  
**Purpose:** Main storage for Iceberg table data  
**Features:**
- ✅ Versioning enabled
- ✅ Server-side encryption (AES256)
- ✅ Public access blocked (via org-level SCP)

### 2. Staging Bucket
**Name:** `polaris-catalog-staging-dev`  
**ARN:** `arn:aws:s3:::polaris-catalog-staging-dev`  
**Purpose:** Temporary data and staging operations  
**Features:**
- ✅ Versioning enabled
- ✅ Server-side encryption (AES256)
- ✅ Public access blocked (via org-level SCP)
- ✅ Lifecycle policy:
  - Objects expire after 30 days
  - Old versions expire after 7 days

### 3. Logs Bucket
**Name:** `polaris-catalog-logs-dev`  
**ARN:** `arn:aws:s3:::polaris-catalog-logs-dev`  
**Purpose:** Application logs and metadata  
**Features:**
- ✅ Versioning enabled
- ✅ Server-side encryption (AES256)
- ✅ Public access blocked (via org-level SCP)
- ✅ Lifecycle policy:
  - Transition to STANDARD_IA after 90 days
  - Transition to GLACIER after 180 days
  - Delete after 365 days

## IAM Permissions

### S3 Access Policy
**Policy Name:** `polaris-catalog-s3-access-policy`  
**Attached to:** `polaris-catalog-ecs-task-role`

**Permissions:**
- `s3:GetObject`
- `s3:PutObject`
- `s3:DeleteObject`
- `s3:ListBucket`
- `s3:GetBucketLocation`
- `s3:ListBucketMultipartUploads`
- `s3:AbortMultipartUpload`
- `s3:ListMultipartUploadParts`

**Applies to:** All three buckets (warehouse, staging, logs)

## ECS Task Access

Both the Polaris service and UI service have access to these buckets through the `polaris-catalog-ecs-task-role`.

## Usage Examples

### AWS CLI
```bash
# List objects in warehouse bucket
aws s3 ls s3://polaris-catalog-iceberg-warehouse-dev/

# Copy data to staging
aws s3 cp mydata.parquet s3://polaris-catalog-staging-dev/

# View logs
aws s3 ls s3://polaris-catalog-logs-dev/
```

### Python (boto3)
```python
import boto3

s3 = boto3.client('s3')

# Upload to warehouse
s3.upload_file('local_file.parquet', 
               'polaris-catalog-iceberg-warehouse-dev', 
               'data/namespace/table/data.parquet')

# List staging files
response = s3.list_objects_v2(
    Bucket='polaris-catalog-staging-dev',
    Prefix='temp/'
)
```

### PyIceberg Configuration
```python
from pyiceberg.catalog.rest import RestCatalog

catalog = RestCatalog(
    name="polaris",
    uri="http://polaris-catalog-alb-544344372.us-east-1.elb.amazonaws.com:8181/api/catalog",
    credential="135d1646ca76eeb0:94d4858e30ab740d495aa69550da9793",
    warehouse="s3://polaris-catalog-iceberg-warehouse-dev/",
    scope="PRINCIPAL_ROLE:ALL"
)
```

## Next Steps

1. **Configure Polaris** to use the warehouse bucket as default storage
2. **Update polaris-catalog-v1** project environment to use these S3 buckets
3. **Test table creation** with S3 storage backend
4. **Set up monitoring** for bucket usage and costs

## Cost Optimization

- **Staging bucket** automatically cleans up old data (30-day expiration)
- **Logs bucket** transitions to cheaper storage classes over time
- **Warehouse bucket** uses standard storage for frequent access
- All buckets use AES256 encryption at no additional cost

## Security Notes

- Public access is blocked via organization-level Service Control Policy (SCP)
- All data is encrypted at rest
- Access is restricted to ECS task roles only
- Versioning enabled for data recovery

## Terraform State

All resources are managed by Terraform in:
- **Project:** `polaris-catalog-infra`
- **State file:** `terraform.tfstate`
- **Configuration:** `s3.tf`
