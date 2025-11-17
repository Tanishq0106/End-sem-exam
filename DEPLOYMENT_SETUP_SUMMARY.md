# Hospital Management System - Deployment Setup Complete ✓

## Overview

Your Hospital Management System is now fully configured for enterprise-grade deployment with:
- **Kubernetes** for the backend microservice
- **Ansible** for the frontend deployment
- Complete automation scripts and documentation

---

## What Was Created

### 1. Kubernetes Backend Deployment (`hospital-backend-main/k8s/`)

✓ **9 Manifest Files:**
- `01-namespace.yaml` - Isolated namespace for the application
- `02-configmap.yaml` - Non-sensitive environment variables
- `03-secrets.yaml` - Database credentials (base64 encoded)
- `04-mysql-pvc.yaml` - Persistent storage for database
- `05-mysql-deployment.yaml` - MySQL database with health checks
- `06-backend-deployment.yaml` - Spring Boot backend with probes
- `07-ingress.yaml` - HTTP/HTTPS ingress routing
- `08-hpa.yaml` - Horizontal Pod Autoscaler (2-5 replicas)
- `09-rbac.yaml` - Role-Based Access Control

**Features:**
- Multi-replica backend (2 pods, auto-scales to 5)
- MySQL 8.0 with persistent storage
- Health checks and readiness probes
- Resource limits and requests
- RBAC and security policies
- Automatic container restart on failure

### 2. Ansible Frontend Deployment (`hospital-frontend-main/ansible/`)

✓ **Complete Playbook Structure:**

**Main Files:**
- `inventory.ini` - Host configuration (customizable)
- `ansible.cfg` - Ansible configuration
- `deploy.yml` - Main deployment playbook
- `deploy.sh` - Interactive deployment script

**Roles (3 roles with tasks and templates):**
1. **common** - System setup, firewall, user creation
2. **nodejs** - Node.js installation and npm packages
3. **hospital-frontend** - Application deployment, environment setup
4. **nginx** - Reverse proxy configuration

**Features:**
- Node.js 20 LTS
- PM2 for process management
- Systemd service integration
- Nginx reverse proxy with caching
- Security headers and gzip compression
- SSL/TLS ready

### 3. Documentation (`HMS/`)

✓ **Complete Guides:**
- `DEPLOYMENT_GUIDE.md` - 300+ line comprehensive guide
  - Prerequisites for both deployments
  - Step-by-step deployment instructions
  - Network architecture diagrams
  - Troubleshooting section
  - Monitoring and maintenance procedures
  - Scaling strategies
  - Backup & recovery procedures
  
- `QUICK_START.md` - Quick reference guide
  - 5-minute quick start for both deployments
  - Common commands reference
  - Important files to customize
  - Troubleshooting tips

### 4. Automation Scripts

✓ **Backend (`hospital-backend-main/`):**
- `deploy-k8s.sh` - Interactive K8s deployment automation
- `k8s-ops.sh` - Monitoring and maintenance utilities

✓ **Frontend (`hospital-frontend-main/ansible/`):**
- `deploy.sh` - Interactive Ansible deployment automation
- `ops.sh` - Host management and monitoring utilities

### 5. Docker & Local Development

✓ **Local Testing Setup:**
- `docker-compose.yml` - Complete local environment
- `hospital-frontend-main/Dockerfile` - Multi-stage React build
- `docker-compose-init.sql` - Database schema
- `nginx.conf` - Nginx configuration

---

## Directory Structure

