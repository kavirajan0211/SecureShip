# 🚢 SecureShip — Three-Tier DevSecOps Application on AWS

SecureShip is a cloud-based Task Management Application built using a three-tier architecture and deployed on Amazon Web Services (AWS).

The project demonstrates how to build, secure, containerize, and deploy an application using DevSecOps practices and automated CI/CD pipelines with GitHub Actions.

The application uses **HTML, CSS, JavaScript, Python Flask, MySQL, Docker, GitHub Actions, and AWS services**.

---

The application is delivered through Amazon CloudFront, which forwards requests to the Application Load Balancer.

---

## 🏗️ Architecture

SecureShip follows a three-tier architecture:

1. **Presentation Tier:** HTML, CSS, JavaScript and Nginx.
2. **Application Tier:** Python Flask API running with Gunicorn.
3. **Database Tier:** Amazon RDS for MySQL.

### Application Request Flow

```text
              User Browser
                   |
                   v
             Amazon CloudFront
                   |
                   v
        Application Load Balancer
                   |
                   v
             Private EC2
                   |
                   v
          Frontend Container
                Nginx
                   |
              /api requests
                   |
                   v
          Backend Container
            Flask + Gunicorn
                   |
                   v
           Amazon RDS MySQL
```

### CI/CD Deployment Flow

```text
       Developer
           |
           v
      GitHub Repository
           |
           v
      GitHub Actions
           |
           v
    Security Scanning
           |
     +-----+------+
     |     |      |
     v     v      v
  Gitleaks Semgrep Trivy
           |
           v
      Docker Build
           |
           v
      Trivy Image Scan
           |
           v
    GitHub OIDC Authentication
           |
           v
       AWS IAM Role
           |
           v
      Amazon ECR
           |
           v
    AWS Systems Manager
           |
           v
       EC2 Instance
           |
           v
     Docker Compose
           |
           v
    Application Updated
```

---

## 🛠️ Technology Stack

| Category | Technologies |
|---|---|
| Frontend | HTML5, CSS3, JavaScript |
| Web Server | Nginx |
| Backend | Python, Flask |
| Application Server | Gunicorn |
| Database | MySQL 8.4 |
| Containerization | Docker, Docker Compose |
| Source Control | Git, GitHub |
| CI/CD | GitHub Actions |
| Secret Scanning | Gitleaks |
| Static Code Analysis | Semgrep |
| Vulnerability Scanning | Trivy |
| Container Registry | Amazon ECR |
| Cloud Provider | AWS |

---

## ☁️ AWS Services Used

The project uses the following AWS services:

| AWS Service | Purpose |
|---|---|
| Amazon VPC | Creates an isolated network for the application |
| Public Subnets | Host the internet-facing Application Load Balancer |
| Private Subnets | Host application EC2 instances and RDS |
| Internet Gateway | Provides internet connectivity to public resources |
| NAT Gateway | Allows private application instances to access external resources |
| Route Tables | Control network traffic between subnets |
| Security Groups | Control inbound and outbound network traffic |
| Amazon EC2 | Runs the application containers |
| EC2 Launch Template | Defines the application instance configuration |
| Auto Scaling Group | Manages application instance capacity |
| Amazon ECR | Stores frontend and backend Docker images |
| Amazon RDS | Hosts the production MySQL database |
| AWS IAM | Controls permissions for AWS resources |
| AWS Systems Manager | Manages instances and executes deployment commands |
| AWS Secrets Manager | Securely stores database credentials |
| AWS Systems Manager Parameter Store | Stores database connection configuration |
| Application Load Balancer | Distributes incoming traffic to application instances |
| Amazon CloudFront | Provides the public HTTPS entry point |
| Amazon S3 | Stores ALB access logs |
| Amazon CloudWatch | Provides AWS service metrics used for monitoring and scaling |
| S3 Gateway Endpoint | Provides private connectivity from the VPC to S3 |

**AWS Region:** `ap-south-1` (Mumbai)

---

## 🔐 Security Implementation

Security is integrated into the development and deployment lifecycle.

### 1. GitHub Actions Security Scanning

- **Gitleaks:** Detects accidentally committed passwords, API keys and other secrets.
- **Semgrep:** Analyzes source code for insecure coding patterns.
- **Trivy Filesystem Scan:** Scans project files and dependencies for known vulnerabilities.
- **Trivy Image Scan:** Scans Docker images for known vulnerabilities.

### 2. Secure AWS Authentication

GitHub Actions authenticates with AWS using **OpenID Connect (OIDC)**.

This avoids storing long-term AWS access keys in GitHub.

Two IAM roles are used:

