# Hospital Management System - Deployment Guide

## Overview

This guide provides complete instructions for deploying the Hospital Management System using:
- **Kubernetes** for the backend (Java Spring Boot application)
- **Ansible** for the frontend (React application)

---

## Prerequisites

### For Kubernetes Deployment (Backend)

1. **Kubernetes Cluster** (1.24+)
   - Local: Docker Desktop, Minikube, or Kind
   - Cloud: AWS EKS, GCP GKE, Azure AKS

2. **CLI Tools**
   ```bash
   # Install kubectl
   # https://kubernetes.io/docs/tasks/tools/

   # Install helm (optional, for advanced deployments)
   # https://helm.sh/docs/intro/install/
   ```

3. **Container Registry**
   - Docker Hub, Google Container Registry, AWS ECR, or similar

4. **Domain/DNS Configuration** (for ingress)

### For Ansible Deployment (Frontend)

1. **Control Node** (your machine)
   ```bash
   # Install Ansible
   # On macOS
   brew install ansible

   # On Ubuntu/Debian
   sudo apt-get update
   sudo apt-get install -y ansible

   # On Windows (WSL2 recommended)
   wsl -d Ubuntu
   sudo apt-get update
   sudo apt-get install -y ansible
   ```

2. **Target Servers**
   - Ubuntu 20.04 LTS or later
   - SSH access with key-based authentication
   - Sudo privileges for deployment user

3. **SSH Keys**
   ```bash
   # Generate SSH key if not already done
   ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""

   # Copy to each server
   ssh-copy-id -i ~/.ssh/id_rsa.pub ubuntu@192.168.1.100
   ```

---

## Backend Deployment (Kubernetes)

### Step 1: Build and Push Docker Image

```bash
cd hospital-backend-main

# Build Docker image
docker build -t your-registry/hospital-backend:v1.0.0 .

# Push to registry
docker login
docker push your-registry/hospital-backend:v1.0.0
```

### Step 2: Prepare Kubernetes Manifests

Update the image reference in `k8s/06-backend-deployment.yaml`:

```yaml
image: your-registry/hospital-backend:v1.0.0
```

Update database secrets in `k8s/03-secrets.yaml` with your own credentials.

### Step 3: Deploy to Kubernetes

```bash
cd hospital-backend-main/k8s

# Create namespace
kubectl apply -f 01-namespace.yaml

# Create secrets and configs
kubectl apply -f 02-configmap.yaml
kubectl apply -f 03-secrets.yaml

# Create storage (PVC)
kubectl apply -f 04-mysql-pvc.yaml

# Deploy MySQL
kubectl apply -f 05-mysql-deployment.yaml

# Wait for MySQL to be ready
kubectl wait --for=condition=ready pod -l app=mysql -n hospital --timeout=300s

# Deploy backend
kubectl apply -f 06-backend-deployment.yaml

# Create service and ingress
kubectl apply -f 07-ingress.yaml

# Configure autoscaling
kubectl apply -f 08-hpa.yaml

# Apply RBAC
kubectl apply -f 09-rbac.yaml
```

### Step 4: Verify Deployment

```bash
# Check namespaces
kubectl get ns

# Check pods
kubectl get pods -n hospital

# Check services
kubectl get svc -n hospital

# Check deployments
kubectl get deployments -n hospital

# View logs
kubectl logs -n hospital deployment/backend -f

# Check ingress
kubectl get ingress -n hospital

# Port forward for testing (local only)
kubectl port-forward -n hospital svc/backend-service 8080:80
```

### Step 5: Configure Ingress

If using NGINX Ingress Controller:

```bash
# Install NGINX Ingress Controller (if not already installed)
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update
helm install nginx-ingress ingress-nginx/ingress-nginx \
  --namespace ingress-nginx \
  --create-namespace \
  --set controller.service.type=LoadBalancer

# Get the external IP
kubectl get svc -n ingress-nginx

# Update your DNS to point to the external IP
```

### Step 6: Setup SSL/TLS (Optional)

```bash
# Install cert-manager
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.13.0/cert-manager.yaml

# Create ClusterIssuer for Let's Encrypt
kubectl apply -f - <<EOF
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: letsencrypt-prod
spec:
  acme:
    server: https://acme-v02.api.letsencrypt.org/directory
    email: your-email@example.com
    privateKeySecretRef:
      name: letsencrypt-prod
    solvers:
    - http01:
        ingress:
          class: nginx
EOF
```

