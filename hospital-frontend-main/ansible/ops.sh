#!/bin/bash

# Hospital Management System - Ansible Utilities
# This script provides utilities for monitoring and managing Ansible deployments

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

INVENTORY="inventory.ini"

show_menu() {
    echo -e "${GREEN}Hospital Ansible Operations${NC}"
    echo "================================"
    echo "1. Check host connectivity"
    echo "2. View host information"
    echo "3. Check service status"
    echo "4. View application logs"
    echo "5. Restart services"
    echo "6. View disk usage"
    echo "7. Check system updates"
    echo "8. Update application"
    echo "9. Rollback deployment"
    echo "0. Exit"
    echo "================================"
}

check_connectivity() {
    echo -e "${YELLOW}Testing connectivity to all hosts...${NC}"
    ansible all -i $INVENTORY -m ping
}

view_host_info() {
    echo -e "${YELLOW}Gathering host information...${NC}"
    ansible all -i $INVENTORY -m setup -a "filter=ansible_distribution*"
}

check_service_status() {
    echo -e "${YELLOW}Service Status:${NC}"
    echo ""
    echo "Hospital Frontend:"
    ansible all -i $INVENTORY -m systemd_info -a "filter=hospital-frontend"
    echo ""
    echo "Nginx:"
    ansible all -i $INVENTORY -m systemd_info -a "filter=nginx"
}

view_logs() {
    echo -e "${YELLOW}Viewing logs...${NC}"
    read -p "Enter service name (hospital-frontend/nginx): " SERVICE
    read -p "Number of lines to show (default: 50): " LINES
    LINES=${LINES:-50}
    
    ansible all -i $INVENTORY -m shell -a "journalctl -u $SERVICE -n $LINES --no-pager"
}

restart_services() {
    read -p "Which service to restart? (all/hospital-frontend/nginx): " SERVICE
    
    case $SERVICE in
        all)
            ansible all -i $INVENTORY -m systemd -a "name=hospital-frontend state=restarted"
            ansible all -i $INVENTORY -m systemd -a "name=nginx state=restarted"
            ;;
        hospital-frontend)
            ansible all -i $INVENTORY -m systemd -a "name=hospital-frontend state=restarted"
            ;;
        nginx)
            ansible all -i $INVENTORY -m systemd -a "name=nginx state=restarted"
            ;;
    esac
    
    echo -e "${GREEN}Service restart initiated${NC}"
}

check_disk() {
    echo -e "${YELLOW}Disk Usage:${NC}"
    ansible all -i $INVENTORY -m shell -a "df -h | grep -E 'Filesystem|/$'"
}

check_updates() {
    echo -e "${YELLOW}Checking available updates...${NC}"
    ansible all -i $INVENTORY -m shell -a "apt list --upgradable"
}

update_application() {
    echo -e "${YELLOW}Updating application...${NC}"
    read -p "Enter branch (default: main): " BRANCH
    BRANCH=${BRANCH:-main}
    
    ansible all -i $INVENTORY -m shell -a "cd /home/hospital/hospital-app && git pull origin $BRANCH"
    ansible all -i $INVENTORY -m shell -a "cd /home/hospital/hospital-app && npm install"
    ansible all -i $INVENTORY -m shell -a "cd /home/hospital/hospital-app && npm run build"
    ansible all -i $INVENTORY -m systemd -a "name=hospital-frontend state=restarted"
    
    echo -e "${GREEN}Application updated${NC}"
}

rollback_deployment() {
    echo -e "${YELLOW}Rolling back deployment...${NC}"
    read -p "This will revert the last commit. Continue? (y/n): " CONFIRM
    
    if [ "$CONFIRM" = "y" ]; then
        ansible all -i $INVENTORY -m shell -a "cd /home/hospital/hospital-app && git revert HEAD --no-edit"
        ansible all -i $INVENTORY -m shell -a "cd /home/hospital/hospital-app && npm install && npm run build"
        ansible all -i $INVENTORY -m systemd -a "name=hospital-frontend state=restarted"
        echo -e "${GREEN}Rollback complete${NC}"
    fi
}

main() {
    if [ ! -f "$INVENTORY" ]; then
        echo -e "${RED}Error: inventory.ini not found${NC}"
        exit 1
    fi
    
    while true; do
        show_menu
        read -p "Enter your choice: " CHOICE
        
        case $CHOICE in
            1) check_connectivity ;;
            2) view_host_info ;;
            3) check_service_status ;;
            4) view_logs ;;
            5) restart_services ;;
            6) check_disk ;;
            7) check_updates ;;
            8) update_application ;;
            9) rollback_deployment ;;
            0) exit 0 ;;
            *) echo -e "${RED}Invalid choice${NC}" ;;
        esac
        
        echo ""
        read -p "Press Enter to continue..."
        clear
    done
}

main
