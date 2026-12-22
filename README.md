# MERN Deployment on AWS with Terraform and Ansible

This project implements the graded assignment for deploying the [TravelMemory](https://github.com/UnpredictablePrashant/TravelMemory) MERN application on AWS.

## What is included

- Terraform infrastructure for a VPC with one public and one private subnet.
- Internet Gateway, NAT Gateway, public/private route tables, and security groups.
- A public EC2 web server and a private EC2 MongoDB server.
- An IAM instance role with Systems Manager permissions.
- Ansible playbooks to configure MongoDB, deploy the Node.js backend, and build/serve the React frontend.
- A generated Ansible inventory based on Terraform outputs.

## Architecture

```text
Internet
   |
Internet Gateway
   |
Public subnet: web EC2 (Nginx + React + Node/PM2)
   |
Private subnet: MongoDB EC2
   ^
NAT Gateway (private egress for package installation)
```

The database is never exposed to the internet. SSH to the web host is restricted to `admin_cidr`; MongoDB is reachable only from the web security group.

## Prerequisites

- AWS account and an IAM principal allowed to create the resources in `terraform/`.
- AWS CLI configured locally: `aws configure`.
- Terraform 1.5+.
- Ansible 2.14+ with the `community.general` collection.
- An SSH key pair. Terraform uploads only the public key to AWS; keep the private key on your local machine.
- Your public IP in CIDR form, for example `203.0.113.10/32`.

## Deploy

1. Copy the example variables and edit them:

   ```bash
   cp terraform/terraform.tfvars.example terraform/terraform.tfvars
   # Set aws_region, key_name, public_key_path, admin_cidr, and secrets.
   ```

2. Create the infrastructure:

   ```bash
   cd terraform
   terraform init
   terraform fmt -recursive
   terraform validate
   terraform plan
   terraform apply
   ```

3. Render the Ansible inventory and deploy the application:

   ```bash
   cd ..
   ./scripts/render-inventory.sh
   ansible-galaxy collection install -r ansible/requirements.yml
   ANSIBLE_CONFIG=ansible/ansible.cfg ansible-playbook ansible/site.yml
   ```

4. Open the URL printed by:

   ```bash
   terraform -chdir=terraform output -raw application_url
   ```

The first SSH connection can take a few minutes while cloud-init completes. The playbook uses the private IP of the database host from the generated inventory.

## Useful commands

```bash
terraform -chdir=terraform output
ansible-playbook ansible/site.yml --check
terraform -chdir=terraform destroy
```

Never commit `terraform/terraform.tfvars`, SSH private keys, or generated inventory containing host details. The `.gitignore` is configured for these files. The `public_key_path` may point to a local `.pub` file; the private key is used later by Ansible and must remain local.

## Assignment deliverables checklist

- [x] Terraform scripts for AWS infrastructure setup.
- [x] Ansible playbooks for configuration and MERN deployment.
- [x] Security groups, private database subnet, and SSH hardening defaults.
- [x] README documenting the implementation and deployment flow.
- [ ] Add screenshots/video of your successful AWS deployment before submission.

