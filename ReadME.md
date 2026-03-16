# DevOps Engineer Technical Assessment

## Project Overview

A "Hello World" web application deployed on AWS using Terraform. The application runs Nginx on EC2 instances in private subnets, accessible via an Application Load Balancer in public subnets.

---

## Architecture Diagram

```
                        Internet
                           │
                           │ HTTP (port 80)
                           ▼
                   ┌───────────────┐
                   │  AWS Cloud    │  ap-south-1
                   │               │
                   │  ┌─────────────────────────────────────┐
                   │  │  VPC — 10.0.0.0/16                  │
                   │  │                                     │
                   │  │  ┌──────────── Public Subnets ────────────────┐
                   │  │  │  10.0.1.0/24 (1a)  10.0.2.0/24 (1b)       │
                   │  │  │                                            │
                   │  │  │  [IGW]   [NAT GW + EIP]   [ALB :80]       │
                   │  │  └────────────────────────────────────────────┘
                   │  │                    │
                   │  │  ┌──────────── Private Subnets ───────────────┐
                   │  │  │  10.0.3.0/24 (1a)  10.0.4.0/24 (1b)       │
                   │  │  │                                            │
                   │  │  │  [EC2 nginx-1]         [EC2 nginx-2]       │
                   │  │  └────────────────────────────────────────────┘
                   │  └─────────────────────────────────────┘
                   └───────────────┘
```

---

## AWS Resources Created

| Resource    |      Name |
|---|----------|
| VPC | DevOps-vpc | Main network |
| Public Subnet 1 | DevOps-public-subnet-1 |
| Public Subnet 2 | DevOps-public-subnet-2 |
| Private Subnet 1 | DevOps-private-subnet-1 |
| Private Subnet 2 | DevOps-private-subnet-2 |
| Internet Gateway | DevOps-IGW |
| Elastic IP | DevOps-EIP |
| NAT Gateway | DevOps-NGW |
| Route Table (Public) | DevOps-MRT |
| Route Table (Private) | DevOps-CRT |
| Security Group (ALB) | DevOps-alb-sg |
| Security Group (EC2) | DevOps-ec2-sg |
| EC2 Instance 1 | DevOps-nginx-1 |
| EC2 Instance 2 | DevOps-nginx-2 |
| Application Load Balancer | DevOps-ALB |
| Target Group | DevOps-TG |
| ALB Listener | Port 80 → forward to target group |

**Total: 17 resources**

---

## Security Group Configuration

### ALB Security Group (`DevOps-alb-sg`)

| Direction | Protocol | Port | Source | Purpose |
|---|---|---|---|---|
| Inbound | TCP | 80 | 0.0.0.0/0 | Allow HTTP from internet |
| Outbound | All | All | 0.0.0.0/0 | Allow all outbound |

### EC2 Security Group (`DevOps-ec2-sg`)

| Direction | Protocol | Port | Source | Purpose |
|---|---|---|---|---|
| Inbound | TCP | 80 | DevOps-alb-sg | Allow HTTP from ALB only |
| Outbound | All | All | 0.0.0.0/0 | Allow all outbound (for yum/updates) |

> EC2 instances have no direct internet access — only accessible via ALB.

---

## Deployment Steps

### Prerequisites

- Terraform installed (v1.0+)
- AWS account with IAM user having appropriate permissions
- AWS Access Key and Secret Key

### Step 1 — Clone the repository

```bash
git https://github.com/harshalsabale1/devops-assignment.git
cd Assignment-DevOps
```

### Step 2 — Configure credentials

Edit `terraform.tfvars` and add your AWS credentials:

```hcl
aws_access_key = "YOUR_ACCESS_KEY"
aws_secret_key = "YOUR_SECRET_KEY"
```

### Step 3 — Initialize Terraform

```bash
terraform init
```

### Step 4 — Review the plan

```bash
terraform plan
```

### Step 5 — Deploy infrastructure

```bash
terraform apply
```

Type `yes` when prompted.

### Step 6 — Access the application

After apply completes, copy the ALB DNS from the output:

```
Outputs:
alb_dns = "http://DevOps-alb-xxxx.ap-south-1.elb.amazonaws.com"
```

Open the URL in your browser. Wait 2-3 minutes for EC2 instances to complete Nginx setup.

### Step 7 — Destroy (to avoid AWS charges)

```bash
terraform destroy
```

---



---

## Project Structure

```
Assignment-DevOps/
├── provider.tf       # AWS provider and Terraform config
├── variables.tf      # Variable declarations
├── terraform.tfvars  # Variable values
├── main.tf           # All AWS resources
├── outputs.tf        # Output values (ALB DNS)
├── userdata.sh       # EC2 bootstrap script
└── README.md         # This file
```

---

## Working Application

**Load Balancer URL:**
```
http://DevOps-alb-761208786.ap-south-1.elb.amazonaws.com
```
