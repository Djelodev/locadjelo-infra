# Identifiants Scaleway

variable "scaleway_access_key" {
  description = "Clé d'accès API Scaleway"
  type        = string
  sensitive   = true
}

variable "scaleway_secret_key" {
  description = "Clé secrète API Scaleway"
  type        = string
  sensitive   = true
}

variable "scaleway_organization_id" {
  description = "ID de l'organisation Scaleway"
  type        = string
}

variable "scaleway_project_id" {
  description = "ID du projet Scaleway"
  type        = string
}

# Configuration de l'instance (le serveur )

variable "instance_type" {
  description = "Type d'instance Scaleway (taille du serveur)"
  type        = string
  default     = "DEV1-S"
}

variable "instance_image" {
  description = "Image du système d'exploitation"
  type        = string
  default     = "ubuntu_jammy"
}

variable "instance_name" {
  description = "Nom de l'instance"
  type        = string
  default     = "locadjelo-prod"
}