```
HMS/
├── DEPLOYMENT_GUIDE.md           # Comprehensive deployment guide
├── QUICK_START.md               # Quick reference
├── docker-compose.yml           # Local development
├── docker-compose-init.sql      # Database schema
├── nginx.conf                   # Nginx configuration
│
├── hospital-backend-main/
│   ├── Dockerfile               # Multi-stage build
│   ├── pom.xml
│   ├── deploy-k8s.sh           # Deploy script
│   ├── k8s-ops.sh              # Operations script
│   └── k8s/                     # Kubernetes manifests
│       ├── 01-namespace.yaml
│       ├── 02-configmap.yaml
│       ├── 03-secrets.yaml
│       ├── 04-mysql-pvc.yaml
│       ├── 05-mysql-deployment.yaml
│       ├── 06-backend-deployment.yaml
│       ├── 07-ingress.yaml
│       ├── 08-hpa.yaml
│       └── 09-rbac.yaml
│
└── hospital-frontend-main/
    ├── Dockerfile               # React + Vite build
    ├── package.json
    ├── vite.config.js
    └── ansible/
        ├── inventory.ini        # Host inventory
        ├── ansible.cfg         # Ansible config
        ├── deploy.yml          # Main playbook
        ├── deploy.sh           # Deploy script
        ├── ops.sh              # Operations script
        └── roles/
            ├── common/
            │   └── tasks/main.yml
            ├── nodejs/
            │   └── tasks/main.yml
            ├── hospital-frontend/
            │   ├── tasks/main.yml
            │   └── templates/
            │       ├── .env.j2
            │       ├── ecosystem.config.js.j2
            │       └── hospital-frontend.service.j2
            └── nginx/
                ├── tasks/main.yml
                └── templates/
                    └── hospital-frontend.conf.j2
```

---

## Getting Started

### Option 1: Local Testing (Recommended First Step)

Test everything locally before deploying:

```bash
# From HMS root directory
docker-compose up -d

# Access services:
# Frontend: http://localhost:3000
# Backend: http://localhost:8081
# Nginx: http://localhost:80
```

### Option 2: Kubernetes Deployment

```bash
cd hospital-backend-main

# Option A: Use interactive script
chmod +x deploy-k8s.sh
./deploy-k8s.sh

# Option B: Manual deployment
# 1. Build and push Docker image
docker build -t your-registry/hospital-backend:v1.0.0 .
docker push your-registry/hospital-backend:v1.0.0

# 2. Update image in k8s/06-backend-deployment.yaml

# 3. Deploy all manifests
cd k8s
kubectl apply -f *.yaml
```

### Option 3: Ansible Deployment

```bash
cd hospital-frontend-main/ansible

# 1. Update inventory.ini with server IPs
nano inventory.ini

# 2. Option A: Use interactive script
chmod +x deploy.sh
./deploy.sh

# 3. Option B: Manual playbook
ansible-playbook deploy.yml -i inventory.ini -v
```

---

## Key Features

### Backend (Kubernetes)
- ✓ Multi-pod deployment (scales 2-5 replicas)
- ✓ Automatic failover and recovery
- ✓ Health checks (liveness & readiness probes)
- ✓ Resource management (CPU/memory limits)
- ✓ Persistent storage for database
- ✓ Service discovery and load balancing
- ✓ Rolling updates with zero downtime
- ✓ RBAC security policies
- ✓ SSL/TLS ready (with cert-manager)

### Frontend (Ansible)
- ✓ Multi-server deployment (3+ servers)
- ✓ Nginx reverse proxy with caching
- ✓ PM2 process manager
- ✓ Systemd service integration
- ✓ Automatic restart on failure
- ✓ Security headers
- ✓ Gzip compression
- ✓ Log aggregation ready
- ✓ Load balancer compatible

---

## Customization Checklist

Before deploying, ensure you update:

### Kubernetes Files
- [ ] `k8s/03-secrets.yaml` - Change database passwords
- [ ] `k8s/06-backend-deployment.yaml` - Update Docker image registry
- [ ] `k8s/07-ingress.yaml` - Update domain names
- [ ] `k8s/06-backend-deployment.yaml` - Adjust resource limits if needed

### Ansible Configuration
- [ ] `ansible/inventory.ini` - Update server IPs
- [ ] `ansible/inventory.ini` - Update SSH key paths
- [ ] `ansible/roles/hospital-frontend/templates/.env.j2` - Backend URL
- [ ] `ansible/roles/nginx/templates/hospital-frontend.conf.j2` - Server names

### Application Code
- [ ] Backend: Update `application.properties` for production
- [ ] Frontend: Update API endpoint configurations
- [ ] Frontend: Update environment variables

---

## Common Deployment Scenarios

### Scenario 1: Local Testing
```bash
docker-compose up
# Access at http://localhost:3000
```

