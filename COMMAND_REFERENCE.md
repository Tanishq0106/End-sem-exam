# Hospital Management System - Command Reference

## Table of Contents
1. [Docker Commands](#docker-commands)
2. [Kubernetes Commands](#kubernetes-commands)
3. [Ansible Commands](#ansible-commands)
4. [Debugging Commands](#debugging-commands)
5. [Maintenance Commands](#maintenance-commands)

---

## Docker Commands

### Building Images

```bash
# Build backend image
cd hospital-backend-main
docker build -t hospital-backend:v1.0.0 .

# Build with build args
docker build -t hospital-backend:v1.0.0 \
  --build-arg BUILD_DATE=$(date -u +'%Y-%m-%dT%H:%M:%SZ') .

# Build frontend image
cd hospital-frontend-main
docker build -t hospital-frontend:v1.0.0 .

# List images
docker images
docker images | grep hospital
```

### Registry Operations

```bash
# Login to Docker registry
docker login
docker login gcr.io
docker login your-registry.azurecr.io

# Tag image for registry
docker tag hospital-backend:v1.0.0 your-registry/hospital-backend:v1.0.0

# Push to registry
docker push your-registry/hospital-backend:v1.0.0
docker push your-registry/hospital-frontend:v1.0.0

# Pull from registry
docker pull your-registry/hospital-backend:v1.0.0

# Search for images
docker search hospital
```

### Docker Compose

```bash
# Start services
docker-compose up
docker-compose up -d

# Stop services
docker-compose down
docker-compose down -v  # Remove volumes too

# View logs
docker-compose logs
docker-compose logs -f backend
docker-compose logs frontend -n 50

# Restart service
docker-compose restart backend
docker-compose restart

# Execute command in container
docker-compose exec backend /bin/bash
docker-compose exec mysql mysql -u root -p

# View running containers
docker-compose ps
```

### Container Operations

```bash
# List containers
docker ps
docker ps -a

# View logs
docker logs container-name
docker logs -f container-name  # Follow logs
docker logs --tail 100 container-name

# Execute command
docker exec -it container-name /bin/bash
docker exec container-name curl http://localhost:8081/health

# Stop/start container
docker stop container-name
docker start container-name
docker restart container-name

# Remove container
docker rm container-name

# View resource usage
docker stats
docker stats container-name
```

---

## Kubernetes Commands

### Cluster Management

```bash
# Check cluster info
kubectl cluster-info
kubectl get nodes
kubectl get nodes -o wide

# Namespaces
kubectl get ns
kubectl create ns hospital
kubectl delete ns hospital

# Context switching
kubectl config get-contexts
kubectl config use-context docker-desktop
```

### Deployment Operations

```bash
# View all resources in namespace
kubectl get all -n hospital

# Deployments
kubectl get deployments -n hospital
kubectl describe deployment backend -n hospital
kubectl delete deployment backend -n hospital

# Pods
kubectl get pods -n hospital
kubectl get pods -n hospital -o wide
kubectl describe pod pod-name -n hospital
kubectl delete pod pod-name -n hospital

# Services
kubectl get svc -n hospital
kubectl describe svc backend-service -n hospital
```

### Logs and Debugging

```bash
# View logs
kubectl logs -n hospital deployment/backend
kubectl logs -n hospital deployment/backend -f  # Follow
kubectl logs -n hospital pod-name --all-containers=true
kubectl logs -n hospital deployment/backend --tail=100
kubectl logs -n hospital deployment/backend --timestamps=true

# Previous pod logs (if crashed)
kubectl logs -n hospital pod-name --previous

# Exec into pod
kubectl exec -it pod-name -n hospital /bin/bash
kubectl exec pod-name -n hospital -- curl http://localhost:8081/health
```

### Deployment Management

```bash
# Apply manifests
kubectl apply -f deploy.yaml
kubectl apply -f deploy.yaml -n hospital
kubectl apply -f *.yaml

# Update image
kubectl set image deployment/backend \
  backend=new-registry/hospital-backend:v2 -n hospital

# Scale deployment
kubectl scale deployment backend --replicas=5 -n hospital

# Rollout status
kubectl rollout status deployment/backend -n hospital

# Rollback to previous version
kubectl rollout undo deployment/backend -n hospital

# View rollout history
kubectl rollout history deployment/backend -n hospital

# Restart deployment
kubectl rollout restart deployment/backend -n hospital
```

### ConfigMaps and Secrets

```bash
# ConfigMaps
kubectl get configmap -n hospital
kubectl describe configmap hospital-backend-config -n hospital
kubectl create configmap myconfig --from-file=config.yaml -n hospital
kubectl delete configmap hospital-backend-config -n hospital

# Secrets
kubectl get secret -n hospital
kubectl describe secret hospital-backend-secrets -n hospital
kubectl create secret generic mysecret --from-literal=db-password=password -n hospital
kubectl delete secret hospital-backend-secrets -n hospital

# View secret values (base64 decoded)
kubectl get secret hospital-backend-secrets -n hospital -o jsonpath='{.data.SPRING_DATASOURCE_PASSWORD}' | base64 -d
```

### Port Forwarding and Access

```bash
# Port forward to pod
kubectl port-forward -n hospital pod/backend-pod-name 8080:8081

# Port forward to service
kubectl port-forward -n hospital svc/backend-service 8080:80

# Access in browser
# http://localhost:8080

# Run temporary pod
kubectl run -it --image=busybox alpine -n hospital /bin/sh
kubectl run -it --image=nginx nginx -n hospital

# Proxy to API server
kubectl proxy
# Access at: http://localhost:8001
```

### Storage

```bash
# PVC (Persistent Volume Claim)
kubectl get pvc -n hospital
kubectl describe pvc mysql-pvc -n hospital
kubectl get pv

# Resize PVC
kubectl patch pvc mysql-pvc -p '{"spec":{"resources":{"requests":{"storage":"20Gi"}}}}' -n hospital
```

### Scaling and Autoscaling

```bash
# Manual scaling
kubectl scale deployment backend --replicas=5 -n hospital

# Horizontal Pod Autoscaler
kubectl get hpa -n hospital
kubectl describe hpa backend-hpa -n hospital
kubectl autoscale deployment backend --min=2 --max=5 --cpu-percent=70 -n hospital
kubectl delete hpa backend-hpa -n hospital
```

### Events and Monitoring

```bash
# View events
kubectl get events -n hospital
kubectl get events -n hospital --sort-by='.lastTimestamp'

# Resource usage
kubectl top nodes
kubectl top pods -n hospital
kubectl describe nodes

# CPU and memory requests/limits
kubectl describe node node-name
```

### Networking

```bash
# Services
kubectl get svc -n hospital

# Ingress
kubectl get ingress -n hospital
kubectl describe ingress hospital-ingress -n hospital
kubectl delete ingress hospital-ingress -n hospital

# Network policies
kubectl get networkpolicies -n hospital
```

---

## Ansible Commands

### Inventory and Connectivity

```bash
# Check connectivity
ansible all -i inventory.ini -m ping

# Get facts about hosts
ansible all -i inventory.ini -m setup
ansible all -i inventory.ini -m setup -a "filter=ansible_os_family"

# List hosts
ansible all -i inventory.ini --list-hosts
ansible web_servers -i inventory.ini --list-hosts

# Check specific host
ansible web1 -i inventory.ini -m ping
```

### Running Playbooks

```bash
# Run playbook
ansible-playbook deploy.yml -i inventory.ini

# Run with verbose output
ansible-playbook deploy.yml -i inventory.ini -v
ansible-playbook deploy.yml -i inventory.ini -vv
ansible-playbook deploy.yml -i inventory.ini -vvv  # Most verbose

# Run specific tags
ansible-playbook deploy.yml -i inventory.ini --tags="nodejs"

# Skip specific tags
ansible-playbook deploy.yml -i inventory.ini --skip-tags="nginx"

# Run on specific host
ansible-playbook deploy.yml -i inventory.ini -l web1
ansible-playbook deploy.yml -i inventory.ini -l "web1,web2"

# Dry run (check mode)
ansible-playbook deploy.yml -i inventory.ini -C
ansible-playbook deploy.yml -i inventory.ini --check

# Step through playbook
ansible-playbook deploy.yml -i inventory.ini --step
```

### Ad-hoc Commands

```bash
# Execute command
ansible all -i inventory.ini -m shell -a "date"
ansible web_servers -i inventory.ini -m shell -a "uptime"

# Copy file
ansible all -i inventory.ini -m copy -a "src=/local/path dest=/remote/path"

# File operations
ansible all -i inventory.ini -m file -a "path=/path state=directory mode=0755"
ansible all -i inventory.ini -m file -a "path=/path state=absent"

# Package management
ansible all -i inventory.ini -m apt -a "name=vim state=present"
ansible all -i inventory.ini -m apt -a "name=* state=latest"

# Service management
ansible all -i inventory.ini -m systemd -a "name=nginx state=started enabled=yes"
ansible all -i inventory.ini -m systemd -a "name=hospital-frontend state=restarted"

# User/group management
ansible all -i inventory.ini -m user -a "name=hospital shell=/bin/bash state=present"

# Cron jobs
ansible all -i inventory.ini -m cron -a "name='Daily backup' minute=0 hour=2 job='/usr/local/bin/backup.sh'"
```

### Service Management

```bash
# Check service status
ansible all -i inventory.ini -m systemd_info -a "filter=hospital-frontend"
ansible all -i inventory.ini -m systemd_info -a "filter=nginx"

# Start/stop service
ansible all -i inventory.ini -m systemd -a "name=hospital-frontend state=started"
ansible all -i inventory.ini -m systemd -a "name=hospital-frontend state=stopped"
ansible all -i inventory.ini -m systemd -a "name=hospital-frontend state=restarted"
ansible all -i inventory.ini -m systemd -a "name=hospital-frontend state=reloaded"

# Enable/disable service
ansible all -i inventory.ini -m systemd -a "name=hospital-frontend enabled=yes"
ansible all -i inventory.ini -m systemd -a "name=hospital-frontend enabled=no"
```

### Log and Monitoring

```bash
# View logs
ansible all -i inventory.ini -m shell -a "journalctl -u hospital-frontend -n 50"
ansible all -i inventory.ini -m shell -a "journalctl -u hospital-frontend -f"  # Follow

# Specific host logs
ansible web1 -i inventory.ini -m shell -a "journalctl -u hospital-frontend -n 100"

# System logs
ansible all -i inventory.ini -m shell -a "dmesg | tail -20"

# Application logs
ansible all -i inventory.ini -m shell -a "tail -100 /var/log/application.log"
```

### Debugging

```bash
# Debug module (print variables)
ansible all -i inventory.ini -m debug -a "msg={{ inventory_hostname }}"

# Gather specific facts
ansible all -i inventory.ini -m setup -a "filter=ansible_default_ipv4"

# Check syntax
ansible-playbook deploy.yml --syntax-check -i inventory.ini
```

---

## Debugging Commands

### Kubernetes Debugging

```bash
# Describe pod for events
kubectl describe pod pod-name -n hospital

# Check events
kubectl get events -n hospital --sort-by='.lastTimestamp'

# Check node status
kubectl describe node node-name

# Check kubelet logs (on node)
sudo journalctl -u kubelet -n 50

# Debug pod
kubectl run -it --image=busybox debug --overrides='{"spec":{"nodeSelector":{"kubernetes.io/hostname":"node-name"}}}' -n hospital

# Get resource YAML
kubectl get pod pod-name -n hospital -o yaml

# Exec and inspect
kubectl exec -it pod-name -n hospital -- /bin/sh
```

### Ansible Debugging

```bash
# Increase verbosity
ansible-playbook deploy.yml -i inventory.ini -vvv

# Show all facts
ansible all -i inventory.ini -m setup

# Register variable output
# Add to playbook: register: result
#                  debug: msg="{{ result }}"

# Print specific variable
ansible all -i inventory.ini -m debug -a "msg={{ hostvars[inventory_hostname] }}"

# Check variable precedence
ansible-playbook deploy.yml -i inventory.ini --extra-vars "var_name=value" -vvv
```

---

## Maintenance Commands

### Backup Operations

```bash
# Backup database
kubectl exec -n hospital deployment/mysql -- \
  mysqldump -u root -p -A > backup.sql

# Backup with timestamp
kubectl exec -n hospital deployment/mysql -- \
  mysqldump -u root -p -A > backup_$(date +%Y%m%d_%H%M%S).sql

# Restore database
kubectl exec -i -n hospital deployment/mysql -- \
  mysql -u root -p < backup.sql

# Backup PVC data
kubectl exec -n hospital deployment/mysql -- \
  tar czf - /var/lib/mysql | gzip > mysql_data_backup.tar.gz
```

### Cleanup Operations

```bash
# Delete failed pods
kubectl delete pods --field-selector=status.phase=Failed -n hospital

# Delete evicted pods
kubectl delete pods --field-selector=status.phase=Evicted -n hospital

# Clean unused resources
kubectl delete pvc -n hospital --all  # WARNING: Delete data!

# Prune docker images
docker image prune
docker image prune -a

# Prune unused volumes
docker volume prune
```

### Updates and Upgrades

```bash
# Update deployment image
kubectl set image deployment/backend \
  backend=new-image:v2 -n hospital --record

# Check update history
kubectl rollout history deployment/backend -n hospital

# Rollback to previous version
kubectl rollout undo deployment/backend -n hospital

# Rollback to specific revision
kubectl rollout undo deployment/backend --to-revision=2 -n hospital
```

### Performance Tuning

```bash
# Check resource usage
kubectl top nodes
kubectl top pods -n hospital

# Monitor resources in real-time
watch -n 1 'kubectl top pods -n hospital'

# Check HPA metrics
kubectl get hpa -n hospital --watch

# Check limits
kubectl describe limits -n hospital
```

---

## Useful One-Liners

### Kubernetes One-Liners

```bash
# Get all pod IPs
kubectl get pods -n hospital -o wide | awk '{print $6}'

# Delete all pods in namespace
kubectl delete all --all -n hospital

# Watch deployment status
kubectl get deployment -n hospital -w

# Scale all deployments
kubectl scale --all deployments --replicas=2 -n hospital

# Get pod by node
kubectl get pods -n hospital -o wide | grep node-name

# Pod usage sorted by CPU
kubectl top pods -n hospital --sort-by=cpu

# Pod usage sorted by memory
kubectl top pods -n hospital --sort-by=memory

# Forward multiple ports
for port in 8080 8081 3306; do kubectl port-forward -n hospital svc/backend-service $port:$port & done
```

### Ansible One-Liners

```bash
# Run command on all hosts
ansible all -i inventory.ini -m shell -a "date && whoami"

# Get IP addresses
ansible all -i inventory.ini -m setup -a "filter=ansible_default_ipv4" | grep address

# Parallel execution with specific forks
ansible all -i inventory.ini -m shell -a "long-running-command" -f 1

# Run with increased timeout
ansible all -i inventory.ini -m shell -a "command" -e ansible_command_timeout=600

# Copy to all hosts
ansible all -i inventory.ini -m copy -a "src=file.txt dest=/tmp/"

# Gather distribution info
ansible all -i inventory.ini -m setup -a "filter=ansible_distribution*"
```

---

## Environment Variables

### Kubernetes

```bash
# Set namespace for kubectl
export KUBECONFIG=~/.kube/config
kubectl config set-context --current --namespace=hospital

# Kubernetes host and auth
export KUBERNETES_MASTER=https://master-ip:6443
export KUBECONFIG=/path/to/kubeconfig
```

### Ansible

```bash
# Ansible variables
export ANSIBLE_INVENTORY=./inventory.ini
export ANSIBLE_HOST_KEY_CHECKING=False
export ANSIBLE_BECOME=True
export ANSIBLE_BECOME_METHOD=sudo
export ANSIBLE_BECOME_USER=root

# Verbosity
export ANSIBLE_DEBUG=True
export ANSIBLE_VERBOSITY=4
```

### Docker

```bash
# Registry credentials
export DOCKER_USERNAME=your-username
export DOCKER_PASSWORD=your-password

# Docker host
export DOCKER_HOST=unix:///var/run/docker.sock
```

---

## Quick Reference Matrix

| Task | Kubernetes | Ansible |
|------|-----------|---------|
| Check status | `kubectl get all -n hospital` | `ansible all -i inventory.ini -m ping` |
| View logs | `kubectl logs -f deployment/backend -n hospital` | `ansible all -i inventory.ini -m shell -a "journalctl -u hospital-frontend -f"` |
| Restart service | `kubectl rollout restart deployment/backend -n hospital` | `ansible all -i inventory.ini -m systemd -a "name=hospital-frontend state=restarted"` |
| Scale | `kubectl scale deployment backend --replicas=5 -n hospital` | N/A (use load balancer) |
| Update image | `kubectl set image deployment/backend backend=new:v2 -n hospital` | N/A (redeploy) |

---

**Last Updated**: November 17, 2025
