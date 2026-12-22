# Terraform AWS EKS Platform

Minimal single-root **Terraform** project defining an AWS **VPC** (public/private subnets, IGW, NAT Gateway) and a private **Amazon EKS** cluster (`1.36`) with one private managed node group.

## Architecture

```text
Root Stack (main.tf)
  ├── modules/vpc -> Multi-AZ VPC, 2 public subnets (IGW + NAT), 2 private subnets (EKS nodes)
  └── modules/eks -> Private-only EKS endpoint (1.36, KMS secret encryption) + 1 private ON_DEMAND node group
```

## Status (Tested vs. Untested)

* **Local syntax & static security checks (passed):** `terraform fmt -check -recursive`, `terraform init -backend=false`, `terraform validate`, and `trivy config --severity CRITICAL,HIGH --exit-code 1 .` (0 findings, no `.trivyignore` or blanket suppressions).
* **Live AWS `plan` / `apply` (NOT run):** `terraform fmt`, `init -backend=false`, `validate`, and `trivy config` only check HCL formatting, provider schema validity, and static misconfigurations—they do **not** call AWS APIs or prove live provisioning. No AWS credentials were used and no cloud resources were planned or created.
* **EKS Version & Region Note:** Defaults to Kubernetes `1.36` in `ap-south-1` (Mumbai). Standard EKS `1.36` support is documented for general AWS regions (unverified via live AWS CLI here); confirm availability in your chosen target region before running `plan`/`apply`.
* **Private Endpoint Access Limitation:** `modules/eks/main.tf` sets `endpoint_private_access = true` and `endpoint_public_access = false` to avoid exposing the Kubernetes API to the public internet. As a result, `kubectl` and external CI runners cannot reach the API server directly over the internet and must connect from inside the VPC (e.g., VPN, Direct Connect, or a VPC-internal runner/bastion).
* **Remote State Extension (`backend.tf`):** Commented `backend "s3"` shows Terraform `>= 1.10` native S3 lockfiles (`use_lockfile = true`, `encrypt = true`) without provisioning an S3 bucket.

## Prerequisites

* Terraform `>= 1.10.0`
* Trivy `>= 0.50`
* AWS credentials (only if running `plan`/`apply` against an AWS account)

## Safe Local Verification (No AWS Calls)

```bash
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
trivy config --severity CRITICAL,HIGH --exit-code 1 .
```

## Troubleshooting

* **`Error: Backend initialization required`:** Use `terraform init -backend=false` for offline syntax validation, or uncomment `backend "s3"` in `backend.tf` with an existing S3 bucket before `terraform init`.
* **Cannot connect to EKS API with `kubectl`:** Expected when `endpoint_public_access = false`; connect from inside the VPC before running `aws eks update-kubeconfig`.
