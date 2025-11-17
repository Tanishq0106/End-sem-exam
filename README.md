# Hospital Management System - Deployment Documentation Index

## 📋 Documentation Files

### Getting Started
1. **[QUICK_START.md](QUICK_START.md)** - 5-minute quick start guide
   - Prerequisites checklist
   - Step-by-step deployment for both backend and frontend
   - Common commands reference
   - Troubleshooting tips

2. **[DEPLOYMENT_SETUP_SUMMARY.md](DEPLOYMENT_SETUP_SUMMARY.md)** - Complete setup overview
   - What was created
   - Directory structure
   - Getting started options
   - Key features
   - Customization checklist
   - Common scenarios

### Comprehensive Guides
3. **[DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)** - Complete deployment guide (300+ lines)
   - Prerequisites (tools, cluster, servers, SSH keys)
   - Backend deployment on Kubernetes (6 steps)
   - Frontend deployment with Ansible (4 steps)
   - Network configuration
   - Environment setup
   - Troubleshooting section
   - Performance tuning
   - Scaling strategies
   - Backup & recovery
   - Security best practices

4. **[COMMAND_REFERENCE.md](COMMAND_REFERENCE.md)** - Command reference guide
   - Docker commands
   - Kubernetes commands
   - Ansible commands
   - Debugging commands
   - Maintenance commands
   - One-liners
   - Quick reference matrix

### Operational Checklists
5. **[DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md)** - Pre/post deployment checklist
   - Pre-deployment items
   - Backend deployment steps
   - Frontend deployment steps
   - Post-deployment tasks
   - Troubleshooting checklist
   - Performance optimization
   - Scaling & capacity planning
   - Maintenance schedule

---

## 📁 Project Structure

```
HMS/
├── README.md (this file)
├── QUICK_START.md
├── DEPLOYMENT_GUIDE.md
├── DEPLOYMENT_SETUP_SUMMARY.md
├── DEPLOYMENT_CHECKLIST.md
├── COMMAND_REFERENCE.md
├── docker-compose.yml          ← Local testing
├── docker-compose-init.sql      ← Database schema
├── nginx.conf                   ← Reverse proxy config
│
├── hospital-backend-main/
│   ├── Dockerfile
│   ├── pom.xml
│   ├── src/
│   ├── deploy-k8s.sh           ← Automated deployment script
│   ├── k8s-ops.sh              ← Operations utilities
│   └── k8s/                     ← Kubernetes manifests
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
    ├── Dockerfile
    ├── package.json
    ├── vite.config.js
    ├── src/
    └── ansible/
        ├── inventory.ini        ← Customize with server IPs
        ├── ansible.cfg
        ├── deploy.yml           ← Main playbook
        ├── deploy.sh            ← Automated deployment script
        ├── ops.sh               ← Operations utilities
        └── roles/
            ├── common/
            ├── nodejs/
            ├── hospital-frontend/
            └── nginx/
```

---

## 🚀 Quick Navigation

### For First-Time Users
1. Start with: [QUICK_START.md](QUICK_START.md)
2. Test locally: `docker-compose up`
3. Then read: [DEPLOYMENT_SETUP_SUMMARY.md](DEPLOYMENT_SETUP_SUMMARY.md)

