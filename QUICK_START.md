# Quick Start Guide - Hospital Management System Deployment

## Prerequisites

### For Kubernetes Backend
- Kubernetes cluster (local or cloud)
- Docker installed
- kubectl installed and configured
- Docker registry account (Docker Hub, ECR, GCR, etc.)

### For Ansible Frontend
- Ansible installed
- SSH access to target servers
- Ubuntu/Debian servers with sudo privileges
- Node.js LTS to be installed by Ansible

## 5-Minute Quick Start

### Backend Deployment (Kubernetes)

```bash
# 1. Navigate to backend directory
cd hospital-backend-main

# 2. Build and push Docker image
docker build -t your-registry/hospital-backend:v1.0.0 .
docker push your-registry/hospital-backend:v1.0.0

# 3. Update image in k8s/06-backend-deployment.yaml
# Change: image: hospital-backend:latest
# To: image: your-registry/hospital-backend:v1.0.0

# 4. Deploy all manifests
cd k8s
kubectl apply -f 01-namespace.yaml
kubectl apply -f 02-configmap.yaml
kubectl apply -f 03-secrets.yaml
kubectl apply -f 04-mysql-pvc.yaml
kubectl apply -f 05-mysql-deployment.yaml
# Wait for MySQL to be ready
kubectl wait --for=condition=ready pod -l app=mysql -n hospital --timeout=300s
kubectl apply -f 06-backend-deployment.yaml
kubectl apply -f 07-ingress.yaml
kubectl apply -f 08-hpa.yaml
kubectl apply -f 09-rbac.yaml

# 5. Verify
kubectl get pods -n hospital
kubectl get svc -n hospital
```

### Frontend Deployment (Ansible)

```bash
# 1. Navigate to frontend directory
cd hospital-frontend-main/ansible

# 2. Update inventory.ini with your server IPs
nano inventory.ini
# Edit: ansible_host: 192.168.1.100 (replace with your IPs)

# 3. Test connectivity
ansible all -i inventory.ini -m ping

# 4. Run deployment
chmod +x deploy.sh
./deploy.sh
# OR manually run:
# ansible-playbook deploy.yml -i inventory.ini -v

# 5. Verify
curl http://192.168.1.100
curl http://192.168.1.101
curl http://192.168.1.102
```

## Important Files to Customize

### Kubernetes
1. **k8s/03-secrets.yaml** - Update database credentials
2. **k8s/06-backend-deployment.yaml** - Update Docker image reference
3. **k8s/07-ingress.yaml** - Update domain names

### Ansible
1. **ansible/inventory.ini** - Update server IPs and SSH keys
2. **ansible/roles/hospital-frontend/templates/.env.j2** - Update backend URL
3. **ansible/roles/nginx/templates/hospital-frontend.conf.j2** - Update server names

## Common Commands

### Kubernetes
```bash
# View all resources
kubectl get all -n hospital

# View logs
kubectl logs -n hospital deployment/backend -f

# Port forward
kubectl port-forward -n hospital svc/backend-service 8080:80

# Scale
kubectl scale deployment backend --replicas=5 -n hospital

# Delete deployment
kubectl delete namespace hospital
```

### Ansible
```bash
# Check all hosts
ansible all -i inventory.ini -m ping

# Run playbook
ansible-playbook deploy.yml -i inventory.ini

# Run on specific host
ansible-playbook deploy.yml -i inventory.ini -l web1

# Gather facts
ansible all -i inventory.ini -m setup

# Run shell command on all hosts
ansible all -i inventory.ini -m shell -a "date"
```

## Troubleshooting

### Backend won't start
```bash
# Check logs
kubectl logs -n hospital deployment/backend

# Check if MySQL is ready
kubectl get pod -l app=mysql -n hospital

# Describe pod for events
kubectl describe pod <backend-pod-name> -n hospital
```

### Frontend won't deploy
```bash
# Check Ansible connectivity
ansible all -i inventory.ini -m ping

# Check SSH keys
ssh -i ~/.ssh/id_rsa ubuntu@192.168.1.100

# View Ansible logs
ansible-playbook deploy.yml -i inventory.ini -vvv
```

## Next Steps

1. Configure SSL/TLS certificates
2. Setup monitoring (Prometheus/Grafana for K8s, ELK for logs)
3. Configure backup strategies
4. Setup CI/CD pipelines
5. Configure auto-scaling policies

## Full Documentation

See `DEPLOYMENT_GUIDE.md` for complete documentation.
