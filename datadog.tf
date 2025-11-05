resource "helm_release" "datadog" {
  depends_on = [kubernetes_secret.datadog]

  name       = "datadog"
  repository = "https://helm.datadoghq.com"
  chart      = "datadog"
  namespace  = "datadog"
  create_namespace = true

  values = [yamlencode({
    datadog = {
      site = "datadoghq.com"
      apiKeyExistingSecret = "datadog-secret"
    }
    agents = {
      enabled = true
    }
  })]
}

# Create namespace for Datadog (before secret or Helm release)
resource "kubernetes_namespace" "datadog" {
  metadata {
    name = "datadog"
  }
}


resource "kubernetes_secret" "datadog" {
  depends_on = [kubernetes_namespace.datadog]
  metadata {
    name      = "datadog-secret"
    namespace = "datadog"
  }

  data = {
    api-key = var.datadog_api_key
  }

  type = "Opaque"
}

