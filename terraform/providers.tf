# provider Scaleway
terraform {
  required_providers {
    scaleway = {
      source  = "scaleway/scaleway"
      version = "~> 2.50.0"
    }
  }
  required_version = ">= 1.0.0"
}

# Configuration du provider Scaleway
provider "scaleway" {
  access_key      = var.scaleway_access_key
  secret_key      = var.scaleway_secret_key
  organization_id = var.scaleway_organization_id
  project_id      = var.scaleway_project_id
  region          = "fr-par"
  zone            = "fr-par-1"
}