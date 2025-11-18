# Jenkins Minikube Deployment Spec

## Overview
Deploy Jenkins server to a local minikube cluster using Helm and Terraform, with the ability to run parallel jobs as ephemeral pods.

## Requirements (Initial)
- Deploy Jenkins to minikube cluster locally on Mac
- Use Helm and Terraform for deployment
- Access Jenkins via localhost:8080 from browser
- Support running jobs as ephemeral pods
- Support up to 10 parallel jobs
- Pods should terminate after job completion

## Questions & Clarifications Needed

### 1. Infrastructure Setup ✓
**Answer:** Minikube is already installed and configured.

### 2. Terraform State Management ✓
**Answer:** Use local Terraform state for simplicity.

### 3. Jenkins Configuration ✓
**Answer:** Basic Jenkins installation with Kubernetes plugin for pod-based job execution.

### 4. Job Agent Configuration ✓
**Answer:** Use Ubuntu base image for job pods.

### 5. Resource Limits ✓
**Answer:** Minimal resources for learning purposes - jobs will print "hello world". Use small CPU/memory limits.

### 6. Persistence ✓
**Answer:** Yes, need Jenkins data persistence using volumes for jobs, configurations, and build history.

### 7. Security & Access ✓
**Answer:** Disable Jenkins security for simplicity in learning environment.

### 8. Terraform Provider ✓
**Answer:** Use the official Kubernetes Terraform provider and Helm Terraform provider together.

### 9. Project Structure ✓
**Answer:** Use separate directories for Terraform configurations, Helm values, and documentation.

### 10. Testing & Validation ✓
**Answer:** No automated tests needed for this learning setup.

## Detailed Specification

### Why We're Doing This
- Learn Kubernetes deployment patterns using Terraform and Helm
- Understand Jenkins integration with Kubernetes for dynamic job execution
- Practice infrastructure as code with local development environment

### What We Will Build
A complete Jenkins deployment on minikube that includes:
- Jenkins controller accessible via localhost:8080
- Kubernetes-based job execution with ephemeral pods
- Persistent storage for Jenkins data
- Support for up to 10 parallel jobs
- Infrastructure managed through Terraform

### How We Will Implement

#### Project Structure
```
jenkins-to-k8s-using-terraform-and-helm/
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── providers.tf
├── helm/
│   └── jenkins-values.yaml
├── scripts/
│   ├── deploy.sh
│   └── cleanup.sh
└── README.md
```

#### Implementation Steps

1. **Terraform Configuration**
   - Configure Kubernetes and Helm providers
   - Create namespace for Jenkins
   - Deploy Jenkins using Helm chart via Terraform
   - Configure persistent volume for Jenkins data
   - Set up port forwarding service

2. **Jenkins Configuration**
   - Use official Jenkins Helm chart
   - Configure Kubernetes plugin for pod-based agents
   - Disable security for learning environment
   - Set minimal resource limits
   - Configure Ubuntu-based job pods

3. **Kubernetes Resources Distribution**
   - **Namespace**: jenkins (isolated environment)
   - **Storage**: 
     - PersistentVolume: jenkins-pv (hostPath on single minikube node)
     - PersistentVolumeClaim: jenkins-pvc (20Gi)
   - **Networking**: 
     - Service: jenkins-service (NodePort for localhost access)
     - Ingress: Not needed (using NodePort + port-forward)
   - **Security**: 
     - ServiceAccount: jenkins-sa
     - ClusterRole: jenkins-cluster-role (pod management permissions)
     - ClusterRoleBinding: jenkins-cluster-binding
   - **Workloads**:
     - Deployment: jenkins-controller (1 replica on single node)
     - Dynamic Pods: jenkins-agent-* (ephemeral, up to 10 concurrent)

4. **Job Configuration**
   - Configure Kubernetes cloud in Jenkins
   - Set up pod templates for Ubuntu-based agents
   - Configure resource limits: 100m CPU, 256Mi memory per pod
   - Set maximum 10 concurrent pods

#### Technical Requirements

- **Minikube Cluster Architecture**:
  - **Topology**: Single-node cluster (minikube default)
  - **Node configuration**: 1 control-plane node (also serves as worker)
  - **Resources**: 4 CPUs, 4Gi memory allocated to the single node
  - **Driver**: docker (recommended for Mac)
  - **Kubernetes version**: latest stable
  - **Required addons**: 
    - storage-provisioner (for PersistentVolumes)
    - default-storageclass (for dynamic provisioning)
    - metrics-server (for resource monitoring)

- **Jenkins Controller**: 
  - Image: jenkins/jenkins:lts
  - Resources: 500m CPU, 1Gi memory
  - Port: 8080
  - Volume: 20Gi persistent storage

- **Job Pods**:
  - Base image: ubuntu:latest
  - Resources: 100m CPU, 256Mi memory
  - Ephemeral lifecycle
  - Maximum 10 concurrent pods

- **Networking**:
  - Jenkins accessible via localhost:8080
  - Use minikube service or port-forward
  - Internal cluster communication for job pods

#### Deployment Process

1. **Minikube Cluster Setup**
   - Start single-node minikube cluster: `minikube start --cpus=4 --memory=4096 --driver=docker`
   - Enable required addons: `minikube addons enable storage-provisioner default-storageclass metrics-server`
   - Verify cluster status and node readiness
   - Confirm kubectl context points to minikube cluster

2. **Infrastructure Deployment**
   - Initialize Terraform workspace
   - Run Terraform to deploy all Kubernetes resources
   - Verify Jenkins deployment and pod readiness

3. **Jenkins Configuration**
   - Access Jenkins UI via port-forward or minikube service
   - Configure Kubernetes plugin for pod-based agents
   - Set up Ubuntu pod templates with resource limits

4. **Testing & Validation**
   - Create sample "Hello World" job
   - Test single job execution in ephemeral pod
   - Test parallel job execution (up to 10 concurrent)
   - Verify pod cleanup after job completion

#### Success Criteria

- Jenkins UI accessible at localhost:8080
- Can create and run jobs successfully
- Jobs execute in ephemeral Kubernetes pods
- Pods terminate after job completion
- Support 10 parallel job executions
- Jenkins data persists across restarts

