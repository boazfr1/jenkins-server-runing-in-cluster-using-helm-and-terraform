#!/bin/bash

set -e

echo "🧹 Jenkins Minikube Cleanup"
echo "==========================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to ask for confirmation
confirm() {
    read -p "$(echo -e ${YELLOW}[CONFIRM]${NC} $1 [y/N]: )" -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        return 0
    else
        return 1
    fi
}

# Destroy Terraform infrastructure
cleanup_terraform() {
    print_status "Cleaning up Terraform infrastructure..."
    
    if [ -d "terraform" ] && [ -f "terraform/main.tf" ]; then
        cd terraform
        
        # Check if Terraform state exists
        if [ -f "terraform.tfstate" ] || [ -f ".terraform/terraform.tfstate" ]; then
            print_status "Destroying Terraform resources..."
            terraform destroy -auto-approve
            
            if [ $? -eq 0 ]; then
                print_success "Terraform resources destroyed successfully"
            else
                print_warning "Some Terraform resources may not have been destroyed properly"
            fi
        else
            print_warning "No Terraform state found - nothing to destroy"
        fi
        
        cd ..
    else
        print_warning "No Terraform configuration found"
    fi
}

# Clean up any remaining Kubernetes resources
cleanup_kubernetes() {
    print_status "Cleaning up remaining Kubernetes resources..."
    
    # Check if kubectl is available and cluster is accessible
    if kubectl cluster-info &> /dev/null; then
        # Delete Jenkins namespace (this will delete everything in it)
        if kubectl get namespace jenkins &> /dev/null; then
            print_status "Deleting Jenkins namespace..."
            kubectl delete namespace jenkins --timeout=60s
            
            if [ $? -eq 0 ]; then
                print_success "Jenkins namespace deleted"
            else
                print_warning "Failed to delete Jenkins namespace cleanly"
            fi
        else
            print_warning "Jenkins namespace not found"
        fi
        
        # Clean up any remaining PersistentVolumes
        print_status "Cleaning up PersistentVolumes..."
        kubectl delete pv jenkins-pv --ignore-not-found=true
        
        # Clean up ClusterRole and ClusterRoleBinding
        print_status "Cleaning up cluster-level resources..."
        kubectl delete clusterrole jenkins-cluster-role --ignore-not-found=true
        kubectl delete clusterrolebinding jenkins-cluster-binding --ignore-not-found=true
        
        print_success "Kubernetes cleanup completed"
    else
        print_warning "Cannot access Kubernetes cluster - skipping Kubernetes cleanup"
    fi
}

# Stop and delete minikube cluster
cleanup_minikube() {
    print_status "Checking minikube status..."
    
    if minikube status &> /dev/null; then
        if confirm "Do you want to stop and delete the minikube cluster?"; then
            print_status "Stopping minikube cluster..."
            minikube stop
            
            print_status "Deleting minikube cluster..."
            minikube delete
            
            if [ $? -eq 0 ]; then
                print_success "Minikube cluster deleted successfully"
            else
                print_error "Failed to delete minikube cluster"
            fi
        else
            print_warning "Minikube cluster left running"
        fi
    else
        print_warning "Minikube cluster is not running"
    fi
}

# Clean up local files
cleanup_local_files() {
    if confirm "Do you want to clean up Terraform state files?"; then
        print_status "Cleaning up local Terraform files..."
        
        # Remove Terraform state and cache
        rm -rf terraform/.terraform
        rm -f terraform/terraform.tfstate*
        rm -f terraform/.terraform.lock.hcl
        
        print_success "Local Terraform files cleaned up"
    else
        print_warning "Terraform state files preserved"
    fi
}

# Display cleanup summary
display_cleanup_summary() {
    print_success "Cleanup completed!"
    echo ""
    echo "📋 Cleanup Summary:"
    echo "=================="
    echo "• Jenkins infrastructure removed from Kubernetes"
    echo "• Terraform state cleaned up (if selected)"
    echo "• Minikube cluster status checked"
    echo ""
    echo "🔧 What was cleaned up:"
    echo "• Jenkins namespace and all resources"
    echo "• PersistentVolumes and PersistentVolumeClaims"
    echo "• ServiceAccount, ClusterRole, and ClusterRoleBinding"
    echo "• Helm release"
    echo ""
    echo "💡 To redeploy:"
    echo "• Run: ./scripts/deploy.sh"
}

# Main execution
main() {
    echo "Starting cleanup process..."
    echo ""
    
    print_warning "This will remove all Jenkins infrastructure and data!"
    if ! confirm "Are you sure you want to proceed with cleanup?"; then
        print_status "Cleanup cancelled by user"
        exit 0
    fi
    
    echo ""
    cleanup_terraform
    cleanup_kubernetes
    cleanup_minikube
    cleanup_local_files
    
    echo ""
    display_cleanup_summary
    
    print_success "All done! 🧹"
}

# Run main function
main "$@"
