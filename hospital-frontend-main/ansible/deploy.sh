#!/bin/bash

# Hospital Management System - Ansible Deployment Script
# This script automates the deployment of frontend using Ansible

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
print_header() {
    echo -e "${GREEN}======================================${NC}"
    echo -e "${GREEN}$1${NC}"
    echo -e "${GREEN}======================================${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_step() {
    echo -e "${BLUE}→ $1${NC}"
}

# Check prerequisites
check_prerequisites() {
    print_header "Checking Prerequisites"
    
    # Check ansible
    if ! command -v ansible &> /dev/null; then
        print_error "Ansible not installed"
        echo "Install from: https://docs.ansible.com/ansible/latest/installation_guide/index.html"
        exit 1
    fi
    print_success "Ansible installed ($(ansible --version | head -n1))"
    
    # Check ssh
    if ! command -v ssh &> /dev/null; then
        print_error "SSH not installed"
        exit 1
    fi
    print_success "SSH installed"
    
    # Check for inventory file
    if [ ! -f "inventory.ini" ]; then
        print_error "inventory.ini not found in current directory"
        exit 1
    fi
    print_success "Inventory file found"
}

# Test connectivity
test_connectivity() {
    print_header "Testing Connectivity"
    
    print_info "Pinging all hosts..."
    if ansible all -i inventory.ini -m ping; then
        print_success "All hosts are reachable"
    else
        print_error "Failed to connect to some hosts"
        exit 1
    fi
}

# Setup environment
setup_environment() {
    print_header "Setting Up Environment"
    
    read -p "Enter Backend URL (default: http://backend.hospital.local): " BACKEND_URL
    BACKEND_URL=${BACKEND_URL:-http://backend.hospital.local}
    
    read -p "Enter Application Port (default: 3000): " APP_PORT
    APP_PORT=${APP_PORT:-3000}
    
    # Update deploy.yml with values
    print_info "Updating deploy.yml with values..."
    
    # Create a temporary deploy file with variables
    cat > deploy-vars.yml <<EOF
---
- name: Deploy Hospital Frontend Application
  hosts: web_servers
  vars:
    backend_url: "$BACKEND_URL"
    app_port: $APP_PORT
  roles:
    - common
    - nodejs
    - hospital-frontend
    - nginx
  post_tasks:
    - name: Start and enable services
      systemd:
        name: "{{ item }}"
        state: started
        enabled: yes
        daemon_reload: yes
      loop:
        - nginx
        - hospital-frontend
    - name: Print deployment summary
      debug:
        msg: |
          ========================================
          Hospital Frontend Deployed Successfully!
          ========================================
          Host: {{ inventory_hostname }}
          Application URL: http://{{ inventory_hostname }}:{{ app_port }}
          Backend URL: {{ backend_url }}
          ========================================
EOF
    
    print_success "Environment configured"
}

# Validate playbook
validate_playbook() {
    print_header "Validating Playbook"
    
    print_info "Checking playbook syntax..."
    if ansible-playbook deploy.yml --syntax-check; then
        print_success "Playbook syntax is valid"
    else
        print_error "Playbook syntax error"
        exit 1
    fi
}

# Show deployment plan
show_plan() {
    print_header "Deployment Plan"
    
    echo ""
    echo "This deployment will:"
    echo "1. Install required system packages"
    echo "2. Configure firewall (UFW)"
    echo "3. Install Node.js LTS"
    echo "4. Clone the repository"
    echo "5. Install dependencies"
    echo "6. Build the application"
    echo "7. Configure PM2 for process management"
    echo "8. Setup Nginx as reverse proxy"
    echo "9. Configure systemd services"
    echo ""
    
    read -p "Continue with deployment? (y/n): " CONTINUE
    if [ "$CONTINUE" != "y" ]; then
        print_info "Deployment cancelled"
        exit 0
    fi
}

# Run ansible playbook
deploy_frontend() {
    print_header "Deploying Frontend"
    
    read -p "Deploy to all hosts or specific host? (all/specific): " DEPLOY_TARGET
    
    if [ "$DEPLOY_TARGET" = "specific" ]; then
        print_info "Available hosts:"
        grep "ansible_host" inventory.ini | awk '{print "  - " $1}'
        read -p "Enter host name: " HOST
        EXTRA_ARGS="-l $HOST"
    else
        EXTRA_ARGS=""
    fi
    
    read -p "Enable verbose output? (y/n): " VERBOSE
    if [ "$VERBOSE" = "y" ]; then
        VERBOSE_ARGS="-vvv"
    else
        VERBOSE_ARGS="-v"
    fi
    
    print_info "Starting deployment..."
    echo ""
    
    if ansible-playbook deploy.yml -i inventory.ini $VERBOSE_ARGS $EXTRA_ARGS; then
        print_success "Deployment completed successfully"
    else
        print_error "Deployment failed"
        exit 1
    fi
}

# Verify deployment
verify_deployment() {
    print_header "Verifying Deployment"
    
    print_info "Checking service status..."
    ansible all -i inventory.ini -m systemd_info -a "filter=hospital-frontend"
    
    print_info "Checking Nginx status..."
    ansible all -i inventory.ini -m systemd_info -a "filter=nginx"
    
    print_info "Testing connectivity..."
    ansible all -i inventory.ini -m uri -a "url=http://localhost:3000 status_code=200"
}

# Show post-deployment info
show_info() {
    print_header "Deployment Complete!"
    
    echo ""
    echo "Services deployed on each host:"
    echo "1. Hospital Frontend - running on port 3000"
    echo "2. Nginx - reverse proxy on port 80"
    echo ""
    echo "Useful commands:"
    echo ""
    echo "  View service status:"
    echo "    ansible all -i inventory.ini -m systemd_info -a 'filter=hospital-frontend'"
    echo ""
    echo "  View logs:"
    echo "    ansible all -i inventory.ini -m shell -a 'journalctl -u hospital-frontend -n 50 -f'"
    echo ""
    echo "  Restart service:"
    echo "    ansible all -i inventory.ini -m systemd -a 'name=hospital-frontend state=restarted'"
    echo ""
    echo "  Update application:"
    echo "    ansible-playbook update.yml -i inventory.ini"
    echo ""
    echo "Access your frontend at:"
    grep "ansible_host" inventory.ini | awk '{print "  - http://" $NF}'
    echo ""
}

# Main execution
main() {
    print_header "Hospital Frontend - Ansible Deployment"
    
    check_prerequisites
    test_connectivity
    setup_environment
    validate_playbook
    show_plan
    deploy_frontend
    verify_deployment
    show_info
}

# Run main function
main "$@"
