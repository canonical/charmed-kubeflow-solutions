# Copyright 2026 Canonical Ltd.
# See LICENSE file for licensing details.

# github-profiles-automator joins the in-model service mesh on the IAM path.
resource "juju_integration" "github_profiles_automator_service_mesh" {
  count      = local.iam ? 1 : 0
  model_uuid = var.create_model ? juju_model.kubeflow[0].uuid : var.model_uuid

  application {
    name     = module.github_profiles_automator[0].requires.service_mesh.name
    endpoint = module.github_profiles_automator[0].requires.service_mesh.endpoint
  }

  application {
    name     = module.istio.provides.istio_beacon_k8s_service_mesh.name
    endpoint = module.istio.provides.istio_beacon_k8s_service_mesh.endpoint
  }
}

# minio service-mesh integration
resource "juju_integration" "minio_service_mesh" {
  count      = local.deploy_minio ? 1 : 0
  model_uuid = var.create_model ? juju_model.kubeflow[0].uuid : var.model_uuid

  application {
    name     = module.minio[0].requires.service_mesh.name
    endpoint = module.minio[0].requires.service_mesh.endpoint
  }

  application {
    name     = local.beacon.name
    endpoint = local.beacon.endpoint
  }
}

# kserve-controller object-storage integration (minio:object-storage -> kserve-controller)
# Only deployed with the 'minio' object storage mode and when MLflow is enabled,
# since kserve uses this storage to read MLflow model artifacts
resource "juju_integration" "kserve_controller_object_storage" {
  count      = (local.deploy_minio && var.enable_mlflow && var.enable_kserve) ? 1 : 0
  model_uuid = var.create_model ? juju_model.kubeflow[0].uuid : var.model_uuid

  application {
    name     = module.kserve[0].requires.kserve_controller_object_storage.name
    endpoint = module.kserve[0].requires.kserve_controller_object_storage.endpoint
  }

  application {
    name     = module.minio[0].provides.object_storage.name
    endpoint = module.minio[0].provides.object_storage.endpoint
  }
}

# kserve-controller s3-credentials integration (s3-integrator-global:s3-credentials -> kserve-controller)
# Only deployed with the 's3' object storage mode and when MLflow is enabled, since kserve uses this storage to read MLflow model artifacts
resource "juju_integration" "kserve_controller_s3_credentials" {
  count      = (local.deploy_s3_integrator && var.enable_kserve) ? 1 : 0
  model_uuid = var.create_model ? juju_model.kubeflow[0].uuid : var.model_uuid

  application {
    name     = module.kserve[0].requires.kserve_controller_s3_credentials.name
    endpoint = module.kserve[0].requires.kserve_controller_s3_credentials.endpoint
  }

  application {
    name     = module.s3_global[0].provides.s3_credentials.name
    endpoint = module.s3_global[0].provides.s3_credentials.endpoint
  }
}

# resource-dispatcher service-mesh integration
resource "juju_integration" "resource_dispatcher_service_mesh" {
  count      = (var.enable_mlflow || var.enable_feast) ? 1 : 0
  model_uuid = var.create_model ? juju_model.kubeflow[0].uuid : var.model_uuid

  application {
    name     = module.resource_dispatcher.requires.service_mesh.name
    endpoint = module.resource_dispatcher.requires.service_mesh.endpoint
  }

  application {
    name     = local.beacon.name
    endpoint = local.beacon.endpoint
  }
}

# kserve-controller secrets integration (resource-dispatcher:secrets -> kserve-controller)
# Deployed when MLflow is enabled, or when KServe uses the S3 object storage
# backend, so the kserve-controller-s3 credentials Secret is dispatched into the
# user profile namespaces.
resource "juju_integration" "kserve_controller_secrets" {
  count      = (var.enable_mlflow || (local.deploy_s3_integrator && var.enable_kserve)) ? 1 : 0
  model_uuid = var.create_model ? juju_model.kubeflow[0].uuid : var.model_uuid

  application {
    name     = module.kserve[0].requires.kserve_controller_secrets.name
    endpoint = module.kserve[0].requires.kserve_controller_secrets.endpoint
  }

  application {
    name     = module.resource_dispatcher.provides.secrets.name
    endpoint = module.resource_dispatcher.provides.secrets.endpoint
  }
}

# kserve-controller service-accounts integration (resource-dispatcher:pod-defaults -> kserve-controller:service-accounts)
# Deployed when MLflow is enabled, or when KServe uses the S3 object storage
# backend, so the kserve-controller-s3 ServiceAccount is dispatched into the
# user profile namespaces.
resource "juju_integration" "kserve_controller_service_accounts" {
  count      = (var.enable_mlflow || (local.deploy_s3_integrator && var.enable_kserve)) ? 1 : 0
  model_uuid = var.create_model ? juju_model.kubeflow[0].uuid : var.model_uuid

  application {
    name     = module.kserve[0].requires.kserve_controller_service_accounts.name
    endpoint = module.kserve[0].requires.kserve_controller_service_accounts.endpoint
  }

  application {
    name     = module.resource_dispatcher.provides.pod_defaults.name
    endpoint = module.resource_dispatcher.provides.pod_defaults.endpoint
  }
}

