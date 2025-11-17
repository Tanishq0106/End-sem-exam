# Deployment Checklist

## Pre-Deployment

### Environment Setup
- [ ] Kubernetes cluster installed and running
- [ ] kubectl configured and authenticated
- [ ] Ansible installed on control machine
- [ ] Docker installed and authenticated to registry
- [ ] SSH keys generated and distributed to target servers
- [ ] DNS records configured (if needed)

### Credentials & Security
- [ ] Docker registry credentials configured
- [ ] SSH keys copied to all frontend servers
- [ ] Database passwords updated in `k8s/03-secrets.yaml`
- [ ] Application secrets configured
- [ ] SSL certificates ready (if using HTTPS)

### Configuration Files Updated
- [ ] `k8s/03-secrets.yaml` - Database credentials
- [ ] `k8s/06-backend-deployment.yaml` - Docker image reference
- [ ] `k8s/07-ingress.yaml` - Domain names
- [ ] `ansible/inventory.ini` - Server IPs and SSH key paths
- [ ] `ansible/roles/hospital-frontend/templates/.env.j2` - Backend URL
- [ ] Backend `application.properties` - Production settings
- [ ] Frontend environment variables

### Network Configuration
- [ ] Firewall rules configured
- [ ] Ports open: 80, 443, 3306, 8081
- [ ] Network connectivity verified between servers
- [ ] Load balancer configured (if applicable)
- [ ] DNS propagated (if using domain names)

---

## Kubernetes Backend Deployment

### Building & Pushing Image
- [ ] Dockerfile reviewed
- [ ] Docker image built successfully
- [ ] Image tested locally
- [ ] Image pushed to registry
- [ ] Image pull secrets configured (if private registry)

### Applying Manifests
- [ ] Namespace created (`01-namespace.yaml`)
- [ ] ConfigMap applied (`02-configmap.yaml`)
- [ ] Secrets applied (`03-secrets.yaml`)
- [ ] PVCs created (`04-mysql-pvc.yaml`)
- [ ] MySQL deployed (`05-mysql-deployment.yaml`)
- [ ] MySQL health verified
- [ ] Backend deployed (`06-backend-deployment.yaml`)
- [ ] Service created (`07-ingress.yaml`)
- [ ] HPA configured (`08-hpa.yaml`)
- [ ] RBAC applied (`09-rbac.yaml`)

### Verification
- [ ] All pods running (`kubectl get pods -n hospital`)
- [ ] Services created (`kubectl get svc -n hospital`)
- [ ] Ingress configured (`kubectl get ingress -n hospital`)
- [ ] Backend responding (`curl http://backend-service`)
- [ ] Database connection working
- [ ] HPA status active (`kubectl get hpa -n hospital`)

### Testing
- [ ] Health check endpoint responding
- [ ] API endpoints functional
- [ ] Database queries working
- [ ] Multi-pod load balancing working
- [ ] Failover tested (pod deletion)

---

## Ansible Frontend Deployment

### Preparation
- [ ] Inventory file updated with server IPs
- [ ] SSH keys configured correctly
- [ ] Connectivity verified (`ansible all -m ping`)
- [ ] Ansible playbook syntax valid
- [ ] Roles reviewed for correctness

### Running Playbook
- [ ] Common role executed (system setup, firewall)
- [ ] Node.js installed and verified
- [ ] Repository cloned successfully
- [ ] Dependencies installed
- [ ] Application built successfully
- [ ] PM2 configured
- [ ] Systemd services created
- [ ] Nginx configured

### Verification
- [ ] All services running on all hosts
- [ ] Frontend accessible from browser
- [ ] Nginx reverse proxy working
- [ ] Backend connectivity verified
- [ ] SSL certificates installed (if applicable)
- [ ] Logs showing no errors

### Testing
- [ ] Frontend loads correctly
- [ ] API calls working
- [ ] Page refresh works
- [ ] Multi-host load balancing working
- [ ] Service restart functional

---

## Post-Deployment Checks

### Monitoring
- [ ] Prometheus collecting metrics
- [ ] Grafana dashboards configured
- [ ] Alerts configured
- [ ] Log aggregation working

### Backups
- [ ] Database backup running
- [ ] Backup storage configured
- [ ] Backup restoration tested
- [ ] Backup retention policy set

