# Apache Polaris API Guide

## ✅ Working Services

### 1. **nginx** (Port 80)
- **URL**: `http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com`
- **Status**: ✅ Working
- **Purpose**: Web server for basic HTTP serving

### 2. **Apache Polaris REST API** (Port 8080)
- **URL**: `http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com:8080`
- **Status**: ✅ Working
- **Purpose**: Apache Iceberg REST Catalog API
- **Authentication**: OAuth2 Bearer Token

## 🔐 Authentication

Apache Polaris uses OAuth2 token-based authentication. You need to obtain a token before making API calls.

### Get OAuth Token

**PowerShell:**
```powershell
$body = "grant_type=client_credentials&client_id=root&client_secret=polaris123&scope=PRINCIPAL_ROLE:ALL"
$response = Invoke-RestMethod -Uri "http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com:8080/api/catalog/v1/oauth/tokens" -Method Post -Body $body -ContentType "application/x-www-form-urlencoded"
$token = $response.access_token
```

**curl:**
```bash
curl -X POST "http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com:8080/api/catalog/v1/oauth/tokens" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=client_credentials&client_id=root&client_secret=polaris123&scope=PRINCIPAL_ROLE:ALL"
```

### Credentials
- **Client ID**: `root`
- **Client Secret**: `polaris123`
- **Scope**: `PRINCIPAL_ROLE:ALL`

## 📚 API Endpoints

### Management API

Base URL: `http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com:8080/api/management/v1`

#### List All Catalogs
```powershell
$headers = @{"Authorization" = "Bearer $token"}
Invoke-RestMethod -Uri "http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com:8080/api/management/v1/catalogs" -Method Get -Headers $headers
```

#### List All Principals
```powershell
$headers = @{"Authorization" = "Bearer $token"}
Invoke-RestMethod -Uri "http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com:8080/api/management/v1/principals" -Method Get -Headers $headers
```

#### Create a New Catalog
```powershell
$headers = @{"Authorization" = "Bearer $token"; "Content-Type" = "application/json"}
$catalogBody = @{
    name = "my-catalog"
    type = "INTERNAL"
    properties = @{
        "default-base-location" = "s3://my-bucket/warehouse/"
    }
    storageConfigInfo = @{
        storageType = "S3"
        allowedLocations = @("s3://my-bucket/warehouse/")
    }
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com:8080/api/management/v1/catalogs" -Method Post -Headers $headers -Body $catalogBody
```

### Catalog API

Base URL: `http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com:8080/api/catalog/v1`

#### Get Catalog Configuration
```powershell
$headers = @{"Authorization" = "Bearer $token"}
Invoke-RestMethod -Uri "http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com:8080/api/catalog/v1/config" -Method Get -Headers $headers
```

## 🔗 Path-Based Routing

The following paths are also configured (on port 80):

- `/api/*` → Routes to Polaris (port 8080)
- `/management/*` → Routes to Polaris (port 8080)  
- `/v1/*` → Routes to Polaris (port 8080)

**Example:**
```
http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com/api/management/v1/catalogs
```

## 📖 Common Use Cases

### 1. Create a Catalog
```powershell
# Get token
$tokenBody = "grant_type=client_credentials&client_id=root&client_secret=polaris123&scope=PRINCIPAL_ROLE:ALL"
$tokenResponse = Invoke-RestMethod -Uri "http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com:8080/api/catalog/v1/oauth/tokens" -Method Post -Body $tokenBody -ContentType "application/x-www-form-urlencoded"
$token = $tokenResponse.access_token

# Create catalog
$headers = @{"Authorization" = "Bearer $token"; "Content-Type" = "application/json"}
$catalogBody = @{
    name = "production-catalog"
    type = "INTERNAL"
    properties = @{
        "default-base-location" = "s3://my-data-lake/warehouse/"
    }
    storageConfigInfo = @{
        storageType = "S3"
        allowedLocations = @("s3://my-data-lake/warehouse/")
    }
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com:8080/api/management/v1/catalogs" -Method Post -Headers $headers -Body $catalogBody
```

### 2. List All Namespaces in a Catalog
```powershell
$headers = @{"Authorization" = "Bearer $token"}
Invoke-RestMethod -Uri "http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com:8080/api/catalog/v1/{catalogName}/namespaces" -Method Get -Headers $headers
```

### 3. Create a Table
```powershell
$headers = @{"Authorization" = "Bearer $token"; "Content-Type" = "application/json"}
$tableBody = @{
    name = "my_table"
    location = "s3://my-bucket/warehouse/namespace/my_table"
    schema = @{
        type = "struct"
        fields = @(
            @{id = 1; name = "id"; required = $true; type = "long"}
            @{id = 2; name = "data"; required = $false; type = "string"}
        )
    }
    "partition-spec" = @()
} | ConvertTo-Json -Depth 10

Invoke-RestMethod -Uri "http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com:8080/api/catalog/v1/{catalogName}/namespaces/{namespace}/tables" -Method Post -Headers $headers -Body $tableBody
```

## 🎯 Integration with Apache Spark

Configure Apache Spark to use Polaris as the Iceberg catalog:

```scala
spark.conf.set("spark.sql.catalog.polaris", "org.apache.iceberg.spark.SparkCatalog")
spark.conf.set("spark.sql.catalog.polaris.catalog-impl", "org.apache.iceberg.rest.RESTCatalog")
spark.conf.set("spark.sql.catalog.polaris.uri", "http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com:8080/api/catalog/v1")
spark.conf.set("spark.sql.catalog.polaris.credential", "root:polaris123")
spark.conf.set("spark.sql.catalog.polaris.scope", "PRINCIPAL_ROLE:ALL")
spark.conf.set("spark.sql.catalog.polaris.oauth2-server-uri", "http://polaris-catalog-alb-1937129100.us-east-1.elb.amazonaws.com:8080/api/catalog/v1/oauth/tokens")
```

## 🔧 Troubleshooting

### Issue: 401 Unauthorized
- **Cause**: Missing or expired token
- **Solution**: Obtain a new OAuth2 token using the authentication endpoint

### Issue: 404 Not Found
- **Cause**: Incorrect endpoint path
- **Solution**: Ensure you're using the correct API paths:
  - Management API: `/api/management/v1/*`
  - Catalog API: `/api/catalog/v1/*`

### Issue: 415 Unsupported Media Type
- **Cause**: Incorrect Content-Type header for OAuth token request
- **Solution**: Use `Content-Type: application/x-www-form-urlencoded` for token requests

## 📊 Architecture

```
Internet
    ↓
Application Load Balancer (ALB)
    ├── Port 80  → nginx
    ├── Port 8080 → Apache Polaris (ECS Fargate)
    └── Port 9090 → (Reserved for future use)
    
ECS Fargate Cluster (Private Subnets)
    ├── nginx (2 tasks)
    └── Apache Polaris (2 tasks)
```

## 🔒 Security Notes

1. **Change Default Password**: The default password `polaris123` should be changed in production
2. **Use HTTPS**: Configure SSL/TLS certificates for production deployments
3. **Network Security**: Services run in private subnets with security group restrictions
4. **Token Expiry**: OAuth tokens expire - implement token refresh logic in your applications

## 📝 Next Steps

1. ✅ Polaris REST API is working
2. Create your first catalog
3. Configure Spark/Trino to connect to Polaris
4. Start managing your Iceberg tables!

For more information, visit the [Apache Polaris documentation](https://github.com/apache/polaris).
