terraform {
  backend "gcs" {
    bucket = "hub-saap-ia-test"
    prefix = "state/dev"
  }
}