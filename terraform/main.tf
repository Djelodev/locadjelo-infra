# --- Clé SSH pour se connecter au serveur ---
# On génère une paire de clés SSH pour accéder au serveur de manière sécurisée
# (pas de mot de passe, uniquement par clé = bonne pratique sécurité ANSSI)

resource "scaleway_iam_ssh_key" "main" {
  name       = "locadjelo-key"
  public_key = file("~/.ssh/locadjelo.pub")
}

# --- Instance (serveur virtuel) de production ---
# C'est le serveur qui hébergera l'application LocaDjelo

resource "scaleway_instance_ip" "prod_ip" {
  project_id = var.scaleway_project_id
}

resource "scaleway_instance_server" "prod" {
  name  = var.instance_name
  type  = var.instance_type
  image = var.instance_image

  ip_id = scaleway_instance_ip.prod_ip.id

  root_volume {
    size_in_gb = 20
  }

  tags = ["locadjelo", "production", "asd-projet"]
}

# --- Afficher les informations utiles après le déploiement ---

output "server_public_ip" {
  description = "Adresse IP publique du serveur de production"
  value       = scaleway_instance_ip.prod_ip.address
}

output "server_id" {
  description = "ID du serveur créé"
  value       = scaleway_instance_server.prod.id
}