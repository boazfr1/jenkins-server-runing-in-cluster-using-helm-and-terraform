variable "jenkins_namespace" {
  description = "Kubernetes namespace for Jenkins"
  type        = string
  default     = "jenkins"
}

variable "jenkins_controller_resources" {
  description = "Resource limits for Jenkins controller"
  type = object({
    cpu    = string
    memory = string
  })
  default = {
    cpu    = "500m"
    memory = "1Gi"
  }
}

variable "jenkins_agent_resources" {
  description = "Resource limits for Jenkins agent pods"
  type = object({
    cpu    = string
    memory = string
  })
  default = {
    cpu    = "100m"
    memory = "256Mi"
  }
}

variable "jenkins_storage_size" {
  description = "Size of Jenkins persistent storage"
  type        = string
  default     = "20Gi"
}

variable "max_concurrent_agents" {
  description = "Maximum number of concurrent Jenkins agent pods"
  type        = number
  default     = 10
}

variable "jenkins_service_port" {
  description = "NodePort for Jenkins service"
  type        = number
  default     = 30080
}
