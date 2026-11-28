# Copyright 2026 Canonical Ltd.
# See LICENSE file for licensing details.

locals {
  # Name of the mlflow model (falls back to "mlflow" when deploying into an
  # existing model referenced only by UUID).
  mlflow_model_name = var.create_model ? juju_model.mlflow[0].name : "mlflow"

  # Standalone Charms
  s3_integrator_channel = "2/edge"

  # Istio Component (ambient gateways + beacon)
  # NOTE: the ambient IAM architecture needs the istio-ingress-route,
  # gateway-metadata and istio-request-auth endpoints, which are currently only
  # published on the `dev/edge` channel of the Istio charms (2/* and 1/* predate
  # them). Move these back to a stable track once those endpoints graduate.
  istio_channel             = "dev/edge"
  istio_ingress_k8s_channel = local.istio_channel
  istio_beacon_k8s_channel  = local.istio_channel

  # IAM Auth Charms (ambient)
  oauth2_proxy_channel                        = "latest/edge"
  request_authentication_configurator_channel = var.release == "1.11" ? "1.0/edge" : "latest/edge"

  # MLflow Component
  # TODO: restore this when MLflow 3 is promoted to all risks on the latest track and to "3.15/stable":
  # mlflow_channel = var.release == "1.11" ? "3.15/${var.risk}" : "latest/${var.risk}"
  mlflow_channel = "latest/edge"

  # SPIFFE principal of the platform namespace's waypoint proxy, required by
  # mlflow-server's `istio_waypoint_principal` config when related over
  # `service-mesh` (ambient). The waypoint name is derived by the
  # istio-beacon-k8s charm as `<model>-istio-beacon-k8s-waypoint`.
  istio_waypoint_principal = "cluster.local/ns/${local.mlflow_model_name}/sa/${local.mlflow_model_name}-istio-beacon-k8s-waypoint"

  ui_istio_ingress_route = {
    kind     = "endpoint"
    name     = module.ingress.provides.istio_ingress_k8s_ui.istio_ingress_route.name
    endpoint = module.ingress.provides.istio_ingress_k8s_ui.istio_ingress_route.endpoint
  }

  m2m_istio_ingress_route = {
    kind     = "endpoint"
    name     = module.ingress.provides.istio_ingress_k8s_m2m.istio_ingress_route.name
    endpoint = module.ingress.provides.istio_ingress_k8s_m2m.istio_ingress_route.endpoint
  }

  # Beacon service-mesh (bare {name,endpoint}); service_mesh adds kind for the
  # component inputs that expect it.
  beacon = {
    name     = module.istio.provides.istio_beacon_k8s_service_mesh.name
    endpoint = module.istio.provides.istio_beacon_k8s_service_mesh.endpoint
  }

  service_mesh = local.beacon == null ? null : {
    kind     = "endpoint"
    name     = local.beacon.name
    endpoint = local.beacon.endpoint
  }

}

