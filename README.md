# MERN Deployment on AWS with Terraform and Ansible

This repository contains my implementation of the graded assignment for deploying the [TravelMemory](https://github.com/UnpredictablePrashant/TravelMemory) MERN application on AWS.

The detailed deployment report is available in [DEPLOYMENT.md](DEPLOYMENT.md).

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
   # Set aws_region, availability_zone, key_name, public_key_path,
   # admin_cidr, db_username, and db_password.
   ```

2. Create the infrastructure:

   ```bash
   terraform -chdir=terraform init
   terraform -chdir=terraform fmt -recursive
   terraform -chdir=terraform validate
   terraform -chdir=terraform plan
   terraform -chdir=terraform apply
   ```

3. Render the Ansible inventory and deploy the application:

   ```bash
   export TRAVEL_MEMORY_SSH_KEY="/absolute/path/to/private-key.pem"
   chmod 400 "$TRAVEL_MEMORY_SSH_KEY"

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
ANSIBLE_CONFIG=ansible/ansible.cfg ansible-playbook ansible/site.yml --check
```

## Destroy the AWS infrastructure

When I finish testing, I can remove the AWS resources managed by this Terraform project. This removes the VPC, subnets, route tables, gateways, security groups, EC2 instances, IAM resources, and Elastic IP created by Terraform.

I should review the destroy plan before confirming it:

```bash
terraform -chdir=terraform plan -destroy
terraform -chdir=terraform destroy
```

Terraform asks for confirmation. I should type `yes` only after checking the resources that will be removed. The local project files, SSH keys, `terraform.tfvars`, Terraform state, and GitHub repository are not removed by this command.

## Evidence preview

The repository includes screenshots of the Terraform plan, AWS resources, and the deployed network layout in the [`evidence/`](evidence/) folder.

<div align="center">
  <table>
    <tr>
      <td><img src="evidence/Image13.png" alt="Terraform plan" width="100%"></td>
      <td><img src="evidence/Image1.png" alt="EC2 instances" width="100%"></td>
    </tr>
    <tr>
      <td align="center"><b>Terraform plan</b></td>
      <td align="center"><b>Web and database EC2 instances</b></td>
    </tr>
    <tr>
      <td><img src="evidence/Image3.png" alt="VPC resource map" width="100%"></td>
      <td><img src="evidence/Image4.png" alt="Public and private subnets" width="100%"></td>
    </tr>
    <tr>
      <td align="center"><b>VPC resource map</b></td>
      <td align="center"><b>Public and private subnets</b></td>
    </tr>
    <tr>
      <td><img src="evidence/Image15.png" alt="Successful Ansible playbook" width="100%"></td>
      <td><img src="evidence/Image19.png" alt="TravelMemory homepage with saved trips" width="100%"></td>
    </tr>
    <tr>
      <td align="center"><b>Successful Ansible deployment</b></td>
      <td align="center"><b>Working TravelMemory application</b></td>
    </tr>
  </table>
</div>

See [DEPLOYMENT.md](DEPLOYMENT.md) for the complete evidence gallery and deployment report.

Never commit `terraform/terraform.tfvars`, SSH private keys, or generated inventory containing host details. The `.gitignore` is configured for these files. The `public_key_path` may point to a local `.pub` file; the private key is used later by Ansible and must remain local.

## Assignment deliverables checklist

- [x] Terraform scripts for AWS infrastructure setup.
- [x] Ansible playbooks for configuration and MERN deployment.
- [x] Security groups, private database subnet, and SSH hardening defaults.
- [x] README documenting the implementation and deployment flow.
- [x] Add screenshots of the successful AWS deployment before submission.

