This component deploys the ambient beacon and, when `istio_ingress_config` is
null, a local Istio control plane. Pass `provides.istio_ingress_config` to the
ingress component and `provides.istio_beacon_k8s_service_mesh` to components
that require the service mesh.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.6 |
| <a name="requirement_juju"></a> [juju](#requirement\_juju) | >= 1.1.1 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_istio_beacon_k8s"></a> [istio\_beacon\_k8s](#module\_istio\_beacon\_k8s) | git::https://github.com/canonical/service-mesh//charms/istio-beacon-k8s/terraform | 7ee9a3d468dbc85ae6e1492de1ba2b83015e8870 |
| <a name="module_istio_k8s"></a> [istio\_k8s](#module\_istio\_k8s) | git::https://github.com/canonical/istio-k8s-operator//terraform | 7b1162ba3a9b2af6896545f51e64dd21cc44ee39 |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_istio_beacon_k8s"></a> [istio\_beacon\_k8s](#input\_istio\_beacon\_k8s) | Configuration for istio-beacon-k8s application | <pre>object({<br/>    channel     = optional(string, "2/stable")<br/>    revision    = optional(number)<br/>    units       = optional(number, 1)<br/>    constraints = optional(string)<br/>    config      = optional(map(string), {})<br/>  })</pre> | `{}` | no |
| <a name="input_istio_ingress_config"></a> [istio\_ingress\_config](#input\_istio\_ingress\_config) | Optional external istio-k8s:istio-ingress-config provider. Supports a<br/>same-model endpoint or cross-model offer. When null, deploy istio-k8s. | <pre>object({<br/>    kind     = string<br/>    name     = optional(string, null)<br/>    endpoint = optional(string, null)<br/>    url      = optional(string, null)<br/>  })</pre> | `null` | no |
| <a name="input_istio_k8s"></a> [istio\_k8s](#input\_istio\_k8s) | Configuration for the local istio-k8s control plane, deployed when istio\_ingress\_config is null | <pre>object({<br/>    channel     = optional(string, "2/stable")<br/>    revision    = optional(number)<br/>    units       = optional(number, 1)<br/>    constraints = optional(string)<br/>    config      = optional(map(string), {})<br/>  })</pre> | `{}` | no |
| <a name="input_model_uuid"></a> [model\_uuid](#input\_model\_uuid) | UUID of the Juju model where Istio Ambient is deployed | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_components"></a> [components](#output\_components) | Map of deployed Istio applications |
| <a name="output_provides"></a> [provides](#output\_provides) | Map of endpoints provided by Istio |
| <a name="output_requires"></a> [requires](#output\_requires) | Map of endpoints required by Istio |
<!-- END_TF_DOCS -->