### Monitoring & Maintenance

```bash
# Check resource usage
kubectl top nodes -n hospital
kubectl top pods -n hospital

# View HPA status
kubectl get hpa -n hospital

# Check MySQL backups
kubectl exec -n hospital -it deployment/mysql -- \
  mysqldump -u root -p ecommerce > backup.sql

# Scale deployment manually
kubectl scale deployment backend --replicas=3 -n hospital

# Update image
kubectl set image deployment/backend \
  backend=your-registry/hospital-backend:v1.0.1 -n hospital
```

---

## Frontend Deployment (Ansible)

### Step 1: Update Ansible Inventory

Edit `hospital-frontend-main/ansible/inventory.ini`:

```ini
[all]
web_servers:
  hosts:
    web1:
      ansible_host: 192.168.1.100      # Update with your server IP
      ansible_user: ubuntu
      ansible_ssh_private_key_file: ~/.ssh/id_rsa
    # Add more servers as needed
```

### Step 2: Verify SSH Connectivity

```bash
cd hospital-frontend-main/ansible

# Test connectivity
ansible all -i inventory.ini -m ping

# You should see:
# web1 | SUCCESS => {
#     "ping": "pong"
# }
```

### Step 3: Run the Deployment

```bash
cd hospital-frontend-main/ansible

# Deploy with verbose output
ansible-playbook deploy.yml -i inventory.ini -vv

# Or deploy to specific host
ansible-playbook deploy.yml -i inventory.ini -l web1
```

### Step 4: Verify Deployment

```bash
# Check service status on each server
ansible all -i inventory.ini -m systemd -a "name=hospital-frontend state=started"

# Check nginx status
ansible all -i inventory.ini -m systemd -a "name=nginx state=started"

# Test web connectivity
curl -I http://192.168.1.100
curl -I http://192.168.1.101
curl -I http://192.168.1.102
```

### Monitoring Frontend

```bash
# View service logs
ansible all -i inventory.ini -m shell -a "journalctl -u hospital-frontend -n 50 -f"

# Check disk space
ansible all -i inventory.ini -m shell -a "df -h"

# Check service status
ansible all -i inventory.ini -m systemd_info -a "filter=hospital-frontend"
```

### Updating Frontend Code

```bash
# Pull latest changes and restart
ansible-playbook deploy.yml -i inventory.ini --tags=deploy

# Or manually on each server
ansible all -i inventory.ini -m git -a "repo={{ app_repo }} dest={{ app_home }}/hospital-app version=main"
ansible all -i inventory.ini -m shell -a "cd {{ app_home }}/hospital-app && npm install && npm run build"
ansible all -i inventory.ini -m systemd -a "name=hospital-frontend state=restarted"
```

### Rollback Deployment

```bash
# If deployment fails, rollback to previous state
ansible all -i inventory.ini -m shell -a "cd {{ app_home }}/hospital-app && git revert HEAD"
ansible all -i inventory.ini -m systemd -a "name=hospital-frontend state=restarted"
```

---

## Network Configuration

### Kubernetes Service Architecture

```
Internet
    |
Ingress (Hospital)
    |
LoadBalancer Service
    |
Backend Service (ClusterIP) → Pods (x2)
    |
MySQL Service (ClusterIP) → MySQL Pod
```

### Ansible Deployment Architecture

```
Control Node (Your Machine)
    |
Ansible Playbooks
    |
    ├─ web1 (192.168.1.100)
    │   ├─ Node.js
    │   ├─ Frontend App
    │   └─ Nginx
    |
    ├─ web2 (192.168.1.101)
    │   ├─ Node.js
    │   ├─ Frontend App
    │   └─ Nginx
    |
    └─ web3 (192.168.1.102)
        ├─ Node.js
        ├─ Frontend App
        └─ Nginx
```

---

## Environment Configuration

### Kubernetes Environment Variables

Backend environment variables are configured in:
- `02-configmap.yaml` - Non-sensitive configuration
- `03-secrets.yaml` - Sensitive data (base64 encoded)

### Ansible Environment Variables

Frontend environment variables are configured in:
- `roles/hospital-frontend/templates/.env.j2`

Key variables:
- `VITE_BACKEND_URL` - Backend API endpoint
- `VITE_API_TIMEOUT` - API request timeout
- `NODE_ENV` - Application environment (production/development)

---

## Troubleshooting

