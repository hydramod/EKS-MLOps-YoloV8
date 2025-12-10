#!/bin/bash
# scripts/destroy-all.sh

# Get the directory where the script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$( cd "$SCRIPT_DIR/.." && pwd )"

echo -e "\033[0;36m═══════════════════════════════════════════════════════════\033[0m"
echo -e "\033[0;36m  YOLOv8 MLOps - Safe Infrastructure Teardown\033[0m"
echo -e "\033[0;36m═══════════════════════════════════════════════════════════\033[0m"

# Step 1: Clean Kubernetes
echo -e "\n\033[1;33mStep 1: Cleaning Kubernetes resources...\033[0m"
bash "$SCRIPT_DIR/cleanup-k8s.sh"

# Step 2: Terraform Destroy
echo -e "\n\033[1;33mStep 2: Running Terraform destroy...\033[0m"
cd "$PROJECT_ROOT/infra" || exit
terraform destroy -parallelism=1 -auto-approve

if [ $? -eq 0 ]; then
    echo -e "\n\033[0;32m✓ Infrastructure destroyed successfully!\033[0m"
else
    echo -e "\n\033[0;31m✗ Terraform destroy failed. Check errors above.\033[0m"
    echo -e "\033[1;33mYou may need to manually clean up some resources.\033[0m"
    cd "$PROJECT_ROOT" || exit
    exit 1
fi

cd "$PROJECT_ROOT" || exit
echo -e "\n\033[0;32m✓ All done!\033[0m\n"
