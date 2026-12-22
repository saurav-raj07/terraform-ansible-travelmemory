# TravelMemory AWS Architecture

```mermaid
flowchart LR
    Browser[User browser]
    Admin[Local machine<br/>Terraform and Ansible]

    subgraph AWS[AWS ap-southeast-2]
        IGW[Internet Gateway]
        NAT[NAT Gateway<br/>Elastic IP]

        subgraph VPC[tm-vpc - 10.20.0.0/16]
            subgraph Public[tm-public-subnet - 10.20.1.0/24]
                Web[tm-web EC2<br/>Nginx :80<br/>React frontend<br/>Node.js + PM2 :3001]
                PublicRT[tm-public-rt<br/>0.0.0.0/0 -> IGW]
            end

            subgraph Private[tm-private-subnet - 10.20.2.0/24]
                DB[tm-database EC2<br/>MongoDB :27017]
                PrivateRT[tm-private-rt<br/>0.0.0.0/0 -> NAT]
            end

            WebSG[tm-web-sg<br/>HTTP/HTTPS from internet<br/>SSH from admin CIDR]
            DBSG[tm-db-sg<br/>MongoDB and SSH from web SG]
        end
    end

    Browser -->|HTTP :80| IGW
    IGW --> Web
    Web -->|Private traffic :27017| DB
    PublicRT --> IGW
    PrivateRT --> NAT
    NAT --> IGW
    WebSG -. protects .-> Web
    DBSG -. protects .-> DB

    Admin -->|Terraform manages infrastructure| AWS
    Admin -->|SSH to web; proxy to database| Web
```

## Request and deployment flow

1. A user opens the web server public IP in a browser.
2. The Internet Gateway routes HTTP traffic to the web EC2 instance.
3. Nginx serves the React frontend and proxies `/trip` and `/hello` to the Node.js backend.
4. The Node.js backend connects to MongoDB through the private subnet.
5. The private EC2 instance uses the NAT Gateway for outbound package updates when required.
6. Terraform creates and manages the AWS infrastructure.
7. Ansible connects from the local machine to the web server and reaches the database through the web server as an SSH proxy.

