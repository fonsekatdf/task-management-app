# Task Management App

A MERN-based task management application with Docker containerization and Jenkins CI/CD deployment.

## Technology Stack

- Frontend: React, Vite, Nginx
- Backend: Node.js and Express
- Database: MongoDB
- Containerization: Docker and Docker Compose
- Infrastructure: Microsoft Azure and Terraform
- Configuration Management: Ansible
- CI/CD: Jenkins
- Image Registry: Docker Hub

## Application Architecture

Users access the application through the React frontend served by Nginx.

Nginx forwards API requests to the Express backend. The backend communicates with MongoDB through a private Docker network.

MongoDB data is stored in a persistent Docker volume named `mongodb_data`.

## CI/CD Pipeline

The Jenkins pipeline is configured to build the `feature/terraform-ansible-cd` branch.

1. Developer pushes code to GitHub.
2. Jenkins detects new commits through SCM polling.
3. Jenkins checks out the source code.
4. Backend and frontend dependencies are installed.
5. Backend JavaScript syntax is validated.
6. Frontend linting is executed.
7. Frontend production build is generated.
8. Jenkins transfers deployment files to the Azure VM through SSH.
9. Azure builds backend and frontend Docker images.
10. Docker images are pushed to Docker Hub.
11. Azure pulls the latest images.
12. Backend and frontend containers are updated.
13. Deployment health checks are performed.

## Infrastructure

Terraform provisions the Azure infrastructure.

Ansible installs Docker and supports initial application deployment.

The Jenkins pipeline handles application deployment separately through SSH and a remote deployment script.

## Important Files

- `Jenkinsfile` - Jenkins CI/CD pipeline.
- `docker-compose.yml` - Local development services.
- `docker-compose.prod.yml` - Production services.
- `terraform/` - Azure infrastructure configuration.
- `ansible/` - Ansible configuration and deployment scripts.
- `backend/` - Express backend.
- `frontend/` - React frontend.

## Security and Persistence

- MongoDB is not publicly exposed.
- Backend API access is internal to the Docker network.
- Jenkins credentials are used for deployment authentication.
- MongoDB data is retained in the `mongodb_data` volume.
