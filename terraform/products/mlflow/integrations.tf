# Copyright 2026 Canonical Ltd.
# See LICENSE file for licensing details.

resource "juju_integration" "istio_ingress_m2m_config" {
  model_uuid = var.create_model ? juju_model.mlflow[0].uuid : var.model_uuid

  application {
    name     = module.ingress.components.istio_ingress_k8s_m2m.name
    endpoint = "istio-ingress-config"
  }
  application {
    name      = module.istio.provides.istio_ingress_config.kind == "endpoint" ? module.istio.provides.istio_ingress_config.name : null
    endpoint  = module.istio.provides.istio_ingress_config.kind == "endpoint" ? module.istio.provides.istio_ingress_config.endpoint : null
    offer_url = module.istio.provides.istio_ingress_config.kind == "offer" ? module.istio.provides.istio_ingress_config.url : null
  }
}
