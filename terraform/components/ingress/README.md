# Ingress component

Deploys ingress gateways and their authentication stack. With an `oauth`
endpoint or offer, it deploys oauth2-proxy and request-authentication-configurator
and both gateways. Without OAuth it deploys Dex and OIDC and only the UI
gateway by default; setting `istio_ingress_k8s_m2m` also deploys M2M.
`service_mesh` connects the built-in authentication applications to the beacon.

Gateway applications and endpoints are exposed separately as
`istio_ingress_k8s_ui` and `istio_ingress_k8s_m2m` in `components` and
`provides`. M2M outputs are null when not deployed. The `ingress` output refers
to `ingress-unauthenticated`. Set `istio_ingress_config` to a control-plane
endpoint or offer to automatically integrate it with the UI gateway.
Set `certificates` to a same-model endpoint or cross-model offer to relate the
certificate provider to each deployed gateway; omit it to leave TLS unrelated.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.6 |
| <a name="requirement_juju"></a> [juju](#requirement\_juju) | >= 1.1.1 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_juju"></a> [juju](#provider\_juju) | >= 1.1.1 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_auth"></a> [auth](#module\_auth) | ../auth | n/a |
| <a name="module_istio_ingress_k8s_m2m"></a> [istio\_ingress\_k8s\_m2m](#module\_istio\_ingress\_k8s\_m2m) | git::https://github.com/canonical/service-mesh//charms/istio-ingress-k8s/terraform | 7ee9a3d468dbc85ae6e1492de1ba2b83015e8870 |
| <a name="module_istio_ingress_k8s_ui"></a> [istio\_ingress\_k8s\_ui](#module\_istio\_ingress\_k8s\_ui) | git::https://github.com/canonical/service-mesh//charms/istio-ingress-k8s/terraform | 7ee9a3d468dbc85ae6e1492de1ba2b83015e8870 |
| <a name="module_oauth2_proxy"></a> [oauth2\_proxy](#module\_oauth2\_proxy) | ../../charms/oauth2-proxy-k8s | n/a |
| <a name="module_request_authentication_configurator"></a> [request\_authentication\_configurator](#module\_request\_authentication\_configurator) | ../../charms/request-authentication-configurator | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [juju_integration.dex_auth_istio_ingress_route_unauthenticated](https://registry.terraform.io/providers/juju/juju/latest/docs/resources/integration) | resource |
| [juju_integration.forward_auth](https://registry.terraform.io/providers/juju/juju/latest/docs/resources/integration) | resource |
| [juju_integration.istio_ingress_m2m_certificates](https://registry.terraform.io/providers/juju/juju/latest/docs/resources/integration) | resource |
| [juju_integration.istio_ingress_ui_certificates](https://registry.terraform.io/providers/juju/juju/latest/docs/resources/integration) | resource |
| [juju_integration.istio_ingress_ui_config](https://registry.terraform.io/providers/juju/juju/latest/docs/resources/integration) | resource |
| [juju_integration.oauth2_proxy_ingress](https://registry.terraform.io/providers/juju/juju/latest/docs/resources/integration) | resource |
| [juju_integration.oidc_gatekeeper_istio_ingress_route_unauthenticated](https://registry.terraform.io/providers/juju/juju/latest/docs/resources/integration) | resource |
| [juju_integration.request_auth_m2m](https://registry.terraform.io/providers/juju/juju/latest/docs/resources/integration) | resource |
| [juju_integration.request_auth_ui](https://registry.terraform.io/providers/juju/juju/latest/docs/resources/integration) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_ca_cert"></a> [ca\_cert](#input\_ca\_cert) | Optional CA certificate endpoint or offer for oauth2-proxy | <pre>object({<br/>    kind     = string<br/>    name     = optional(string)<br/>    endpoint = optional(string)<br/>    url      = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_certificates"></a> [certificates](#input\_certificates) | Optional TLS certificates provider endpoint or offer for the ingress gateways | <pre>object({<br/>    kind     = string<br/>    name     = optional(string)<br/>    endpoint = optional(string)<br/>    url      = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_dex_auth"></a> [dex\_auth](#input\_dex\_auth) | Configuration for the built-in Dex application | <pre>object({<br/>    channel     = optional(string, "2.41/stable")<br/>    revision    = optional(number)<br/>    units       = optional(number, 1)<br/>    trust       = optional(bool, true)<br/>    constraints = optional(string)<br/>    config      = optional(map(string), {})<br/>    resources   = optional(map(string), {})<br/>  })</pre> | `{}` | no |
| <a name="input_istio_ingress_config"></a> [istio\_ingress\_config](#input\_istio\_ingress\_config) | Optional Istio control-plane ingress-config endpoint or offer | <pre>object({<br/>    kind     = string<br/>    name     = optional(string)<br/>    endpoint = optional(string)<br/>    url      = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_istio_ingress_k8s_m2m"></a> [istio\_ingress\_k8s\_m2m](#input\_istio\_ingress\_k8s\_m2m) | Configuration for the M2M gateway; null disables it unless OAuth is configured | <pre>object({<br/>    app_name    = optional(string, "istio-ingress-k8s-m2m")<br/>    channel     = optional(string, "dev/edge")<br/>    revision    = optional(number)<br/>    units       = optional(number, 1)<br/>    constraints = optional(string)<br/>    config      = optional(map(string), {})<br/>  })</pre> | `null` | no |
| <a name="input_istio_ingress_k8s_ui"></a> [istio\_ingress\_k8s\_ui](#input\_istio\_ingress\_k8s\_ui) | Configuration for the always-deployed UI ingress gateway | <pre>object({<br/>    app_name    = optional(string, "istio-ingress-k8s-ui")<br/>    channel     = optional(string, "dev/edge")<br/>    revision    = optional(number)<br/>    units       = optional(number, 1)<br/>    constraints = optional(string)<br/>    config      = optional(map(string), {})<br/>  })</pre> | `{}` | no |
| <a name="input_model_uuid"></a> [model\_uuid](#input\_model\_uuid) | UUID of the Juju model where ingress is deployed | `string` | n/a | yes |
| <a name="input_oauth"></a> [oauth](#input\_oauth) | External OAuth endpoint or offer; when null, Dex and OIDC are deployed | <pre>object({<br/>    kind     = string<br/>    name     = optional(string)<br/>    endpoint = optional(string)<br/>    url      = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_oauth2_proxy"></a> [oauth2\_proxy](#input\_oauth2\_proxy) | Configuration for oauth2-proxy | <pre>object({<br/>    channel  = optional(string, "latest/stable")<br/>    revision = optional(number)<br/>    config   = optional(map(string), {})<br/>  })</pre> | `{}` | no |
| <a name="input_oidc_gatekeeper"></a> [oidc\_gatekeeper](#input\_oidc\_gatekeeper) | Configuration for the built-in OIDC gatekeeper | <pre>object({<br/>    channel     = optional(string, "ckf-1.10/stable")<br/>    revision    = optional(number)<br/>    units       = optional(number, 1)<br/>    trust       = optional(bool, true)<br/>    constraints = optional(string)<br/>    config      = optional(map(string), {})<br/>    resources   = optional(map(string), {})<br/>  })</pre> | `{}` | no |
| <a name="input_request_authentication_configurator"></a> [request\_authentication\_configurator](#input\_request\_authentication\_configurator) | Configuration for request-authentication-configurator | <pre>object({<br/>    channel  = optional(string, "latest/stable")<br/>    revision = optional(number)<br/>    config   = optional(map(string), {})<br/>  })</pre> | `{}` | no |
| <a name="input_service_mesh"></a> [service\_mesh](#input\_service\_mesh) | Service mesh endpoint or offer for the built-in authentication applications | <pre>object({<br/>    kind     = string<br/>    name     = optional(string)<br/>    endpoint = optional(string)<br/>    url      = optional(string)<br/>  })</pre> | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_components"></a> [components](#output\_components) | Map of deployed ingress and authentication applications |
| <a name="output_provides"></a> [provides](#output\_provides) | Map of provided endpoints for the UI and M2M gateways |
| <a name="output_requires"></a> [requires](#output\_requires) | Map of required endpoints for authentication applications |
<!-- END_TF_DOCS -->
