resource "tailscale_acl" "main" {
  acl = file("${path.module}/policy.hujson")
}

resource "tailscale_oauth_client" "kubernetes_operator" {
  description = var.operator_oauth_description
  tags        = ["tag:k8s-operator"]
  scopes      = ["auth_keys", "devices:core", "services"]

  depends_on = [tailscale_acl.main]
}