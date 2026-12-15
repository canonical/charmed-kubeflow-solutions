mock_provider "juju" {}

variables {
  model_uuid = "00000000-0000-0000-0000-000000000001"
}

run "default_charm" {
  command = plan
  assert {
    condition     = juju_application.mlflow_server.charm[0].name == "mlflow-server"
    error_message = "The default charm must remain mlflow-server."
  }
}

run "experimental_charm" {
  command = plan
  variables {
    mlflow_server = {
      charm_name = "mlflow-server-experimental"
      app_name   = "mlflow-server"
      channel    = "latest/edge"
      revision   = 1
      units      = 3
      resources  = { oci-image = "1", exporter-oci-image = "1" }
    }
  }
  assert {
    condition     = juju_application.mlflow_server.charm[0].name == "mlflow-server-experimental" && juju_application.mlflow_server.name == "mlflow-server"
    error_message = "Selecting a fork must preserve the configured application name."
  }
  assert {
    condition     = juju_application.mlflow_server.units == 3 && juju_application.mlflow_server.charm[0].revision == 1 && juju_application.mlflow_server.resources["oci-image"] == "1"
    error_message = "Replica count, revision and resource pins must reach the application."
  }
}
