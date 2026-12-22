output "kubernetes_operator_oauth_client_id" {
  description = "OAuth client ID for Helm: oauth.clientId"
  value       = tailscale_oauth_client.kubernetes_operator.id
}

output "kubernetes_operator_oauth_client_secret" {
  description = "OAuth client secret for Helm: oauth.clientSecret (shown once in state; treat as secret)."
  value       = tailscale_oauth_client.kubernetes_operator.key
  sensitive   = true
}