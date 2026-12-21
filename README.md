# Terraform AWS EKS Multi-Environment Platform

Production-style, modular **Infrastructure as Code (IaC)** repository for provisioning a multi-AZ AWS platform (`VPC` + `EKS` + `RDS`) across `dev` and `prod` environments with **S3 + DynamoDB remote state locking**, **IAM Roles for Service Accounts (IRSA)**, **FinOps cost controls**, and automated **GitHub Actions + Trivy** security validation.

## Architecture Overview

```mermaid
flowchart TB
    GHA["GitHub Actions CI (fmt, validate, Trivy IaC Scan)"] --> TF["Terraform Modules"]
    TF --> State["S3 Remote State + DynamoDB Lock"]
    TF --> VPC["VPC Module (Multi-AZ Public & Private Subnets, IGW, NAT)"]
    VPC --> EKS["EKS Module (Control Plane, OIDC/IRSA, On-Demand + Spot Node Groups)"]
    VPC --> RDS["RDS Module (Encrypted PostgreSQL in Private Subnets)"]
```

## Repository Structure

```text
.
├── .github/workflows/
│   └── terraform-ci.yml      # Automated fmt, validate, and Trivy IaC scan
├── bootstrap/
│   └── main.tf               # S3 bucket + DynamoDB table for remote state
├── environments/
│   ├── dev/                  # Cost-optimized (single NAT, Spot nodes)
│   └── prod/                 # High-availability (multi-AZ NAT, Multi-AZ RDS)
└── modules/
    ├── vpc/                  # VPC, subnets, IGW, NAT gateways, route tables, flow logs
    ├── eks/                  # EKS cluster, KMS secret encryption, OIDC, node groups
    └── rds/                  # Private PostgreSQL RDS, SG, parameter group
```

## Key Engineering Highlights

* **Environment Isolation & Cost Optimization (FinOps)**:
  * `dev` uses a single NAT Gateway (`single_nat_gateway = true`) and `SPOT` EKS worker nodes to reduce non-prod cloud spend.
  * `prod` uses per-AZ NAT Gateways (`single_nat_gateway = false`), Multi-AZ RDS, and `ON_DEMAND` + `SPOT` mixed node groups.
* **Security & Compliance**:
  * Remote state encrypted at rest in S3 with public access blocked and DynamoDB state locking.
  * EKS Kubernetes Secrets encrypted with a dedicated customer-managed KMS key.
  * OIDC provider enabled on EKS for least-privilege IAM Roles for Service Accounts (IRSA).
  * RDS deployed strictly in private subnets with ingress restricted to the EKS node security group.
  * Automated **Trivy** IaC misconfiguration scanning in GitHub Actions on every pull request.

## Quick Start

### 1. Bootstrap Remote State (One-Time)
```bash
cd bootstrap
terraform init
terraform apply -var="state_bucket_name=<unique-tf-state-bucket>"
```

### 2. Deploy an Environment (`dev` or `prod`)
```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
# Update backend.tf with your state bucket name
terraform init
terraform plan
terraform apply
```

### 3. Configure `kubectl`
```bash
aws eks update-kubeconfig --region ap-south-1 --name $(terraform output -raw cluster_name)
```
