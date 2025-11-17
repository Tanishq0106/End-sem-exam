#!/bin/bash

# Hospital Management System - Kubernetes Deployment Script
# This script automates the deployment of backend to Kubernetes

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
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

# Check prerequisites
check_prerequisites() {
    print_header "Checking Prerequisites"
    
    # Check kubectl
    if ! command -v kubectl &> /dev/null; then
        print_error "kubectl not installed"
        echo "Install from: https://kubernetes.io/docs/tasks/tools/"
        exit 1
    fi
    print_success "kubectl installed"
    
    # Check docker
    if ! command -v docker &> /dev/null; then
        print_error "Docker not installed"
        echo "Install from: https://www.docker.com/products/docker-desktop"
        exit 1
    fi
    print_success "Docker installed"
    
    # Check kubernetes connection
    if ! kubectl cluster-info &> /dev/null; then
        print_error "Cannot connect to Kubernetes cluster"
        exit 1
    fi
    print_success "Connected to Kubernetes cluster"
}

# Build Docker image
build_image() {
    print_header "Building Docker Image"
    
    read -p "Enter Docker registry (e.g., docker.io/username): " REGISTRY
    read -p "Enter image tag (default: v1.0.0): " TAG
    TAG=${TAG:-v1.0.0}
    
    FULL_IMAGE="$REGISTRY/hospital-backend:$TAG"
    
    print_info "Building image: $FULL_IMAGE"
    docker build -t "$FULL_IMAGE" .
    
    print_success "Image built: $FULL_IMAGE"
    
    read -p "Push image to registry? (y/n): " PUSH
    if [ "$PUSH" = "y" ]; then
        print_info "Pushing image..."
        docker push "$FULL_IMAGE"
        print_success "Image pushed"
        echo "REGISTRY=$REGISTRY" > .env
        echo "TAG=$TAG" >> .env
    fi
}

# Deploy to kubernetes
deploy_k8s() {
    print_header "Deploying to Kubernetes"
    
    K8S_DIR="./k8s"
    
    if [ ! -d "$K8S_DIR" ]; then
        print_error "Kubernetes manifests directory not found at $K8S_DIR"
        exit 1
    fi
    
    # Create namespace
    print_info "Creating namespace..."
    kubectl apply -f "$K8S_DIR/01-namespace.yaml"
    print_success "Namespace created"
    
    # Create configmap and secrets
    print_info "Creating ConfigMap and Secrets..."
    kubectl apply -f "$K8S_DIR/02-configmap.yaml"
    kubectl apply -f "$K8S_DIR/03-secrets.yaml"
    print_success "ConfigMap and Secrets created"
    
    # Create PVCs
    print_info "Creating Persistent Volume Claims..."
    kubectl apply -f "$K8S_DIR/04-mysql-pvc.yaml"
    print_success "PVCs created"
    
    # Deploy MySQL
    print_info "Deploying MySQL..."
    kubectl apply -f "$K8S_DIR/05-mysql-deployment.yaml"
    print_success "MySQL deployment started"
    
    # Wait for MySQL
    print_info "Waiting for MySQL to be ready (this may take a few minutes)..."
    kubectl wait --for=condition=ready pod -l app=mysql -n hospital --timeout=300s 2>/dev/null || {
        print_error "MySQL failed to start"
        kubectl describe pod -l app=mysql -n hospital
        exit 1
    }
    print_success "MySQL is ready"
    
    # Update image reference if using custom registry
    if [ -f .env ]; then
        source .env
        if [ ! -z "$REGISTRY" ] && [ ! -z "$TAG" ]; then
            print_info "Updating image reference to $REGISTRY/hospital-backend:$TAG"
            sed -i "s|hospital-backend:latest|$REGISTRY/hospital-backend:$TAG|g" "$K8S_DIR/06-backend-deployment.yaml"
        fi
    fi
    
    # Deploy backend
    print_info "Deploying backend..."
    kubectl apply -f "$K8S_DIR/06-backend-deployment.yaml"
    print_success "Backend deployment started"
    
    # Deploy service and ingress
    print_info "Creating Service and Ingress..."
    kubectl apply -f "$K8S_DIR/07-ingress.yaml"
    print_success "Service and Ingress created"
    
    # Configure HPA
    print_info "Configuring Horizontal Pod Autoscaler..."
    kubectl apply -f "$K8S_DIR/08-hpa.yaml"
    print_success "HPA configured"
    
    # Apply RBAC
    print_info "Applying RBAC policies..."
    kubectl apply -f "$K8S_DIR/09-rbac.yaml"
    print_success "RBAC applied"
}

# Verify deployment
verify_deployment() {
    print_header "Verifying Deployment"
    
    print_info "Checking pods..."
    kubectl get pods -n hospital
    
    print_info "Checking services..."
    kubectl get svc -n hospital
    
    print_info "Checking ingress..."
    kubectl get ingress -n hospital
    
    print_info "Checking HPA..."
    kubectl get hpa -n hospital
    
    print_success "Deployment verification complete"
}

# Show post-deployment info
show_info() {
    print_header "Deployment Complete!"
    
    echo ""
    echo "Next steps:"
    echo "1. Wait for all pods to be in Running state:"
    echo "   kubectl get pods -n hospital -w"
    echo ""
    echo "2. Check logs:"
    echo "   kubectl logs -n hospital deployment/backend -f"
    echo ""
    echo "3. Port forward for testing:"
    echo "   kubectl port-forward -n hospital svc/backend-service 8080:80"
    echo ""
    echo "4. Access the backend:"
    echo "   http://localhost:8080/api/health"
    echo ""
}

# Main execution
main() {
    print_header "Hospital Backend - Kubernetes Deployment"
    
    check_prerequisites
    
    read -p "Do you want to build a new Docker image? (y/n): " BUILD_IMAGE
    if [ "$BUILD_IMAGE" = "y" ]; then
        build_image
    fi
    
    deploy_k8s
    verify_deployment
    show_info
}

# Run main function
main "$@"
