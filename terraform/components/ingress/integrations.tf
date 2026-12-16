# Copyright 2026 Canonical Ltd.
# See LICENSE file for licensing details.

resource "juju_integration" "istio_ingress_ui_config" {
  count      = var.istio_ingress_config == null ? 0 : 1
  model_uuid = var.model_uuid

  application {
    name     = module.istio_ingress_k8s_ui.app_name
    endpoint = "istio-ingress-config"
  }
  application {
    name      = var.istio_ingress_config.kind == "endpoint" ? var.istio_ingress_config.name : null
    endpoint  = var.istio_ingress_config.kind == "endpoint" ? var.istio_ingress_config.endpoint : null
    offer_url = var.istio_ingress_config.kind == "offer" ? var.istio_ingress_config.url : null
  }
}

resource "juju_integration" "istio_ingress_ui_certificates" {
  count      = var.certificates == null ? 0 : 1
  model_uuid = var.model_uuid

  application {
    name      = var.certificates.kind == "endpoint" ? var.certificates.name : null
    endpoint  = var.certificates.kind == "endpoint" ? var.certificates.endpoint : null
    offer_url = var.certificates.kind == "offer" ? var.certificates.url : null
  }
  application {
    name     = module.istio_ingress_k8s_ui.app_name
    endpoint = "certificates"
  }
}

resource "juju_integration" "istio_ingress_m2m_certificates" {
  count      = var.certificates != null && local.deploy_m2m ? 1 : 0
  model_uuid = var.model_uuid

  application {
    name      = var.certificates.kind == "endpoint" ? var.certificates.name : null
    endpoint  = var.certificates.kind == "endpoint" ? var.certificates.endpoint : null
    offer_url = var.certificates.kind == "offer" ? var.certificates.url : null
  }
  application {
    name     = module.istio_ingress_k8s_m2m[0].app_name
    endpoint = "certificates"
  }
}

resource "juju_integration" "forward_auth" {
  model_uuid = var.model_uuid

  application {
    name     = var.oauth == null ? module.auth[0].provides.oidc_gatekeeper_forward_auth.name : module.oauth2_proxy[0].provides.forward_auth.name
    endpoint = "forward-auth"
  }
  application {
    name     = module.istio_ingress_k8s_ui.app_name
    endpoint = "forward-auth"
  }
}

resource "juju_integration" "oidc_gatekeeper_istio_ingress_route_unauthenticated" {
  count      = var.oauth == null ? 1 : 0
  model_uuid = var.model_uuid

  application {
    name     = module.auth[0].requires.oidc_gatekeeper_istio_ingress_route_unauthenticated.name
    endpoint = module.auth[0].requires.oidc_gatekeeper_istio_ingress_route_unauthenticated.endpoint
  }
  application {
    name     = module.istio_ingress_k8s_ui.app_name
    endpoint = "istio-ingress-route-unauthenticated"
  }
}

resource "juju_integration" "dex_auth_istio_ingress_route_unauthenticated" {
  count      = var.oauth == null ? 1 : 0
  model_uuid = var.model_uuid

  application {
    name     = module.auth[0].requires.dex_auth_istio_ingress_route_unauthenticated.name
    endpoint = module.auth[0].requires.dex_auth_istio_ingress_route_unauthenticated.endpoint
  }
  application {
    name     = module.istio_ingress_k8s_ui.app_name
    endpoint = "istio-ingress-route-unauthenticated"
  }
}

resource "juju_integration" "oauth2_proxy_ingress" {
  count      = var.oauth == null ? 0 : 1
  model_uuid = var.model_uuid

  application {
    name     = module.oauth2_proxy[0].requires.ingress.name
    endpoint = module.oauth2_proxy[0].requires.ingress.endpoint
  }
  application {
    name     = module.istio_ingress_k8s_ui.app_name
    endpoint = "ingress-unauthenticated"
  }
}

resource "juju_integration" "request_auth_ui" {
  count      = var.oauth == null ? 0 : 1
  model_uuid = var.model_uuid

  application {
    name     = module.request_authentication_configurator[0].application.name
    endpoint = "request-auth-ui"
  }
  application {
    name     = module.istio_ingress_k8s_ui.app_name
    endpoint = "istio-request-auth"
  }
}

resource "juju_integration" "request_auth_m2m" {
  count      = var.oauth == null ? 0 : 1
  model_uuid = var.model_uuid

  application {
    name     = module.request_authentication_configurator[0].application.name
    endpoint = "request-auth-m2m"
  }
  application {
    name     = module.istio_ingress_k8s_m2m[0].app_name
    endpoint = "istio-request-auth"
  }
}