### Security
- [ ] SSL/TLS certificates valid
- [ ] Firewall rules enforced
- [ ] Network policies applied
- [ ] Secret rotation scheduled
- [ ] Audit logging enabled

### Documentation
- [ ] Deployment documented
- [ ] Credentials securely stored
- [ ] Runbooks created
- [ ] Incident response plan ready

---

## Troubleshooting Checklist

### If Backend Won't Deploy
- [ ] Check pod status: `kubectl describe pod <pod-name> -n hospital`
- [ ] Check logs: `kubectl logs -n hospital deployment/backend`
- [ ] Verify image exists: `docker pull <image-name>`
- [ ] Check resource availability: `kubectl top nodes`
- [ ] Verify secrets created: `kubectl get secret -n hospital`

### If Frontend Won't Deploy
- [ ] Check connectivity: `ansible all -i inventory.ini -m ping`
- [ ] Check SSH keys: `ssh -i ~/.ssh/id_rsa ubuntu@<ip>`
- [ ] Check logs: `ansible all -i inventory.ini -m shell -a "journalctl -u hospital-frontend -n 100"`
- [ ] Check disk space: `ansible all -i inventory.ini -m shell -a "df -h"`
- [ ] Check service status: `ansible all -i inventory.ini -m systemd_info -a "filter=hospital-frontend"`

### If Services Won't Communicate
- [ ] Check network connectivity
- [ ] Verify DNS resolution
- [ ] Check firewall rules
- [ ] Verify service endpoints
- [ ] Check application logs

---

## Performance Optimization

### Backend (Kubernetes)
- [ ] Database indexes created
- [ ] Query optimization completed
- [ ] Connection pooling configured
- [ ] Caching implemented
- [ ] HPA thresholds tuned
- [ ] Resource limits optimized

### Frontend (Ansible)
- [ ] Asset compression enabled (gzip)
- [ ] Browser caching configured
- [ ] CDN integration tested
- [ ] Node.js heap size optimized
- [ ] Database query optimization
- [ ] Load balancer health checks configured

---

## Scaling & Capacity Planning

### Backend
- [ ] Load testing completed
- [ ] HPA scaling tested
- [ ] Database capacity verified
- [ ] Storage capacity planned
- [ ] Network capacity adequate

### Frontend
- [ ] Load tested with multiple concurrent users
- [ ] Server capacity adequate
- [ ] Network bandwidth sufficient
- [ ] Nginx connection limits set
- [ ] Node.js memory limits configured

---

## Maintenance Schedule

### Daily
- [ ] Monitor application logs
- [ ] Check resource utilization
- [ ] Verify all services running

### Weekly
- [ ] Review security logs
- [ ] Check backup completion
- [ ] Test failover procedures
- [ ] Update packages (if applicable)

### Monthly
- [ ] Performance review
- [ ] Capacity planning analysis
- [ ] Security assessment
- [ ] Disaster recovery drill

### Quarterly
- [ ] Major version updates
- [ ] Architecture review
- [ ] Cost optimization analysis
- [ ] Security audit

---

## Sign-Off

| Role | Name | Date | Signature |
|------|------|------|-----------|
| DevOps Lead | ______________ | __________ | ______________ |
| Backend Engineer | ______________ | __________ | ______________ |
| Frontend Engineer | ______________ | __________ | ______________ |
| Operations Manager | ______________ | __________ | ______________ |

---

## Notes & Issues

```
Issue #1: 
Description: _____________________________________
Resolution: _____________________________________
Date Resolved: ___________________________________

Issue #2:
Description: _____________________________________
Resolution: _____________________________________
Date Resolved: ___________________________________
```

---

## Deployment Summary

**Backend (Kubernetes)**
- Image: ________________________
- Registry: ____________________
- Cluster: _____________________
- Namespace: hospital
- Replicas: 2-5
- Status: ✓ Deployed

**Frontend (Ansible)**
- Servers: ____________________
- Environment: _________________
- Node Version: 20.x LTS
- Status: ✓ Deployed

**Database**
- Instance: ____________________
- Version: MySQL 8.0
- Backup: ____________________
- Status: ✓ Running

---

**Deployment Date**: ________________
**Deployed By**: ____________________
**Next Review**: ____________________
