# Copyright 2026 Canonical Ltd.
# See LICENSE file for licensing details.

mock_provider "juju" {}

variables {
  model_uuid = "11111111-1111-4111-8111-111111111111"
  service_mesh = {
    kind     = "endpoint"
    name     = "istio-beacon-k8s"
    endpoint = "service-mesh"
  }
}

run "built_in_authentication" {
  command = plan

  variables {
    istio_ingress_k8s_ui = { app_name = "istio-ingress-k8s" }
  }

  assert {
    condition     = length(module.auth) == 1 && length(module.oauth2_proxy) == 0 && length(module.istio_ingress_k8s_m2m) == 0
    error_message = "Built-in authentication must deploy Dex and only the UI gateway by default."
  }
  assert {
    condition     = output.components.istio_ingress_k8s_ui.name == "istio-ingress-k8s" && output.components.istio_ingress_k8s_m2m == null && output.provides.istio_ingress_k8s_m2m == null
    error_message = "The UI gateway must be exposed and absent M2M outputs must be null."
  }
  assert {
    condition     = output.provides.istio_ingress_k8s_ui.istio_ingress_route.endpoint == "istio-ingress-route" && output.provides.istio_ingress_k8s_ui.ingress.endpoint == "ingress-unauthenticated"
    error_message = "The UI gateway must expose ingress endpoints."
  }
  assert {
    condition     = length(juju_integration.istio_ingress_ui_certificates) == 0 && length(juju_integration.istio_ingress_m2m_certificates) == 0
    error_message = "No certificate integrations should be created without a provider."
  }
  assert {
    condition     = !contains(keys(output.requires), "istio_ingress_k8s_ui") && !contains(keys(output.requires), "istio_ingress_k8s_m2m") && length(juju_integration.istio_ingress_ui_config) == 0
    error_message = "Ingress configuration must be an input, and no integration should be created without it."
  }
  assert {
    condition     = contains([for app in juju_integration.forward_auth.application : app.name], module.auth[0].components.oidc_gatekeeper.name)
    error_message = "The UI gateway must use the built-in OIDC gatekeeper for forward authentication."
  }
  assert {
    condition     = length(juju_integration.dex_auth_istio_ingress_route_unauthenticated) == 1 && contains([for app in juju_integration.dex_auth_istio_ingress_route_unauthenticated[0].application : app.name], module.auth[0].components.dex_auth.name) && contains([for app in juju_integration.dex_auth_istio_ingress_route_unauthenticated[0].application : app.name], "istio-ingress-k8s") && alltrue([for app in juju_integration.dex_auth_istio_ingress_route_unauthenticated[0].application : app.endpoint == "istio-ingress-route-unauthenticated"])
    error_message = "Dex must be related to the UI gateway's unauthenticated route."
  }
  assert {
    condition     = length(juju_integration.oidc_gatekeeper_istio_ingress_route_unauthenticated) == 1 && contains([for app in juju_integration.oidc_gatekeeper_istio_ingress_route_unauthenticated[0].application : app.name], module.auth[0].components.oidc_gatekeeper.name) && contains([for app in juju_integration.oidc_gatekeeper_istio_ingress_route_unauthenticated[0].application : app.name], "istio-ingress-k8s") && alltrue([for app in juju_integration.oidc_gatekeeper_istio_ingress_route_unauthenticated[0].application : app.endpoint == "istio-ingress-route-unauthenticated"])
    error_message = "OIDC gatekeeper must be related to the UI gateway's unauthenticated route."
  }
}

