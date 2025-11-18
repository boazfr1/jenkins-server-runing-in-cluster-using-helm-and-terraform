#!/bin/bash

set -e

echo "🚀 Starting Jenkins Minikube Deployment"
echo "======================================="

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

# Check if required tools are installed
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    if ! command -v minikube &> /dev/null; then
        print_error "minikube is not installed"
        exit 1
    fi
    
    if ! command -v terraform &> /dev/null; then
        print_error "terraform is not installed"
        exit 1
    fi
    
    if ! command -v helm &> /dev/null; then
        print_error "helm is not installed"
        exit 1
    fi
    
    if ! command -v kubectl &> /dev/null; then
        print_error "kubectl is not installed"
        exit 1
    fi
    
    print_success "All prerequisites are installed"
}

# Start minikube cluster
start_minikube() {
    print_status "Starting minikube cluster..."
    
    # Check if minikube is already running
    if minikube status &> /dev/null; then
        print_warning "Minikube is already running"
        minikube status
    else
        print_status "Starting minikube with 4 CPUs and 4Gi memory..."
        minikube start --cpus=4 --memory=4096 --driver=docker
        
        if [ $? -eq 0 ]; then
            print_success "Minikube cluster started successfully"
        else
            print_error "Failed to start minikube cluster"
            exit 1
        fi
    fi
    
    # Enable required addons
    print_status "Enabling required addons..."
    minikube addons enable storage-provisioner
    minikube addons enable default-storageclass
    minikube addons enable metrics-server
    
    print_success "Addons enabled successfully"
}

# Verify cluster connectivity
verify_cluster() {
    print_status "Verifying cluster connectivity..."
    
    # Wait for cluster to be ready
    kubectl cluster-info
    kubectl get nodes
    
    if [ $? -eq 0 ]; then
        print_success "Cluster is ready and accessible"
    else
        print_error "Cluster is not accessible"
        exit 1
    fi
}

# Deploy infrastructure with Terraform
deploy_terraform() {
    print_status "Deploying infrastructure with Terraform..."
    
    cd terraform
    
    # Initialize Terraform
    print_status "Initializing Terraform..."
    terraform init
    
    # Plan deployment
    print_status "Planning Terraform deployment..."
    terraform plan
    
    # Apply deployment
    print_status "Applying Terraform configuration..."
    terraform apply -auto-approve
    
    if [ $? -eq 0 ]; then
        print_success "Infrastructure deployed successfully"
    else
        print_error "Failed to deploy infrastructure"
        exit 1
    fi
    
    cd ..
}

# Wait for Jenkins to be ready
wait_for_jenkins() {
    print_status "Waiting for Jenkins to be ready..."
    
    # Wait for Jenkins pod to be running
    kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=jenkins -n jenkins --timeout=300s
    
    if [ $? -eq 0 ]; then
        print_success "Jenkins is ready!"
    else
        print_error "Jenkins failed to start within timeout"
        exit 1
    fi
}

# Display access information
display_access_info() {
    print_success "Deployment completed successfully!"
    echo ""
    echo "🎉 Jenkins is now running on your minikube cluster!"
    echo ""
    echo "📋 Access Information:"
    echo "===================="
    echo "• Jenkins URL: http://localhost:8080"
    echo "• Admin Username: admin"
    echo "• Admin Password: admin123"
    echo "• Authentication: Disabled (learning environment)"
    echo "• Namespace: jenkins"
    echo ""
    echo "🔧 To access Jenkins:"
    echo "1. Run: kubectl port-forward -n jenkins svc/jenkins 8080:8080"
    echo "2. Open browser to: http://localhost:8080"
    echo ""
    echo "📊 Useful commands:"
    echo "• Check Jenkins pod: kubectl get pods -n jenkins"
    echo "• View Jenkins logs: kubectl logs -n jenkins -l app.kubernetes.io/name=jenkins"
    echo "• Access minikube dashboard: minikube dashboard"
    echo ""
    echo "🧹 To cleanup: ./scripts/cleanup.sh"
}

# Main execution
main() {
    echo "Starting deployment process..."
    
    check_prerequisites
    start_minikube
    verify_cluster
    deploy_terraform
    wait_for_jenkins
    display_access_info
    
    print_success "All done! 🎉"
}

# Run main function
main "$@"