### For Backend Deployment
1. Prerequisites: [DEPLOYMENT_GUIDE.md - Prerequisites](DEPLOYMENT_GUIDE.md#prerequisites)
2. Steps: [DEPLOYMENT_GUIDE.md - Backend Deployment](DEPLOYMENT_GUIDE.md#backend-deployment-kubernetes)
3. Commands: [COMMAND_REFERENCE.md - Kubernetes](COMMAND_REFERENCE.md#kubernetes-commands)
4. Troubleshooting: [DEPLOYMENT_GUIDE.md - Troubleshooting](DEPLOYMENT_GUIDE.md#troubleshooting)

### For Frontend Deployment
1. Prerequisites: [DEPLOYMENT_GUIDE.md - Prerequisites](DEPLOYMENT_GUIDE.md#prerequisites)
2. Steps: [DEPLOYMENT_GUIDE.md - Frontend Deployment](DEPLOYMENT_GUIDE.md#frontend-deployment-ansible)
3. Commands: [COMMAND_REFERENCE.md - Ansible](COMMAND_REFERENCE.md#ansible-commands)
4. Troubleshooting: [DEPLOYMENT_GUIDE.md - Troubleshooting](DEPLOYMENT_GUIDE.md#troubleshooting)

### For Operations & Maintenance
1. Monitoring: [DEPLOYMENT_GUIDE.md - Monitoring](DEPLOYMENT_GUIDE.md#monitoring--maintenance)
2. Commands: [COMMAND_REFERENCE.md](COMMAND_REFERENCE.md)
3. Checklist: [DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md)

---

## ⚡ Most Important Files to Customize

### Before Kubernetes Deployment
- [ ] `hospital-backend-main/k8s/03-secrets.yaml` - Database passwords
- [ ] `hospital-backend-main/k8s/06-backend-deployment.yaml` - Docker image reference
- [ ] `hospital-backend-main/k8s/07-ingress.yaml` - Domain names

### Before Ansible Deployment
- [ ] `hospital-frontend-main/ansible/inventory.ini` - Server IPs and SSH keys
- [ ] `hospital-frontend-main/ansible/roles/hospital-frontend/templates/.env.j2` - Backend URL
- [ ] `hospital-frontend-main/ansible/roles/nginx/templates/hospital-frontend.conf.j2` - Server names

---

## 📊 Deployment Architecture

### Backend (Kubernetes)
```
Internet → Ingress (TLS) → LoadBalancer Service → Backend Pods (2-5)
                                                   ↓
                                              MySQL Pod
```

### Frontend (Ansible)
```
Load Balancer → web1 (Nginx + Node.js) ─┐
                web2 (Nginx + Node.js) ─┼→ Backend API
                web3 (Nginx + Node.js) ─┘
```

---

## 🔧 Automation Scripts

### Backend Deployment Script
```bash
cd hospital-backend-main
chmod +x deploy-k8s.sh
./deploy-k8s.sh
```

### Frontend Deployment Script
```bash
cd hospital-frontend-main/ansible
chmod +x deploy.sh
./deploy.sh
```

### Operations Scripts
```bash
# Backend operations
cd hospital-backend-main
chmod +x k8s-ops.sh
./k8s-ops.sh

# Frontend operations
cd hospital-frontend-main/ansible
chmod +x ops.sh
./ops.sh
```

---

## 📚 Reference Tables

### Services Deployed
| Component | Technology | Port | Status |
|-----------|-----------|------|--------|
| Backend API | Spring Boot | 8081 | Kubernetes |
| Frontend | React + Vite | 3000 | Ansible |
| Database | MySQL 8.0 | 3306 | Kubernetes |
| Web Server | Nginx | 80/443 | Ansible |
| Reverse Proxy | Nginx | 80 | Docker Compose |

### Technology Stack
| Layer | Technology | Version |
|-------|-----------|---------|
| Backend | Spring Boot | 3.4.10 |
| Database | MySQL | 8.0.35 |
| Frontend | React | 19.1.1 |
| Runtime | Node.js | 20.x LTS |
| Orchestration | Kubernetes | 1.24+ |
| Configuration | Ansible | 2.9+ |

### Key Ports
| Service | Port | Protocol | Internal/External |
|---------|------|----------|-------------------|
| Backend API | 8081 | HTTP | Internal |
| Frontend | 3000 | HTTP | Internal |
| MySQL | 3306 | TCP | Internal |
| Nginx (HTTP) | 80 | HTTP | External |
| Nginx (HTTPS) | 443 | HTTPS | External |
| Ingress | 80/443 | HTTP/HTTPS | External |

---

## ✅ Pre-Deployment Checklist

Essential items before deploying:

### Environment
- [ ] Kubernetes cluster ready (or Docker Desktop with K8s enabled)
- [ ] Ansible installed on control node
- [ ] Docker installed and authenticated to registry
- [ ] SSH keys generated and distributed

### Configuration
- [ ] Database credentials updated
- [ ] Image registry credentials configured
- [ ] Server IPs updated in Ansible inventory
- [ ] Domain names configured (if applicable)

### Security
- [ ] SSL/TLS certificates ready
- [ ] SSH keys properly protected
- [ ] Firewall rules planned
- [ ] Backup strategy defined

---

## 🐛 Troubleshooting Quick Links

### Backend Issues
| Problem | Solution |
|---------|----------|
| Pod won't start | [See Debugging Commands](COMMAND_REFERENCE.md#kubernetes-debugging) |
| Database connection error | Check secrets: `kubectl get secret -n hospital` |
| Out of memory | Increase resource limits in `06-backend-deployment.yaml` |
| High latency | Check HPA status: `kubectl get hpa -n hospital` |

### Frontend Issues
| Problem | Solution |
|---------|----------|
| Deployment failed | Check connectivity: `ansible all -i inventory.ini -m ping` |
| Service won't start | View logs: `ansible all -i inventory.ini -m shell -a "journalctl -u hospital-frontend"` |
| High memory usage | Reduce PM2 instances in `ecosystem.config.js.j2` |
| Nginx errors | Check configuration: `ansible all -i inventory.ini -m shell -a "nginx -t"` |

See [DEPLOYMENT_GUIDE.md#troubleshooting](DEPLOYMENT_GUIDE.md#troubleshooting) for detailed solutions.

---

## 🔄 Common Workflows

### Local Testing
```bash
docker-compose up
# Test at http://localhost:3000
docker-compose down
```

### Full Stack Kubernetes
```bash
cd hospital-backend-main
./deploy-k8s.sh
kubectl wait --for=condition=ready pod -l app=backend -n hospital --timeout=300s
# Backend ready at LoadBalancer endpoint
```

### Multi-Server Frontend
```bash
cd hospital-frontend-main/ansible
./deploy.sh
# Frontend deployed to all servers in inventory
```

### Combined Deployment
```bash
# Deploy backend to Kubernetes
cd hospital-backend-main && ./deploy-k8s.sh
# Deploy frontend to Ansible servers
cd ../hospital-frontend-main/ansible && ./deploy.sh
```

---

## 📞 Support Resources

### Documentation
- [Kubernetes Docs](https://kubernetes.io/docs/)
- [Ansible Docs](https://docs.ansible.com/)
- [Spring Boot Docs](https://spring.io/projects/spring-boot/)
- [React Docs](https://react.dev/)

### Tools
- [kubectl Documentation](https://kubernetes.io/docs/reference/kubectl/)
- [Ansible Module Index](https://docs.ansible.com/ansible/latest/collections/index.html)
- [Docker CLI Reference](https://docs.docker.com/engine/reference/commandline/)

### Community
- Kubernetes Slack: https://kubernetes.slack.com
- Ansible Community: https://www.ansible.com/community
- Stack Overflow: Tag your questions with `kubernetes`, `ansible`, `docker`

---

## 📝 Document Versions

| Document | Version | Last Updated | Status |
|----------|---------|-------------|--------|
| QUICK_START.md | 1.0 | Nov 17, 2025 | ✓ Complete |
| DEPLOYMENT_GUIDE.md | 1.0 | Nov 17, 2025 | ✓ Complete |
| DEPLOYMENT_SETUP_SUMMARY.md | 1.0 | Nov 17, 2025 | ✓ Complete |
| DEPLOYMENT_CHECKLIST.md | 1.0 | Nov 17, 2025 | ✓ Complete |
| COMMAND_REFERENCE.md | 1.0 | Nov 17, 2025 | ✓ Complete |

---

## 🎯 Next Steps

1. **Read**: Start with [QUICK_START.md](QUICK_START.md) or [DEPLOYMENT_SETUP_SUMMARY.md](DEPLOYMENT_SETUP_SUMMARY.md)
2. **Test**: Run `docker-compose up` for local testing
3. **Plan**: Review deployment architecture and customize configuration
4. **Deploy**: Follow [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) for step-by-step instructions
5. **Verify**: Use [DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md) to verify each step
6. **Operate**: Reference [COMMAND_REFERENCE.md](COMMAND_REFERENCE.md) for day-to-day operations

---

## 📞 Questions or Issues?

1. Check [DEPLOYMENT_GUIDE.md#troubleshooting](DEPLOYMENT_GUIDE.md#troubleshooting)
2. Review [COMMAND_REFERENCE.md](COMMAND_REFERENCE.md) for relevant commands
3. Consult [DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md) for verification steps
4. Search official documentation for the relevant technology (Kubernetes, Ansible, Docker)

---

**Last Updated**: November 17, 2025
**Status**: Ready for Production Deployment ✓
**All Documentation Complete**: ✓
**All Deployment Files Ready**: ✓
**All Automation Scripts Ready**: ✓
