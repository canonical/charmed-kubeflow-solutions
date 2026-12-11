# Copyright 2026 Canonical Ltd.
# See LICENSE file for licensing details.

variable "model_uuid" {
  description = "UUID of the Juju model where Istio Ambient is deployed"
  type        = string
  nullable    = false
}

variable "istio_k8s" {
  description = "Configuration for the local istio-k8s control plane, deployed when istio_ingress_config is null"
  type = object({
    channel     = optional(string, "2/stable")
    revision    = optional(number)
    units       = optional(number, 1)
    constraints = optional(string)
    config      = optional(map(string), {})
  })
  default = {}
}

variable "istio_ingress_config" {
  description = <<-EOT
    Optional external istio-k8s:istio-ingress-config provider. Supports a
    same-model endpoint or cross-model offer. When null, deploy istio-k8s.
  EOT
  type = object({
    kind     = string
    name     = optional(string, null)
    endpoint = optional(string, null)
    url      = optional(string, null)
  })
  default = null

  validation {
    condition = var.istio_ingress_config == null ? true : (
      var.istio_ingress_config.kind == "endpoint" ?
      try(trimspace(var.istio_ingress_config.name) != "" && trimspace(var.istio_ingress_config.endpoint) != "", false) :
      var.istio_ingress_config.kind == "offer" ? try(trimspace(var.istio_ingress_config.url) != "", false) : false
    )
    error_message = "istio_ingress_config must specify a non-empty name and endpoint for kind \"endpoint\", or a non-empty url for kind \"offer\"."
  }
}

variable "istio_beacon_k8s" {
  description = "Configuration for istio-beacon-k8s application"
  type = object({
    channel     = optional(string, "2/stable")
    revision    = optional(number)
    units       = optional(number, 1)
    constraints = optional(string)
    config      = optional(map(string), {})
  })
  default = {}
}