### Scenario 2: Single Server (Ansible Only)
```bash
# Deploy frontend only on one Ubuntu server
cd hospital-frontend-main/ansible
ansible-playbook deploy.yml -i inventory.ini -l web1
```

### Scenario 3: Cloud Kubernetes (GKE/EKS/AKS)
```bash
# Deploy backend to managed Kubernetes service
cd hospital-backend-main
kubectl apply -f k8s/
```

### Scenario 4: Hybrid (Backend on K8s + Frontend on VMs)
```bash
# Deploy backend to Kubernetes
cd hospital-backend-main && kubectl apply -f k8s/

# Deploy frontend to multiple VMs
cd hospital-frontend-main/ansible && ansible-playbook deploy.yml -i inventory.ini
```

---

## Post-Deployment Tasks

### Security
- [ ] Change default passwords in secrets.yaml
- [ ] Setup SSL/TLS certificates
- [ ] Configure network policies
- [ ] Enable firewall rules
- [ ] Setup backup encryption

### Monitoring
- [ ] Setup Prometheus for metrics
- [ ] Configure Grafana dashboards
- [ ] Setup logging (ELK stack, Loki, etc.)
- [ ] Configure alerts

### Backup
- [ ] Setup automated database backups
- [ ] Configure backup retention
- [ ] Test backup restoration
- [ ] Document recovery procedures

### CI/CD
- [ ] Setup Docker image builds
- [ ] Configure automated deployments
- [ ] Setup rollback procedures
- [ ] Configure health checks

---

## Useful Commands

### Kubernetes
```bash
# View all resources
kubectl get all -n hospital

# View logs
kubectl logs -n hospital deployment/backend -f

# Scale manually
kubectl scale deployment backend --replicas=5 -n hospital

# Port forward
kubectl port-forward -n hospital svc/backend-service 8080:80

# Update image
kubectl set image deployment/backend backend=new-image:v2 -n hospital
```

### Ansible
```bash
# Test connectivity
ansible all -i inventory.ini -m ping

# Check host info
ansible all -i inventory.ini -m setup

# Run playbook
ansible-playbook deploy.yml -i inventory.ini

# Run on specific host
ansible-playbook deploy.yml -i inventory.ini -l web1

# Get service status
ansible all -i inventory.ini -m systemd_info -a "filter=hospital-frontend"

# View logs
ansible all -i inventory.ini -m shell -a "journalctl -u hospital-frontend -n 50"
```

---

## Troubleshooting Quick Links

### Backend Issues
- Pod won't start: `kubectl logs -n hospital deployment/backend`
- MySQL connection: Check secrets - `kubectl get secret -n hospital`
- Resource constraints: `kubectl top nodes` and `kubectl top pods`

### Frontend Issues
- Deployment failed: `ansible all -i inventory.ini -m ping`
- Service won't start: `ansible all -i inventory.ini -m shell -a "journalctl -u hospital-frontend"`
- High memory: Check Node.js process - `ansible all -i inventory.ini -m shell -a "ps aux | grep node"`

See `DEPLOYMENT_GUIDE.md` for detailed troubleshooting.

---

## Support & Documentation

- **Comprehensive Guide**: `DEPLOYMENT_GUIDE.md`
- **Quick Reference**: `QUICK_START.md`
- **Official Documentation**:
  - Kubernetes: https://kubernetes.io/docs/
  - Ansible: https://docs.ansible.com/
  - Spring Boot: https://spring.io/projects/spring-boot/
  - React: https://react.dev/

---

## Next Steps

1. **Review** the DEPLOYMENT_GUIDE.md for detailed instructions
2. **Test** locally using docker-compose
3. **Customize** configuration files for your environment
4. **Deploy** backend to Kubernetes
5. **Deploy** frontend using Ansible
6. **Monitor** and optimize based on performance

---

## Summary

Your Hospital Management System is now ready for:
- ✓ Local development with Docker Compose
- ✓ Production deployment on Kubernetes (backend)
- ✓ Multi-server deployment with Ansible (frontend)
- ✓ Automatic scaling and failover
- ✓ Complete monitoring and maintenance

All deployment files, scripts, and documentation are included and ready to use!

---

**Last Updated**: November 17, 2025
**Status**: Ready for Deployment ✓
