output "jenkins_namespace" {
  description = "Jenkins namespace name"
  value       = kubernetes_namespace.jenkins.metadata[0].name
}

output "jenkins_service_account" {
  description = "Jenkins service account name"
  value       = kubernetes_service_account.jenkins.metadata[0].name
}

output "jenkins_access_instructions" {
  description = "Instructions to access Jenkins"
  value       = <<-EOT
    To access Jenkins:
    1. Run: kubectl port-forward -n ${kubernetes_namespace.jenkins.metadata[0].name} svc/jenkins 8080:8080
    2. Open browser to: http://localhost:8080
    3. No authentication required (security disabled for learning)
  EOT
}
