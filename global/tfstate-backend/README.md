# global/tfstate-backend

Provisions the S3 bucket and DynamoDB table used as Terraform remote state backend for all platform modules.

This is a **bootstrap** component: it is provisioned once with a local state file, and all subsequent modules point their `backend` block to the bucket it creates.

## Resources

| Resource | Purpose |
|---|---|
| `aws_s3_bucket` | Stores `.tfstate` files, one key per environment/module |
| `aws_s3_bucket_versioning` | Enables full version history for state files |
| `aws_s3_bucket_server_side_encryption_configuration` | AES-256 by default, KMS if `kms_key_arn` is set |
| `aws_s3_bucket_public_access_block` | Blocks all public access |
| `aws_s3_bucket_lifecycle_configuration` | Expires non-current versions after N days |
| `aws_s3_bucket_policy` | Enforces TLS-only access (denies HTTP) |
| `aws_dynamodb_table` | State locking — prevents concurrent applies |

## Usage

```bash
cd global/tfstate-backend

cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

terraform init
terraform plan
terraform apply
```

After apply, use the `backend_config` output to configure remote state in other modules:

```bash
terraform output -raw backend_config
```

## Security Controls

- **TLS-only**: bucket policy denies any request where `aws:SecureTransport = false`
- **Public access blocked**: all four `block_public_*` flags enabled
- **Encryption at rest**: AES-256 (default) or customer-managed KMS
- **Versioning**: every state change is preserved and recoverable
- **DynamoDB PITR**: point-in-time recovery enabled on the lock table
- **`prevent_destroy`**: lifecycle guard on both resources to avoid accidental deletion

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `aws_region` | `string` | `us-east-1` | AWS region |
| `bucket_name` | `string` | — | Unique S3 bucket name |
| `dynamodb_table_name` | `string` | `sre-platform-tfstate-lock` | DynamoDB table name |
| `kms_key_arn` | `string` | `""` | Optional KMS key ARN |
| `noncurrent_version_retention_days` | `number` | `90` | Days to keep old state versions |

## Outputs

| Name | Description |
|---|---|
| `bucket_name` | S3 bucket name |
| `bucket_arn` | S3 bucket ARN |
| `dynamodb_table_name` | DynamoDB table name |
| `dynamodb_table_arn` | DynamoDB table ARN |
| `backend_config` | Ready-to-paste `backend` block |
