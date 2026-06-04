terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

provider "google" {
  project = "gcp-bootcamp-labs"
  region  = "us-central1"
}

resource "google_artifact_registry_repository" "repo" {
  location      = "us-central1"
  repository_id = "cloud-run-repo"
  description   = "Artifact Registry repository for Cloud Run lab"
  format        = "DOCKER"
}

resource "google_cloud_run_v2_service" "app" {
  name     = "cloud-run-lab-tf"
  location = "us-central1"

  template {
    containers {
      image = "us-docker.pkg.dev/cloudrun/container/hello"
    }
  }
}

resource "google_cloud_run_service_iam_member" "public_access" {
  location = google_cloud_run_v2_service.app.location
  service  = google_cloud_run_v2_service.app.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

output "cloud_run_url" {
  value = google_cloud_run_v2_service.app.uri
}