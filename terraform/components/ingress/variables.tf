# Copyright 2026 Canonical Ltd.
# See LICENSE file for licensing details.

variable "model_uuid" {
  description = "UUID of the Juju model where ingress is deployed"
  type        = string
  nullable    = false
}

variable "istio_ingress_config" {
  description = "Optional Istio control-plane ingress-config endpoint or offer"
  type = object({
    kind     = string
    name     = optional(string)
    endpoint = optional(string)
    url      = optional(string)
  })
  default = null

  validation {
    condition = var.istio_ingress_config == null ? true : (
      var.istio_ingress_config.kind == "endpoint" ?
      try(trimspace(var.istio_ingress_config.name) != "" && trimspace(var.istio_ingress_config.endpoint) != "", false) :
      var.istio_ingress_config.kind == "offer" ? try(trimspace(var.istio_ingress_config.url) != "", false) : false
    )
    error_message = "istio_ingress_config must specify a non-empty name and endpoint or an offer URL."
  }
}

variable "service_mesh" {
  description = "Service mesh endpoint or offer for the built-in authentication applications"
  type = object({
    kind     = string
    name     = optional(string)
    endpoint = optional(string)
    url      = optional(string)
  })
  default = null

  validation {
    condition = var.service_mesh == null ? true : (
      var.service_mesh.kind == "endpoint" ?
      try(trimspace(var.service_mesh.name) != "" && trimspace(var.service_mesh.endpoint) != "", false) :
      var.service_mesh.kind == "offer" ? try(trimspace(var.service_mesh.url) != "", false) : false
    )
    error_message = "service_mesh must specify a non-empty name and endpoint or an offer URL."
  }
}

variable "oauth" {
  description = "External OAuth endpoint or offer; when null, Dex and OIDC are deployed"
  type = object({
    kind     = string
    name     = optional(string)
    endpoint = optional(string)
    url      = optional(string)
  })
  default = null

  validation {
    condition = var.oauth == null ? true : (
      var.oauth.kind == "endpoint" ?
      try(trimspace(var.oauth.name) != "" && trimspace(var.oauth.endpoint) != "", false) :
      var.oauth.kind == "offer" ? try(trimspace(var.oauth.url) != "", false) : false
    )
    error_message = "oauth must specify a non-empty name and endpoint or an offer URL."
  }
}

variable "ca_cert" {
  description = "Optional CA certificate endpoint or offer for oauth2-proxy"
  type = object({
    kind     = string
    name     = optional(string)
    endpoint = optional(string)
    url      = optional(string)
  })
  default = null

  validation {
    condition = var.ca_cert == null ? true : (
      var.ca_cert.kind == "endpoint" ?
      try(trimspace(var.ca_cert.name) != "" && trimspace(var.ca_cert.endpoint) != "", false) :
      var.ca_cert.kind == "offer" ? try(trimspace(var.ca_cert.url) != "", false) : false
    )
    error_message = "ca_cert must specify a non-empty name and endpoint or an offer URL."
  }
}

variable "certificates" {
  description = "Optional TLS certificates provider endpoint or offer for the ingress gateways"
  type = object({
    kind     = string
    name     = optional(string)
    endpoint = optional(string)
    url      = optional(string)
  })
  default = null

  validation {
    condition = var.certificates == null ? true : (
      var.certificates.kind == "endpoint" ?
      try(trimspace(var.certificates.name) != "" && trimspace(var.certificates.endpoint) != "", false) :
      var.certificates.kind == "offer" ? try(trimspace(var.certificates.url) != "", false) : false
    )
    error_message = "certificates must specify a non-empty name and endpoint or an offer URL."
  }
}

variable "istio_ingress_k8s_ui" {
  description = "Configuration for the always-deployed UI ingress gateway"
  type = object({
    app_name    = optional(string, "istio-ingress-k8s-ui")
    channel     = optional(string, "dev/edge")
    revision    = optional(number)
    units       = optional(number, 1)
    constraints = optional(string)
    config      = optional(map(string), {})
  })
  default  = {}
  nullable = false

  validation {
    condition     = try(trimspace(var.istio_ingress_k8s_ui.app_name) != "", false)
    error_message = "The UI gateway must have a non-empty app_name."
  }
}

variable "istio_ingress_k8s_m2m" {
  description = "Configuration for the M2M gateway; null disables it unless OAuth is configured"
  type = object({
    app_name    = optional(string, "istio-ingress-k8s-m2m")
    channel     = optional(string, "dev/edge")
    revision    = optional(number)
    units       = optional(number, 1)
    constraints = optional(string)
    config      = optional(map(string), {})
  })
  default = null

  validation {
    condition     = var.istio_ingress_k8s_m2m == null ? true : try(trimspace(var.istio_ingress_k8s_m2m.app_name) != "", false)
    error_message = "The M2M gateway must have a non-empty app_name."
  }
}

variable "oauth2_proxy" {
  description = "Configuration for oauth2-proxy"
  type = object({
    channel  = optional(string, "latest/stable")
    revision = optional(number)
    config   = optional(map(string), {})
  })
  default = {}
}

variable "request_authentication_configurator" {
  description = "Configuration for request-authentication-configurator"
  type = object({
    channel  = optional(string, "latest/stable")
    revision = optional(number)
    config   = optional(map(string), {})
  })
  default = {}
}

variable "dex_auth" {
  description = "Configuration for the built-in Dex application"
  type = object({
    channel     = optional(string, "2.41/stable")
    revision    = optional(number)
    units       = optional(number, 1)
    trust       = optional(bool, true)
    constraints = optional(string)
    config      = optional(map(string), {})
    resources   = optional(map(string), {})
  })
  default = {}
}

variable "oidc_gatekeeper" {
  description = "Configuration for the built-in OIDC gatekeeper"
  type = object({
    channel     = optional(string, "ckf-1.10/stable")
    revision    = optional(number)
    units       = optional(number, 1)
    trust       = optional(bool, true)
    constraints = optional(string)
    config      = optional(map(string), {})
    resources   = optional(map(string), {})
  })
  default = {}
}
