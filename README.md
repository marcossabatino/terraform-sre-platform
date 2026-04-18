# terraform-sre-platform

Terraform modules to provision a complete SRE platform on AWS.

## Stack

| Layer | Technology |
|---|---|
| Compute | Amazon EKS (managed node groups + Karpenter) |
| Networking | VPC multi-AZ with private subnets and VPC Endpoints |
| Observability | Datadog Agent (APM, logs, NPM) |
| Alerting | Datadog Monitors (infra / kubernetes / application / SLO burn) |
| SLO Tracking | Datadog SLOs + error budget dashboards |
| Runbooks | AWS Systems Manager Documents (SSM) as code |
| State Backend | S3 + DynamoDB (encryption at rest, versioning, state locking) |
| CI/CD | GitHub Actions (plan on PR, apply on merge) |
| Security | IRSA, External Secrets Operator, tfsec, Checkov |

## Repository Structure

```
.
├── global/
│   ├── tfstate-backend/     # S3 bucket + DynamoDB for remote state
│   └── iam-baseline/        # Base IAM roles (coming soon)
├── modules/
│   ├── networking/          # VPC, subnets, NAT Gateway, VPC Endpoints
│   ├── eks/                 # EKS cluster, node groups, IRSA, Karpenter
│   ├── eks-addons/          # Helm-managed controllers and operators
│   ├── datadog-agent/       # Datadog Helm chart + APM + log collection
│   ├── datadog-monitors/    # Declarative alerts by domain
│   ├── datadog-slo/         # SLO definitions and error budget dashboards
│   └── runbooks/            # SSM Documents as Terraform resources
└── environments/
    ├── dev/
    ├── staging/
    └── production/
```

## Bootstrap (one-time)

The remote state backend must be provisioned before other modules.

```bash
cd global/tfstate-backend
terraform init
terraform plan -var-file="terraform.tfvars.example"
terraform apply -var-file="terraform.tfvars.example"
```

After apply, copy the outputs to the `backend` block of each environment.

## Design Decisions

- **IRSA** instead of instance profiles: least-privilege per workload, no shared credentials.
- **Karpenter** instead of Cluster Autoscaler: bin-packing aware, faster scale-out, Spot support.
- **External Secrets Operator**: zero static secrets stored in the cluster.
- **VPC Endpoints**: ECR, S3, STS traffic stays within AWS network — no NAT costs, no internet exposure.
- **Multi-window SLO burn alerts**: implements the Google SRE Book alerting model (fast burn + slow burn).

## Requirements

- Terraform >= 1.7
- AWS CLI configured with appropriate permissions
- `gh` CLI (for initial GitHub setup)