### Kubernetes Issues

```bash
# Pod not starting
kubectl describe pod <pod-name> -n hospital

# MySQL connection issues
kubectl logs -n hospital deployment/backend --tail=100

# Ingress not working
kubectl describe ingress hospital-ingress -n hospital

# Check events
kubectl get events -n hospital --sort-by='.lastTimestamp'
```

### Ansible Issues

```bash
# Connection refused
ansible all -i inventory.ini -m ping

# Permission denied
ansible all -i inventory.ini -m shell -a "sudo whoami"

# Service not starting
ansible all -i inventory.ini -m systemd_info -a "filter=hospital-frontend"

# Check logs
ansible web1 -i inventory.ini -m shell -a "journalctl -u hospital-frontend -n 100"
```

### Common Problems

| Issue | Solution |
|-------|----------|
| Pod CrashLoopBackOff | Check logs: `kubectl logs <pod> -n hospital` |
| MySQL connection error | Verify secrets: `kubectl get secret -n hospital` |
| Frontend not loading | Check Nginx: `curl http://frontend-server` |
| High memory usage | Scale down replicas or increase limits |
| SSH authentication failed | Ensure SSH keys are properly configured |

---

## Performance Tuning

### Kubernetes

```bash
# Check current resource limits
kubectl get requests,limits -n hospital

# Adjust resource limits in 06-backend-deployment.yaml
# Update HPA thresholds in 08-hpa.yaml
```

### Ansible

```bash
# Monitor performance
ansible all -i inventory.ini -m shell -a "top -bn1"

# Adjust Node.js memory in ecosystem.config.js.j2
max_memory_restart: '500M'
```

---

## Scaling

### Scale Kubernetes Backend

```bash
# Manual scaling
kubectl scale deployment backend --replicas=5 -n hospital

# HPA automatically scales based on metrics
kubectl get hpa -n hospital
```

### Add More Frontend Servers with Ansible

1. Add new server to `inventory.ini`:
   ```ini
   web4:
     ansible_host: 192.168.1.103
     ansible_user: ubuntu
   ```

2. Run playbook for new server:
   ```bash
   ansible-playbook deploy.yml -i inventory.ini -l web4
   ```

3. Add to load balancer (if using external LB)

---

## Backup & Recovery

### Kubernetes Database Backup

```bash
# Manual backup
kubectl exec -n hospital deployment/mysql -- \
  mysqldump -u root -p -A > backup.sql

# Restore from backup
kubectl exec -i -n hospital deployment/mysql -- \
  mysql -u root -p < backup.sql
```

### Ansible-based Backups

Create a backup playbook or cron job:

```bash
ansible all -i inventory.ini -m cron -a "name='App Backup' \
  minute='0' hour='2' job='tar -czf /backup/app-{{ ansible_date_time.date }}.tar.gz {{ app_dir }}'"
```

---

## Security Best Practices

### Kubernetes Security

- Use NetworkPolicies to restrict traffic
- Enable RBAC (configured in 09-rbac.yaml)
- Use Pod Security Standards
- Encrypt secrets at rest
- Use private container registries

### Ansible Security

- Use SSH key authentication (no passwords)
- Limit sudo privileges
- Regularly update packages
- Monitor system logs
- Use firewall rules

---

## Deployment Checklist

- [ ] Backend Docker image built and pushed to registry
- [ ] Kubernetes cluster is running and accessible
- [ ] Kubectl configured and connected to cluster
- [ ] MySQL secrets updated with strong passwords
- [ ] Ingress configured with valid domain
- [ ] SSL/TLS certificates ready (if needed)
- [ ] Ansible inventory updated with server IPs
- [ ] SSH keys distributed to all frontend servers
- [ ] Network connectivity verified between servers
- [ ] Firewall rules configured
- [ ] Monitoring and logging configured
- [ ] Backup strategy in place

---

## Additional Resources

- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Ansible Documentation](https://docs.ansible.com/)
- [Spring Boot on Kubernetes](https://spring.io/projects/spring-cloud-kubernetes)
- [React Deployment](https://react.dev/learn/deployment)
- [Nginx Configuration](https://nginx.org/en/docs/)

---

## Support

For issues or questions:
1. Check the troubleshooting section
2. Review logs: Kubernetes (`kubectl logs`) or Ansible (`journalctl`)
3. Verify network connectivity and configurations
4. Check resource availability (CPU, memory, disk)
