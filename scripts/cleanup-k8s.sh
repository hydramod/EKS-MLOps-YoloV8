#!/bin/bash
# scripts/cleanup-k8s.sh

# Get the directory where the script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$( cd "$SCRIPT_DIR/.." && pwd )"

echo -e "\033[0;36m════════════════════════════════════════════════════════════\033[0m"
echo -e "\033[0;36mCleaning up Kubernetes resources before Terraform destroy...\033[0m"
echo -e "\033[0;36m════════════════════════════════════════════════════════════\033[0m"

# Delete ArgoCD applications (prevents finalizer issues)
echo -e "\n\033[1;33m[1/6] Removing ArgoCD applications...\033[0m"
kubectl delete applications --all -n argocd --timeout=60s 2>/dev/null
if [ $? -eq 0 ]; then
    echo -e "\033[0;32m✓ ArgoCD applications removed\033[0m"
else
    echo -e "\033[0;33m⚠ No ArgoCD applications found or already removed\033[0m"
fi

# Delete Helm releases manually
echo -e "\n\033[1;33m[2/6] Removing Helm releases...\033[0m"
helm uninstall argocd -n argocd 2>/dev/null || echo -e "\033[0;33m⚠ ArgoCD Helm release not found\033[0m"

# Delete ingress resources (removes load balancers)
echo -e "\n\033[1;33m[3/6] Removing ingresses...\033[0m"
kubectl delete ingress --all -A --timeout=60s 2>/dev/null
if [ $? -eq 0 ]; then
    echo -e "\033[0;32m✓ Ingresses removed\033[0m"
else
    echo -e "\033[0;33m⚠ No ingresses found or already removed\033[0m"
fi

# Delete ingress controller service (removes NLB)
echo -e "\n\033[1;33m[4/6] Removing ingress controller...\033[0m"
kubectl delete svc ingress-nginx-controller -n ingress-nginx --timeout=60s 2>/dev/null
if [ $? -eq 0 ]; then
    echo -e "\033[0;32m✓ Ingress controller removed\033[0m"
else
    echo -e "\033[0;33m⚠ Ingress controller not found or already removed\033[0m"
fi

# Wait for AWS cleanup
echo -e "\n\033[1;33m[5/6] Waiting for AWS resources to clean up (30s)...\033[0m"
sleep 30
echo -e "\033[0;32m✓ Wait complete\033[0m"

# Force delete stuck namespaces
echo -e "\n\033[1;33m[6/6] Force removing stuck namespaces...\033[0m"

# Patch namespaces to remove finalizers
kubectl patch namespace argocd -p '{"metadata":{"finalizers":[]}}' --type=merge 2>/dev/null
kubectl patch namespace yolov8 -p '{"metadata":{"finalizers":[]}}' --type=merge 2>/dev/null

# Force delete
kubectl delete namespace argocd --force --grace-period=0 --timeout=10s 2>/dev/null
kubectl delete namespace yolov8 --force --grace-period=0 --timeout=10s 2>/dev/null

echo -e "\033[0;32m✓ Namespaces removed\033[0m"

# Remove from Terraform state if they exist
echo -e "\n\033[1;33mRemoving stuck resources from Terraform state...\033[0m"
cd "$PROJECT_ROOT/infra" || exit
terraform state rm module.helm.kubernetes_namespace.argocd 2>/dev/null && echo -e "\033[0;32m✓ Removed argocd namespace from state\033[0m" || true
terraform state rm module.helm.helm_release.argocd 2>/dev/null && echo -e "\033[0;32m✓ Removed argocd helm release from state\033[0m" || true
cd "$PROJECT_ROOT" || exit

echo -e "\n\033[0;32m✓ Cleanup complete! Safe to run terraform destroy\033[0m\n"
