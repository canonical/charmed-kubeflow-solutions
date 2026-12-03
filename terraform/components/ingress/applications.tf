# Copyright 2026 Canonical Ltd.
# See LICENSE file for licensing details.

locals {
  deploy_m2m = var.oauth != null || var.istio_ingress_k8s_m2m != null
  m2m_config = var.istio_ingress_k8s_m2m == null ? {
    app_name    = "istio-ingress-k8s-m2m"
    channel     = "dev/edge"
    revision    = null
    units       = 1
    constraints = null
    config      = {}
  } : var.istio_ingress_k8s_m2m
}

module "istio_ingress_k8s_ui" {
  source = "git::https://github.com/canonical/service-mesh//charms/istio-ingress-k8s/terraform?ref=f3c7cd585a5a2a8e36bc750274c48bd5f431051f"

  model_uuid  = var.model_uuid
  app_name    = var.istio_ingress_k8s_ui.app_name
  channel     = var.istio_ingress_k8s_ui.channel
  revision    = var.istio_ingress_k8s_ui.revision
  units       = var.istio_ingress_k8s_ui.units
  constraints = var.istio_ingress_k8s_ui.constraints
  config      = var.istio_ingress_k8s_ui.config
}

module "istio_ingress_k8s_m2m" {
  count  = local.deploy_m2m ? 1 : 0
  source = "git::https://github.com/canonical/service-mesh//charms/istio-ingress-k8s/terraform?ref=f3c7cd585a5a2a8e36bc750274c48bd5f431051f"

  model_uuid  = var.model_uuid
  app_name    = local.m2m_config.app_name
  channel     = local.m2m_config.channel
  revision    = local.m2m_config.revision
  units       = local.m2m_config.units
  constraints = local.m2m_config.constraints
  config      = local.m2m_config.config
}

module "auth" {
  count  = var.oauth == null ? 1 : 0
  source = "../auth"

  model_uuid      = var.model_uuid
  dex_auth        = var.dex_auth
  oidc_gatekeeper = var.oidc_gatekeeper
  service_mesh    = var.service_mesh
}

module "oauth2_proxy" {
  count  = var.oauth == null ? 0 : 1
  source = "../../charms/oauth2-proxy-k8s"

  model_uuid = var.model_uuid
  channel    = var.oauth2_proxy.channel
  revision   = var.oauth2_proxy.revision
  config     = var.oauth2_proxy.config
  oauth      = var.oauth
  ca_cert    = var.ca_cert
}

module "request_authentication_configurator" {
  count  = var.oauth == null ? 0 : 1
  source = "../../charms/request-authentication-configurator"

  model_uuid = var.model_uuid
  channel    = var.request_authentication_configurator.channel
  revision   = var.request_authentication_configurator.revision
  config     = var.request_authentication_configurator.config
  oauth      = var.oauth
}
