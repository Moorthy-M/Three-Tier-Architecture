# 🏗️ Three-Tier Architecture on AWS (Learning Project)

This project demonstrates a basic **three-tier architecture** on AWS using:

- EC2 instances (Application Layer)
- Application Load Balancer (Web Layer)
- Amazon RDS (Database Layer)
- Bastion Host for secure SSH access

All infrastructure was provisioned using **Terraform**.

> ⚠️ This project was created for learning and experimentation purposes.  
> It does not fully implement production-grade security practices (e.g., DB credential management).

---

# 🎯 Learning Objective

The goal of this project was to:

- Understand VPC networking concepts
- Deploy EC2 instances in private subnets
- Configure an Application Load Balancer
- Connect EC2 instances to RDS
- Use a Bastion host for secure SSH access
- Implement basic Auto Scaling
- Provision everything using Terraform

---

# 🏛️ Architecture Overview

```
Internet
   │
   ▼
Application Load Balancer (Public Subnet)
   │
   ▼
EC2 Instances (Private Subnet)
   │
   ▼
Amazon RDS (Private Subnet)
```

## Key Components

### 🌐 Application Load Balancer
- Deployed in public subnets
- Distributes traffic across EC2 instances
- Performs health checks

### 🖥️ EC2 Instances (Application Layer)
- Hosted in private subnets
- Serve application traffic
- Registered behind ALB target group

### 🗄️ Amazon RDS (Database Layer)
- Deployed in private subnet
- Connected only to EC2 security group
- Used for backend data storage

### 🔐 Bastion Host
- Deployed in public subnet
- Used to SSH into private EC2 instances
- Controlled via security group rules

---

# 🌐 Networking Design

- VPC with public and private subnets
- Internet Gateway attached to VPC
- Public subnets:
  - ALB
  - Bastion Host
- Private subnets:
  - EC2 instances
  - RDS
- Security Groups:
  - ALB allows HTTP from internet
  - EC2 allows traffic only from ALB
  - RDS allows traffic only from EC2
  - Bastion allows SSH from trusted IP

---

# 🔐 SSH Access via Bastion Host

To access private EC2 instances:

1. SSH into Bastion Host
2. From Bastion, SSH into private EC2 instance

Example:

```bash
ssh ec2-user@<bastion-public-ip>
ssh ec2-user@<private-ec2-ip>
```

This ensures private instances are not directly exposed to the internet.

---

# 📈 Scaling

- EC2 instances are configured behind an Auto Scaling Group
- Load Balancer distributes traffic evenly
- Health checks ensure unhealthy instances are replaced

This setup helps understand basic horizontal scaling concepts.

---

# 🧱 Infrastructure as Code

All resources are provisioned using:

- Terraform
- Remote state (if configured)
- Modular structure (if used)

Basic Terraform flow:

```bash
terraform init
terraform plan
terraform apply
```

---

# ⚠️ Limitations (Learning Context)

- Database credentials may not follow production best practices
- No CI/CD integration
- No advanced monitoring or alerting
- No centralized secrets management

This project focuses on understanding infrastructure setup rather than production hardening.

---

# 📚 Key Concepts Practiced

- VPC and subnet design
- Security groups
- Internet Gateway and routing
- Bastion host architecture
- ALB target groups
- EC2 Auto Scaling
- RDS connectivity
- Terraform provisioning

---

# 🚀 Future Improvements

- Use AWS Secrets Manager for DB credentials
- Add CI/CD pipeline
- Add monitoring and logging
- Implement HTTPS with ACM
- Move toward container-based deployment (ECS)

---

# 🧠 What I Learned

- How traffic flows in a three-tier architecture
- How to isolate database and application layers
- How Bastion hosts secure SSH access
- How scaling works with ALB and Auto Scaling Groups
- How Terraform provisions infrastructure consistently

---

This project represents foundational AWS infrastructure learning and hands-on experimentation with core cloud architecture concepts.