- **GithubActions-to-ECR:** Allows GitHub Actions to authenticate with AWS, publish container images to ECR and initiate deployment through Systems Manager.
- **SecureShip-EC2-Role:** Allows EC2 instances to access ECR, retrieve required configuration and secrets, and communicate with Systems Manager.

Separate roles help follow the principle of least privilege.

### 3. Network Security

- Application EC2 instances run in private subnets.
- RDS runs in private database subnets.
- The database is not publicly accessible.
- EC2 accepts application traffic only from the ALB security group.
- RDS accepts MySQL traffic only from the application EC2 security group.
- Direct ALB-origin access is restricted using CloudFront origin controls.

### 4. Container Security

- Separate Docker images are created for frontend and backend.
- Backend runs with Gunicorn.
- Backend container uses a non-root user.
- Sensitive files are excluded using `.gitignore` and `.dockerignore`.

---

## 📁 Repository Structure

```text
SecureShip/
│
├── .github/
│   └── workflows/
│       └── ci.yml
│
├── frontend/
│   ├── index.html
│   ├── style.css
│   ├── script.js
│   ├── nginx.conf
│   ├── Dockerfile
│   └── .dockerignore
│
├── backend/
│   ├── app.py
│   ├── db.py
│   ├── requirements.txt
│   ├── Dockerfile
│   └── .dockerignore
│
├── database/
│   └── init.sql
│
├── deploy/
│   ├── docker-compose.prod.yml
│   └── deploy.sh
│
├── docker-compose.yml
├── .gitignore
└── README.md
```

---

## ⚙️ Application Features

- Create new tasks.
- View existing tasks.
- Mark tasks as completed.
- Delete tasks.
- Store task information in MySQL.
- Communicate with the backend through REST API endpoints.

### Backend API Endpoints

| HTTP Method | Endpoint | Description |
|---|---|---|
| GET | `/api/health` | Application health information |
| GET | `/api/tasks` | Retrieve all tasks |
| POST | `/api/tasks` | Create a new task |
| PUT | `/api/tasks/{task_id}` | Update task completion status |
| DELETE | `/api/tasks/{task_id}` | Delete a task |

---

## 🐳 Docker Implementation

Docker is used to package the frontend and backend into separate containers.

### Frontend Container

- Uses Nginx.
- Serves HTML, CSS and JavaScript files.
- Reverse-proxies API requests to the backend.

### Backend Container

- Uses Python Flask.
- Runs through Gunicorn.
- Handles API requests and database operations.

### Local Development

The root Docker Compose configuration defines the local development environment:

```text
Frontend (Nginx)
       |
       v
Backend (Flask)
       |
       v
MySQL Container
       |
       v
Docker Named Volume
```

The production environment uses Amazon RDS instead of the local MySQL container.

---

## 🚀 CI/CD Pipeline

GitHub Actions automates the application delivery process.

The pipeline performs the following steps:

1. Checks out the source code.
2. Scans for exposed secrets using Gitleaks.
3. Performs static code analysis using Semgrep.
4. Scans project files using Trivy.
5. Builds frontend and backend Docker images.
6. Scans Docker images using Trivy.
7. Authenticates with AWS using GitHub OIDC.
8. Pushes images to Amazon ECR.
9. Initiates deployment using AWS Systems Manager.
10. EC2 retrieves the required deployment configuration and pulls the new images.
11. Docker Compose starts the updated application containers.

Docker images are tagged using the Git commit SHA and the `latest` tag.

---

## 🔄 Deployment Architecture

The production deployment uses the following components:

- **GitHub Actions:** Automates security scanning, image building and deployment.
- **Amazon ECR:** Stores the application images.
- **AWS Systems Manager:** Executes deployment commands on EC2.
- **Amazon EC2:** Runs the frontend and backend containers.
- **Application Load Balancer:** Routes incoming application traffic.
- **Amazon CloudFront:** Provides the public HTTPS application entry point.

The deployment process avoids requiring direct inbound SSH access for GitHub Actions.

## 🎯 Project Objectives

This project demonstrates practical implementation of:

- Three-tier application architecture.
- AWS cloud infrastructure.
- Docker containerization.
- GitHub-based version control.
- Automated CI/CD pipelines.
- DevSecOps security scanning.
- AWS IAM and OIDC authentication.
- Private networking and access control.
- Container image management using Amazon ECR.
- Automated deployment using AWS Systems Manager.
- CloudFront-based application delivery.

---

## 👨‍💻 Project

**Project Name:** SecureShip  
**Project Type:** DevSecOps / Cloud Engineering  
**Cloud Provider:** Amazon Web Services  

---

*SecureShip demonstrates how application development, security automation, containerization and cloud deployment can work together in a practical DevSecOps workflow.*
