# AWS Capstone: Infrastructure as Code with Terraform

A three-tier AWS environment (network, web, database) built entirely with Terraform and deployed through a GitHub Actions pipeline with a manual approval gate.

## Architecture

```mermaid
flowchart TB
    User([Internet user]) --> ALB

    subgraph VPC["VPC 10.0.0.0/16"]
        subgraph Public["Public subnets (2 AZs)"]
            ALB[Application Load Balancer]
            EC2[EC2: Ubuntu + nginx]
        end
        subgraph Private["Private subnets (2 AZs)"]
            RDS[(RDS MySQL)]
        end
    end

    ALB -->|port 80, from ALB only| EC2
    EC2 -->|port 3306, from web SG only| RDS
    RDS -.-> SM[Secrets Manager: DB password]
```

## What it creates

| Layer | Resources |
|---|---|
| Network | VPC, 2 public and 2 private subnets across 2 AZs, internet gateway, route tables |
| Web | Application Load Balancer, target group with health check, EC2 running nginx |
| Database | RDS MySQL in private subnets, password generated and stored in Secrets Manager |
| Security | Security groups that chain: internet to ALB to EC2 to RDS, nothing else |

## Tech used

Terraform, AWS (VPC, EC2, ALB, RDS, S3, Secrets Manager, IAM), GitHub Actions

## Key design decisions

- **Remote state** in S3 with state locking, so the pipeline and my laptop share one source of truth.
- **No passwords in code.** RDS uses `manage_master_user_password`, so AWS generates the password and keeps it in Secrets Manager.
- **Least exposure.** The web server only accepts traffic from the load balancer, and the database only accepts traffic from the web server. The database has no public access.
- **Registry module** (`terraform-aws-modules/vpc/aws`) with a pinned version for the network.
- **No NAT Gateway**, to avoid its hourly cost in a learning environment.

## CI/CD pipeline

```
Pull request  →  fmt check → init → validate → plan   (nothing is applied)
Merge to main →  plan → manual approval → apply
```

- Every PR shows exactly what would change before merge.
- Apply runs only on `main`, and only after a required reviewer approves it in the GitHub `dev` environment.
- AWS credentials are stored in GitHub Secrets, never in the code.

## Project structure

```
envs/
└── dev/
    ├── terraform.tf    # versions and S3 backend
    ├── provider.tf
    ├── variables.tf
    ├── main.tf         # locals and VPC module
    ├── web.tf          # security group, EC2
    ├── alb.tf          # load balancer
    ├── rds.tf          # database
    ├── outputs.tf
    └── install_nginx.sh
```

## How to run it

```bash
cd envs/dev
terraform init
terraform plan
terraform apply
terraform destroy   # when finished, the ALB and RDS cost money while running
```

Requires an existing S3 bucket for state (update the bucket name in `terraform.tf`) and AWS credentials.

## What I learned

- <one or two sentences in your own words, e.g. how state and remote backends work>
- <e.g. why plan runs on PRs and apply needs an approval>
- <e.g. a problem you hit and how you fixed it>

## What I would improve next

- Replace stored access keys with GitHub OIDC
- Add `tfsec` or `checkov` security scanning to the pipeline
- Add HTTPS with ACM and a custom domain
- Auto Scaling Group instead of a single instance
- Separate `prod` environment with its own state