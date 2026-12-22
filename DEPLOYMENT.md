# TravelMemory Deployment Report

## 1. Introduction

In this assignment, I deployed the TravelMemory MERN application on AWS using Terraform and Ansible.

Terraform was used to create the AWS infrastructure, including the VPC, subnets, route tables, gateways, security groups, EC2 instances, IAM resources, and SSH key pair. Ansible was then used to configure the servers and deploy MongoDB, the Node.js backend, the React frontend, Nginx, and PM2.

The AWS region used for this deployment was `ap-southeast-2` (Sydney).

## 2. Application and infrastructure design

The application is deployed across two EC2 instances:

- The web server is in the public subnet. It runs Nginx, the React frontend, and the Node.js backend.
- The database server is in the private subnet. It runs MongoDB and does not have a public IP address.
- The database server is reachable only from the web server security group.
- I used the web server as an SSH jump host when Ansible connected to the private database server.

```text
Internet
   |
Internet Gateway
   |
Public subnet
   Web EC2: Nginx + React + Node.js/PM2
   |
   | private network
   |
Private subnet
   Database EC2: MongoDB
   ^
NAT Gateway for private-subnet outbound access
```

## 3. Terraform implementation

The Terraform configuration creates and manages:

- One VPC with CIDR `10.20.0.0/16`.
- One public subnet with CIDR `10.20.1.0/24`.
- One private subnet with CIDR `10.20.2.0/24`.
- An Internet Gateway for the public subnet.
- A NAT Gateway and Elastic IP for private-subnet outbound access.
- Public and private route tables with their subnet associations.
- A web security group allowing HTTP and HTTPS from the internet and SSH only from my administrator CIDR.
- A database security group allowing MongoDB and SSH only from the web security group.
- Two Ubuntu EC2 instances using the `t3.micro` instance type.
- Encrypted 20 GB `gp3` root volumes on both instances.
- An EC2 IAM role, instance profile, and Systems Manager policy attachment.
- An EC2 key pair managed by Terraform from my local public SSH key. The existing AWS key pair was imported into Terraform state before the final apply.

All taggable resources use the common tags `Project`, `ManagedBy`, and `Environment`. Short `Name` tags such as `tm-vpc`, `tm-public-subnet`, `tm-private-subnet`, `tm-web-sg`, and `tm-db-sg` make the resources easy to identify in the AWS console.

## 4. Terraform deployment steps

I configured AWS locally and created a local `terraform/terraform.tfvars` file from the example file. The variables included the AWS region, availability zone, EC2 key name, public key path, administrator CIDR, MongoDB username, and MongoDB password.

The private SSH key was kept on my local machine and was not added to the repository.

```bash
cd /path/to/TerraformAnsibleAssignment

aws sts get-caller-identity

terraform -chdir=terraform init
terraform -chdir=terraform fmt -recursive
terraform -chdir=terraform validate
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

The initial Terraform plan showed the infrastructure resources to be created:

```text
Plan: 18 to add, 0 to change, 0 to destroy
```

After the infrastructure was created, I added short `Name` tags to the resources. The later tag update completed with:

```text
Resources: 0 added, 13 changed, 0 destroyed
```

The infrastructure outputs included the web server public IP, web server private IP, database private IP, and application URL.

## 5. Ansible deployment steps

I used my local machine as the Ansible control node. The database server was accessed through the public web server using an SSH proxy command.

```bash
export TRAVEL_MEMORY_SSH_KEY="/absolute/path/to/private-key.pem"
chmod 400 "$TRAVEL_MEMORY_SSH_KEY"

./scripts/render-inventory.sh

ansible-galaxy collection install -r ansible/requirements.yml

