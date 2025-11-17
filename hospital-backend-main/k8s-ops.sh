#!/bin/bash

# Hospital Management System - Kubernetes Monitoring & Maintenance
# This script provides utilities for monitoring and maintaining K8s deployment

NAMESPACE="hospital"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

show_menu() {
    echo -e "${GREEN}Hospital Kubernetes Operations${NC}"
    echo "================================"
    echo "1. View deployment status"
    echo "2. View pod logs"
    echo "3. Check resource usage"
    echo "4. Scale deployment"
    echo "5. Restart deployment"
    echo "6. Update image"
    echo "7. Backup database"
    echo "8. View events"
    echo "9. Port forward"
    echo "0. Exit"
    echo "================================"
}

view_status() {
    echo -e "${YELLOW}Checking Deployment Status...${NC}"
    echo ""
    echo "Namespaces:"
    kubectl get ns
    echo ""
    echo "Pods:"
    kubectl get pods -n $NAMESPACE
    echo ""
    echo "Services:"
    kubectl get svc -n $NAMESPACE
    echo ""
    echo "Deployments:"
    kubectl get deployments -n $NAMESPACE
    echo ""
    echo "HPA Status:"
    kubectl get hpa -n $NAMESPACE
}

view_logs() {
    echo -e "${YELLOW}Available pods:${NC}"
    kubectl get pods -n $NAMESPACE -o name
    read -p "Enter pod name (or deployment name with -d prefix): " POD_NAME
    
    if [[ $POD_NAME == -d* ]]; then
        POD_NAME=${POD_NAME#-d}
        kubectl logs -n $NAMESPACE deployment/$POD_NAME -f
    else
        kubectl logs -n $NAMESPACE $POD_NAME -f
    fi
}

check_resources() {
    echo -e "${YELLOW}Node Resource Usage:${NC}"
    kubectl top nodes
    echo ""
    echo -e "${YELLOW}Pod Resource Usage:${NC}"
    kubectl top pods -n $NAMESPACE
}

scale_deployment() {
    read -p "Enter deployment name: " DEPLOY_NAME
    read -p "Enter number of replicas: " REPLICAS
    
    kubectl scale deployment $DEPLOY_NAME --replicas=$REPLICAS -n $NAMESPACE
    echo -e "${GREEN}Scaling complete${NC}"
}

restart_deployment() {
    read -p "Enter deployment name: " DEPLOY_NAME
    
    kubectl rollout restart deployment/$DEPLOY_NAME -n $NAMESPACE
    echo -e "${GREEN}Restart initiated${NC}"
}

update_image() {
    read -p "Enter deployment name: " DEPLOY_NAME
    read -p "Enter container name: " CONTAINER_NAME
    read -p "Enter new image: " NEW_IMAGE
    
    kubectl set image deployment/$DEPLOY_NAME $CONTAINER_NAME=$NEW_IMAGE -n $NAMESPACE
    echo -e "${GREEN}Image updated${NC}"
}

backup_database() {
    TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    BACKUP_FILE="hospital_backup_$TIMESTAMP.sql"
    
    echo -e "${YELLOW}Starting database backup to $BACKUP_FILE...${NC}"
    
    kubectl exec -n $NAMESPACE deployment/mysql -- \
        mysqldump -u root -p -A > $BACKUP_FILE
    
    echo -e "${GREEN}Backup completed: $BACKUP_FILE${NC}"
}

view_events() {
    echo -e "${YELLOW}Recent Events:${NC}"
    kubectl get events -n $NAMESPACE --sort-by='.lastTimestamp' | tail -20
}

port_forward() {
    read -p "Service to forward (e.g., backend-service): " SERVICE
    read -p "Local port (default 8080): " LOCAL_PORT
    LOCAL_PORT=${LOCAL_PORT:-8080}
    
    echo -e "${YELLOW}Starting port forward to $SERVICE on port $LOCAL_PORT${NC}"
    echo "Press Ctrl+C to stop"
    kubectl port-forward -n $NAMESPACE svc/$SERVICE $LOCAL_PORT:80
}

main() {
    while true; do
        show_menu
        read -p "Enter your choice: " CHOICE
        
        case $CHOICE in
            1) view_status ;;
            2) view_logs ;;
            3) check_resources ;;
            4) scale_deployment ;;
            5) restart_deployment ;;
            6) update_image ;;
            7) backup_database ;;
            8) view_events ;;
            9) port_forward ;;
            0) exit 0 ;;
            *) echo -e "${RED}Invalid choice${NC}" ;;
        esac
        
        echo ""
        read -p "Press Enter to continue..."
        clear
    done
}

main
