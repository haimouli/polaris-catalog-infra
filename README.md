# Polaris Catalog Infrastructure

This Terraform configuration creates a secure AWS infrastructure for the Polaris Catalog application using ECS Fargate with an internet-facing Application Load Balancer (ALB) and optional Route53 DNS support.

## Architecture Overview

The infrastructure includes:

- **VPC**: Custom VPC with DNS resolution enabled
- **Subnets**: 
  - 3 Public subnets (for ALB and NAT Gateways)
  - 3 Private subnets (for ECS tasks)
- **ECS Fargate Cluster**: Containerized application deployment
- **Application Load Balancer (ALB)**: Internet-facing Layer 7 load balancing
- **Route53 (Optional)**: Custom domain DNS support
- **Security Groups**: Properly configured ingress/egress rules
- **VPC Endpoints**: For secure communication with AWS services
- **NAT Gateways**: For outbound internet access from private subnets

## Prerequisites

1. AWS CLI configured with appropriate credentials
2. Terraform >= 1.0 installed
3. Appropriate AWS IAM permissions

## Deployment Instructions

### 1. Clone and Navigate to Infrastructure Directory

```bash
cd polaris-catalog-infra
```

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Review and Customize Variables

Create a `terraform.tfvars` file to customize the deployment:

```hcl
# terraform.tfvars
aws_region     = "us-east-1"
environment    = "production"
project_name   = "polaris-catalog"

# VPC Configuration
vpc_cidr = "10.0.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
private_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
public_subnet_cidrs = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

# ECS Configuration
container_image = "your-ecr-repo/polaris-catalog:latest"
container_port = 8080
desired_count = 3
cpu = 512
memory = 1024

# Route53 Configuration (Optional)
route53_zone_id = ""  # Leave empty to use ALB DNS directly
subdomain_name = "polaris-catalog"
domain_name = ""  # Only needed if creating new hosted zone
```

### 4. Plan the Deployment

```bash
terraform plan
```

### 5. Deploy the Infrastructure

```bash
terraform apply
```

Type `yes` when prompted to confirm the deployment.

### 6. Access the Application

After deployment, you can access your application using:

**Option 1: Direct ALB Access (Default)**
```bash
# Get the ALB DNS name from outputs
terraform output application_url
# Access via: http://your-alb-dns-name.elb.amazonaws.com
```

**Option 2: Custom Domain (If Route53 configured)**
```bash
# Access via: http://your-subdomain.yourdomain.com
```

### 7. Verify Deployment

After deployment, you can verify the infrastructure:

```bash
# Check ECS cluster
aws ecs describe-clusters --clusters polaris-catalog-cluster --region us-east-1

# Check ECS service
aws ecs describe-services --cluster polaris-catalog-cluster --services polaris-catalog-service --region us-east-1

# Check load balancers
aws elbv2 describe-load-balancers --region us-east-1
```

## Configuration Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `aws_region` | AWS region for deployment | `us-east-1` | No |
| `environment` | Environment name | `dev` | No |
| `project_name` | Name of the project | `polaris-catalog` | No |
| `vpc_cidr` | CIDR block for VPC | `10.0.0.0/16` | No |
| `availability_zones` | AZs to use | `["us-east-1a", "us-east-1b", "us-east-1c"]` | No |
| `private_subnet_cidrs` | CIDR blocks for private subnets | `["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]` | No |
| `public_subnet_cidrs` | CIDR blocks for public subnets | `["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]` | No |
| `container_image` | Container image for ECS service | `nginx:latest` | No |
| `container_port` | Port on which container listens | `80` | No |
| `desired_count` | Desired number of ECS tasks | `2` | No |
| `cpu` | CPU units for ECS task | `256` | No |
| `memory` | Memory in MB for ECS task | `512` | No |
| `route53_zone_id` | Route53 hosted zone ID (optional) | `""` | No |
| `subdomain_name` | Subdomain for application | `"polaris-catalog"` | No |
| `domain_name` | Domain name for new hosted zone | `""` | No |

## Outputs

The Terraform configuration provides the following outputs:

- `vpc_id`: VPC ID
- `private_subnet_ids`: Private subnet IDs
- `public_subnet_ids`: Public subnet IDs
- `ecs_cluster_name`: ECS cluster name
- `ecs_cluster_arn`: ECS cluster ARN
- `ecs_service_name`: ECS service name
- `alb_dns_name`: ALB DNS name
- `alb_zone_id`: ALB zone ID
- `application_url`: Application access URL (ALB DNS or custom domain)
- `route53_configured`: Whether Route53 custom domain is configured
- `security_group_ecs_id`: ECS security group ID
- `security_group_alb_id`: ALB security group ID

## Security Features

1. **Private Subnets**: ECS tasks are deployed in private subnets for security
2. **Internet-facing ALB**: ALB in public subnets provides controlled internet access
3. **Security Groups**: Restrictive security groups with minimal required access
4. **VPC Endpoints**: Secure communication with AWS services without internet routing
5. **NAT Gateways**: Controlled outbound internet access for private subnets

## Network Flow

```
Internet → Route53 (Optional) → ALB (Public) → ECS Tasks (Private)
```

1. External traffic optionally resolves through Route53 custom domain
2. Traffic reaches the internet-facing Application Load Balancer in public subnets
3. ALB distributes traffic to ECS Fargate tasks in private subnets
4. ECS tasks communicate with AWS services via VPC endpoints

## Route53 Configuration

### Using ALB DNS Directly (Default)
No additional configuration needed. Access your application using the ALB DNS name provided in outputs.

### Setting Up Custom Domain
1. **Have an existing Route53 hosted zone** or create one for your domain
2. **Get your hosted zone ID** from Route53 console
3. **Update terraform.tfvars**:
   ```hcl
   route53_zone_id = "Z1234567890ABC"  # Your hosted zone ID
   subdomain_name = "polaris"          # Creates polaris.yourdomain.com
   ```
4. **Run terraform apply** to create the DNS record
5. **Access via custom domain**: `http://polaris.yourdomain.com`

## Monitoring and Logging

- **CloudWatch Logs**: ECS task logs are sent to CloudWatch
- **Container Insights**: Enabled for detailed ECS metrics
- **Load Balancer Metrics**: Available in CloudWatch

## Scaling

- **ECS Service**: Adjust `desired_count` variable
- **Task Resources**: Modify `cpu` and `memory` variables
- **Auto Scaling**: Can be added with additional Terraform resources

## Cleanup

To destroy the infrastructure:

```bash
terraform destroy
```

Type `yes` when prompted to confirm the destruction.

## Cost Optimization

1. **Fargate Spot**: The configuration uses Fargate Spot capacity for cost savings
2. **NAT Gateways**: Consider using NAT instances for lower cost in development environments
3. **VPC Endpoints**: Reduce NAT Gateway usage and associated costs

## Troubleshooting

### Common Issues

1. **ECS Tasks Not Starting**: Check security group rules and VPC endpoints
2. **Load Balancer Health Checks Failing**: Verify container port and health check path
3. **Tasks Can't Pull Images**: Ensure VPC endpoints for ECR are properly configured
4. **Custom Domain Not Working**: Verify Route53 hosted zone ID and DNS propagation
5. **ALB Not Accessible**: Check ALB security group allows HTTP/HTTPS from internet (0.0.0.0/0)

### Useful Commands

```bash
# Check ECS service events
aws ecs describe-services --cluster polaris-catalog-cluster --services polaris-catalog-service --query 'services[0].events' --region us-east-1

# Check task definition
aws ecs describe-task-definition --task-definition polaris-catalog-task --region us-east-1

# Check running tasks
aws ecs list-tasks --cluster polaris-catalog-cluster --service-name polaris-catalog-service --region us-east-1

# Test ALB connectivity
curl -I http://your-alb-dns-name.elb.amazonaws.com

# Check ALB target health
aws elbv2 describe-target-health --target-group-arn your-target-group-arn --region us-east-1
```

## Support

For issues and questions:
1. Check AWS CloudWatch logs for application errors
2. Review ECS service events for deployment issues
3. Verify security group and network ACL configurations