ANSIBLE_CONFIG=ansible/ansible.cfg ansible all -m ping
ANSIBLE_CONFIG=ansible/ansible.cfg ansible-playbook ansible/site.yml
```

The Ansible connectivity test returned `pong` for both the web server and database server. The deployment playbook completed with no failed hosts.

### Database configuration

Ansible installed MongoDB on the private server, configured it to listen on the private network, created the application user, and enabled authorization. The application database credentials were passed through the generated inventory and were not stored in the tracked Ansible variables file.

### Web server configuration

Ansible installed Node.js, npm, Nginx, and PM2. It cloned the TravelMemory repository, installed backend and frontend dependencies, created the backend and frontend environment files, built the React frontend, configured Nginx, and started the Node.js backend with PM2.

Nginx serves the React application and proxies `/trip` and `/hello` requests to the backend on port 3001. The backend CORS configuration allows the deployed web server origin.

## 6. Validation

I validated the deployment in the following ways:

```bash
curl http://<web-public-ip>/health
curl http://<web-public-ip>/hello
```

I also opened the application in Chrome, created a Delhi trip, and opened the trip details page. The trip was displayed successfully, confirming that the frontend, backend, and MongoDB were communicating correctly.

## 7. Evidence to attach before submission

The following screenshots document the Terraform deployment and AWS resources.

### Terraform execution

<div align="center">
  <table>
    <tr>
      <td><img src="evidence/Image13.png" alt="Terraform plan showing 18 resources to add" width="100%"></td>
      <td><img src="evidence/Image14.png" alt="Terraform apply and key pair import output" width="100%"></td>
    </tr>
    <tr>
      <td align="center"><b>Terraform plan</b></td>
      <td align="center"><b>Terraform apply and key pair import</b></td>
    </tr>
  </table>
</div>

### VPC and subnet configuration

<div align="center">
  <table>
    <tr>
      <td><img src="evidence/Image2.png" alt="VPC list showing tm-vpc" width="100%"></td>
      <td><img src="evidence/Image3.png" alt="VPC resource map" width="100%"></td>
    </tr>
    <tr>
      <td align="center"><b>VPC list</b></td>
      <td align="center"><b>VPC resource map</b></td>
    </tr>
    <tr>
      <td><img src="evidence/Image4.png" alt="Subnet list" width="100%"></td>
      <td><img src="evidence/Image5.png" alt="Public subnet details" width="100%"></td>
    </tr>
    <tr>
      <td align="center"><b>Public and private subnet list</b></td>
      <td align="center"><b>Public subnet details</b></td>
    </tr>
    <tr>
      <td colspan="2"><img src="evidence/Image7.png" alt="Private subnet details" width="70%"></td>
    </tr>
    <tr>
      <td colspan="2" align="center"><b>Private subnet details</b></td>
    </tr>
  </table>
</div>

### Route tables and security groups

<div align="center">
  <table>
    <tr>
      <td><img src="evidence/Image11.png" alt="Private route table" width="100%"></td>
      <td><img src="evidence/Image12.png" alt="Public route table" width="100%"></td>
    </tr>
    <tr>
      <td align="center"><b>Private route table through NAT Gateway</b></td>
      <td align="center"><b>Public route table through Internet Gateway</b></td>
    </tr>
    <tr>
      <td><img src="evidence/Image8.png" alt="Web security group rules" width="100%"></td>
      <td><img src="evidence/Image9.png" alt="Database security group rules" width="100%"></td>
    </tr>
    <tr>
      <td align="center"><b>Web security group</b></td>
      <td align="center"><b>Database security group</b></td>
    </tr>
  </table>
</div>

### EC2 instances and IAM role

<div align="center">
  <table>
    <tr>
      <td><img src="evidence/Image1.png" alt="Web and database EC2 instances" width="100%"></td>
      <td><img src="evidence/Image10.png" alt="EC2 IAM role permissions" width="100%"></td>
    </tr>
    <tr>
      <td align="center"><b>Web and database EC2 instances</b></td>
      <td align="center"><b>EC2 IAM role and SSM policy</b></td>
    </tr>
  </table>
</div>

### Ansible deployment and application validation

<div align="center">
  <table>
    <tr>
      <td><img src="evidence/Image15.png" alt="Successful Ansible playbook output" width="100%"></td>
      <td><img src="evidence/Image16.png" alt="TravelMemory homepage" width="100%"></td>
    </tr>
    <tr>
      <td align="center"><b>Successful Ansible deployment</b></td>
      <td align="center"><b>TravelMemory homepage</b></td>
    </tr>
    <tr>
      <td><img src="evidence/Image17.png" alt="TravelMemory add trip form" width="100%"></td>
      <td><img src="evidence/Image18.png" alt="Saved Dubai trip details" width="100%"></td>
    </tr>
    <tr>
      <td align="center"><b>Add trip form</b></td>
      <td align="center"><b>Successfully saved trip details</b></td>
    </tr>
    <tr>
      <td colspan="2"><img src="evidence/Image19.png" alt="TravelMemory homepage showing saved trips" width="70%"></td>
    </tr>
    <tr>
      <td colspan="2" align="center"><b>Saved trips displayed on the homepage</b></td>
    </tr>
  </table>
</div>

### Final evidence checklist

- [x] Terraform plan and apply evidence.
- [x] VPC and subnet evidence.
- [x] Route table and gateway evidence.
- [x] Security group evidence.
- [x] EC2 and IAM evidence.
- [x] Successful Ansible playbook output.
- [x] Browser screenshot of the TravelMemory homepage.
- [x] Browser screenshot of the add-trip form.
- [x] Browser screenshot of the created trip details page.
- [x] Browser screenshot showing saved trips on the homepage.

## 8. Security considerations

- The MongoDB instance is in a private subnet and has no public IP address.
- MongoDB port 27017 is allowed only from the web server security group.
- SSH to the web server is restricted to my administrator CIDR.
- The private SSH key is kept on my local machine and is not committed to GitHub.
- `terraform/terraform.tfvars` and the generated Ansible inventory are excluded by `.gitignore`.
- The deployment currently uses HTTP and therefore the browser displays a “Not Secure” warning. HTTPS would require a domain name and TLS certificate.

## 9. Cleanup

After I finish collecting the assignment evidence, I can remove the AWS resources managed by this Terraform project. This removes the VPC, public and private subnets, route tables, Internet Gateway, NAT Gateway, Elastic IP, security groups, EC2 instances, IAM resources, and Terraform-managed key pair.

I should first review the destroy plan:

```bash
terraform -chdir=terraform plan -destroy
```

If the plan contains only the resources created by this project, I can destroy them with:

```bash
terraform -chdir=terraform destroy
```

Terraform asks for confirmation. I should type `yes` only after reviewing the resource list.

After the command completes, I can verify that the resources are gone with:

```bash
terraform -chdir=terraform show
terraform -chdir=terraform state list
```

The local project files, SSH private key, `terraform.tfvars`, Terraform state files, screenshots, and GitHub repository are not deleted by `terraform destroy`. The command removes only resources tracked in the Terraform state for this project. I should also check the AWS console for any manually created resources because Terraform cannot remove resources that it does not manage.

The NAT Gateway and EC2 instances can incur ongoing AWS charges, so I should destroy the infrastructure when I no longer need the deployment.

