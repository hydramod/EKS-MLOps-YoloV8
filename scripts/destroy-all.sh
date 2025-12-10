#!/bin/bash
# scripts/destroy-all.sh
# YOLOv8 MLOps - Safe Infrastructure Teardown with Time Tracking

# Get the directory where the script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$( cd "$SCRIPT_DIR/.." && pwd )"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

# Format elapsed time
format_time() {
    local total_seconds=$1
    local hours=$((total_seconds / 3600))
    local minutes=$(((total_seconds % 3600) / 60))
    local seconds=$((total_seconds % 60))

    if [ $hours -gt 0 ]; then
        echo "${hours}h ${minutes}m ${seconds}s"
    elif [ $minutes -gt 0 ]; then
        echo "${minutes}m ${seconds}s"
    else
        echo "${seconds}s"
    fi
}

echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}  YOLOv8 MLOps - Safe Infrastructure Teardown${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"

# Start timer
START_TIME=$(date +%s)

# Step 1: Clean Kubernetes
echo -e "\n${YELLOW}Step 1: Cleaning Kubernetes resources...${NC}"
K8S_START=$(date +%s)

bash "$SCRIPT_DIR/cleanup-k8s.sh"
K8S_STATUS=$?

K8S_END=$(date +%s)
K8S_DURATION=$((K8S_END - K8S_START))
K8S_TIME=$(format_time $K8S_DURATION)

if [ $K8S_STATUS -eq 0 ]; then
    echo -e "${GREEN}✓ Kubernetes cleanup completed in ${K8S_TIME}${NC}"
else
    echo -e "${RED}✗ Kubernetes cleanup had issues (took ${K8S_TIME})${NC}"
fi

# Step 2: Terraform Destroy
echo -e "\n${YELLOW}Step 2: Running Terraform destroy...${NC}"
TF_START=$(date +%s)

cd "$PROJECT_ROOT/infra" || exit
terraform destroy -parallelism=1 -auto-approve

TF_STATUS=$?
TF_END=$(date +%s)
TF_DURATION=$((TF_END - TF_START))
TF_TIME=$(format_time $TF_DURATION)

cd "$PROJECT_ROOT" || exit

# Calculate total time
END_TIME=$(date +%s)
TOTAL_DURATION=$((END_TIME - START_TIME))
TOTAL_TIME=$(format_time $TOTAL_DURATION)

# Show results
echo -e "\n${CYAN}═══════════════════════════════════════════════════════════${NC}"

if [ $TF_STATUS -eq 0 ]; then
    echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║          🎉 Infrastructure Destroyed Successfully! 🎉         ║${NC}"
    echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"

    echo -e "\n${CYAN}Timing Breakdown:${NC}"
    echo -e "  • Kubernetes cleanup: ${K8S_TIME}"
    echo -e "  • Terraform destroy:  ${TF_TIME}"
    echo -e "  • ${MAGENTA}Total Time:          ${TOTAL_TIME}${NC}"

    echo -e "\n${GREEN}✓ All resources have been cleaned up!${NC}"
else
    echo -e "${RED}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${RED}║              ✗ Terraform Destroy Failed                       ║${NC}"
    echo -e "${RED}╚═══════════════════════════════════════════════════════════════╝${NC}"

    echo -e "\n${CYAN}Timing Breakdown:${NC}"
    echo -e "  • Kubernetes cleanup: ${K8S_TIME}"
    echo -e "  • Terraform destroy:  ${TF_TIME}"
    echo -e "  • ${MAGENTA}Total Time:          ${TOTAL_TIME}${NC}"

    echo -e "\n${RED}✗ Terraform destroy failed. Check errors above.${NC}"
    echo -e "${YELLOW}You may need to manually clean up some resources:${NC}"
    echo -e "  1. Check AWS Console for stuck resources"
    echo -e "  2. Review Terraform state: ${CYAN}terraform state list${NC}"
    echo -e "  3. Manually delete stuck resources in AWS"
    echo -e "  4. Remove from state: ${CYAN}terraform state rm <resource>${NC}"

    exit 1
fi

echo -e "\n${CYAN}═══════════════════════════════════════════════════════════${NC}\n"
