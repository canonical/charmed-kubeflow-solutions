# Copyright 2026 Canonical Ltd.
# See LICENSE file for licensing details.

output "components" {
  description = "Map of deployed Istio applications"
  value = {
    istio_k8s        = var.istio_ingress_config == null ? { name = module.istio_k8s[0].app_name } : null
    istio_beacon_k8s = { name = module.istio_beacon_k8s.app_name }
  }
}

output "provides" {
  description = "Map of endpoints provided by Istio"
  value = {
    istio_ingress_config = var.istio_ingress_config == null ? {
      kind     = "endpoint"
      name     = module.istio_k8s[0].app_name
      endpoint = "istio-ingress-config"
      url      = null
    } : var.istio_ingress_config
    istio_beacon_k8s_service_mesh     = { name = module.istio_beacon_k8s.app_name, endpoint = "service-mesh" }
    istio_beacon_k8s_provide_cmr_mesh = { name = module.istio_beacon_k8s.app_name, endpoint = "provide-cmr-mesh" }
    istio_beacon_k8s_metrics_endpoint = { name = module.istio_beacon_k8s.app_name, endpoint = "metrics-endpoint" }
  }
}

output "requires" {
  description = "Map of endpoints required by Istio"
  value       = {}
}
