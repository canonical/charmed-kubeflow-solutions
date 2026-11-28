# Copyright 2026 Canonical Ltd.
# See LICENSE file for licensing details.

locals {
  ui_name  = module.istio_ingress_k8s_ui.app_name
  m2m_name = local.deploy_m2m ? module.istio_ingress_k8s_m2m[0].app_name : null
}

output "components" {
  description = "Map of deployed ingress and authentication applications"
  value = merge({
    istio_ingress_k8s_ui  = { name = local.ui_name }
    istio_ingress_k8s_m2m = local.deploy_m2m ? { name = local.m2m_name } : null
    }, var.oauth == null ? module.auth[0].components : {
    oauth2_proxy                        = module.oauth2_proxy[0].application
    request_authentication_configurator = module.request_authentication_configurator[0].application
  })
}

output "provides" {
  description = "Map of provided endpoints for the UI and M2M gateways"
  value = merge({
    istio_ingress_k8s_ui = {
      gateway                 = { name = local.ui_name, endpoint = "gateway" }
      ingress                 = { name = local.ui_name, endpoint = "ingress-unauthenticated" }
      ingress_unauthenticated = { name = local.ui_name, endpoint = "ingress-unauthenticated" }
      istio_ingress_route     = { name = local.ui_name, endpoint = "istio-ingress-route" }
      gateway_metadata        = { name = local.ui_name, endpoint = "gateway-metadata" }
      metrics_endpoint        = { name = local.ui_name, endpoint = "metrics-endpoint" }
    }
    istio_ingress_k8s_m2m = local.deploy_m2m ? {
      gateway                 = { name = local.m2m_name, endpoint = "gateway" }
      ingress                 = { name = local.m2m_name, endpoint = "ingress-unauthenticated" }
      ingress_unauthenticated = { name = local.m2m_name, endpoint = "ingress-unauthenticated" }
      istio_ingress_route     = { name = local.m2m_name, endpoint = "istio-ingress-route" }
      gateway_metadata        = { name = local.m2m_name, endpoint = "gateway-metadata" }
      metrics_endpoint        = { name = local.m2m_name, endpoint = "metrics-endpoint" }
    } : null
  }, var.oauth == null ? module.auth[0].provides : {})
}

output "requires" {
  description = "Map of required endpoints for authentication applications"
  value       = var.oauth == null ? module.auth[0].requires : {}
}