run "external_oauth" {
  command = plan

  variables {
    oauth                               = { kind = "offer", url = "admin/iam.oauth" }
    ca_cert                             = { kind = "offer", url = "admin/iam.send-ca-cert" }
    certificates                        = { kind = "offer", url = "admin/certs.certificates" }
    istio_ingress_config                = { kind = "offer", url = "admin/istio.ingress-config" }
    request_authentication_configurator = { config = { "user-id-header-name" = "kubeflow-userid" } }
    istio_ingress_k8s_ui                = { app_name = "custom-ui" }
    istio_ingress_k8s_m2m               = { app_name = "custom-m2m" }
  }

  assert {
    condition     = length(module.auth) == 0 && length(module.oauth2_proxy) == 1 && length(module.request_authentication_configurator) == 1 && length(module.istio_ingress_k8s_m2m) == 1
    error_message = "External OAuth must deploy both gateways and the OAuth authentication stack."
  }
  assert {
    condition     = length(juju_integration.dex_auth_istio_ingress_route_unauthenticated) == 0 && length(juju_integration.oidc_gatekeeper_istio_ingress_route_unauthenticated) == 0
    error_message = "External OAuth must not create built-in authentication route integrations."
  }
  assert {
    condition     = output.components.istio_ingress_k8s_ui.name == "custom-ui" && output.components.istio_ingress_k8s_m2m.name == "custom-m2m" && output.provides.istio_ingress_k8s_m2m.istio_ingress_route.endpoint == "istio-ingress-route"
    error_message = "Independent gateway settings and M2M endpoints must be exposed."
  }
  assert {
    condition     = length(juju_integration.istio_ingress_ui_certificates) == 1 && length(juju_integration.istio_ingress_m2m_certificates) == 1 && contains([for app in juju_integration.istio_ingress_ui_certificates[0].application : app.offer_url], "admin/certs.certificates") && contains([for app in juju_integration.istio_ingress_m2m_certificates[0].application : app.offer_url], "admin/certs.certificates") && contains([for app in juju_integration.istio_ingress_ui_certificates[0].application : app.name], "custom-ui") && contains([for app in juju_integration.istio_ingress_m2m_certificates[0].application : app.name], "custom-m2m")
    error_message = "Both gateways must consume the certificate offer."
  }
  assert {
    condition     = length(juju_integration.istio_ingress_ui_config) == 1 && contains([for app in juju_integration.istio_ingress_ui_config[0].application : app.offer_url], "admin/istio.ingress-config") && contains([for app in juju_integration.istio_ingress_ui_config[0].application : app.name], "custom-ui")
    error_message = "The UI gateway must consume the control-plane offer."
  }
  assert {
    condition     = contains([for app in juju_integration.forward_auth.application : app.name], module.oauth2_proxy[0].application.name) && contains([for app in juju_integration.oauth2_proxy_ingress[0].application : app.endpoint], "ingress-unauthenticated")
    error_message = "OAuth must provide UI forward authentication and an unauthenticated login route."
  }
  assert {
    condition     = contains([for app in juju_integration.request_auth_ui[0].application : app.endpoint], "request-auth-ui") && contains([for app in juju_integration.request_auth_m2m[0].application : app.endpoint], "request-auth-m2m")
    error_message = "Each gateway must use its matching request-auth endpoint."
  }
}

run "oauth_enables_default_m2m" {
  command = plan
  variables {
    oauth = { kind = "offer", url = "admin/iam.oauth" }
  }
  assert {
    condition     = length(module.istio_ingress_k8s_m2m) == 1 && output.components.istio_ingress_k8s_m2m.name == "istio-ingress-k8s-m2m"
    error_message = "OAuth must deploy the default M2M gateway even without explicit configuration."
  }
}

run "optional_m2m_without_oauth" {
  command = plan
  variables {
    istio_ingress_k8s_m2m = { app_name = "optional-m2m" }
    certificates          = { kind = "endpoint", name = "certificate-provider", endpoint = "certificates" }
  }
  assert {
    condition     = length(module.istio_ingress_k8s_m2m) == 1 && output.components.istio_ingress_k8s_m2m.name == "optional-m2m" && length(juju_integration.request_auth_m2m) == 0
    error_message = "Explicit M2M configuration must deploy a gateway without enabling OAuth."
  }
  assert {
    condition     = length(juju_integration.istio_ingress_ui_certificates) == 1 && length(juju_integration.istio_ingress_m2m_certificates) == 1 && contains([for app in juju_integration.istio_ingress_ui_certificates[0].application : app.name], "certificate-provider") && contains([for app in juju_integration.istio_ingress_m2m_certificates[0].application : app.name], "optional-m2m")
    error_message = "The in-model certificate provider must be related to both deployed gateways."
  }
}

run "ui_only_certificates" {
  command = plan
  variables {
    certificates = { kind = "endpoint", name = "certificate-provider", endpoint = "certificates" }
  }
  assert {
    condition     = length(juju_integration.istio_ingress_ui_certificates) == 1 && length(juju_integration.istio_ingress_m2m_certificates) == 0
    error_message = "A certificate provider must be related only to deployed gateways."
  }
}

run "local_istio_control_plane" {
  command = plan
  variables {
    istio_ingress_config = { kind = "endpoint", name = "istio-k8s", endpoint = "istio-ingress-config" }
  }
  assert {
    condition     = length(juju_integration.istio_ingress_ui_config) == 1 && contains([for app in juju_integration.istio_ingress_ui_config[0].application : app.name], "istio-k8s") && contains([for app in juju_integration.istio_ingress_ui_config[0].application : app.name], "istio-ingress-k8s-ui") && alltrue([for app in juju_integration.istio_ingress_ui_config[0].application : app.endpoint == "istio-ingress-config"])
    error_message = "The UI gateway must be related to the local Istio control plane."
  }
}

run "istio_control_plane_requires_endpoint" {
  command = plan
  variables {
    istio_ingress_config = { kind = "endpoint", name = "istio-k8s" }
  }
  expect_failures = [var.istio_ingress_config]
}

run "certificates_require_endpoint" {
  command = plan
  variables {
    certificates = { kind = "endpoint", name = "certificate-provider" }
  }
  expect_failures = [var.certificates]
}

run "oauth_requires_endpoint" {
  command = plan
  variables {
    oauth = { kind = "endpoint", name = "hydra" }
  }
  expect_failures = [var.oauth]
}
