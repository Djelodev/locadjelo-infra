#!/bin/bash
# =============================================================
# Script de création automatique d'un serveur Scaleway
# Compétence BC01-CP1 : Automatiser la création de serveurs
# Projet LocaDjelo - ASD RNCP 36061
# =============================================================

# --- Variables de configuration ---
SERVER_NAME="locadjelo-prod"
INSTANCE_TYPE="DEV1-S"
IMAGE="ubuntu_jammy"
ZONE="fr-par-1"

# --- Couleurs pour l'affichage ---
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # Pas de couleur

# --- Fonctions utilitaires ---
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERREUR]${NC} $1"
}

# --- Vérification des prérequis ---
check_prerequisites() {
    log_info "Vérification des prérequis..."

    # Vérifier que curl est installé
    if ! command -v curl &> /dev/null; then
        log_error "curl n'est pas installé. Installez-le avec : sudo apt install curl"
        exit 1
    fi

    # Vérifier que les variables d'environnement sont définies
    if [ -z "$SCW_ACCESS_KEY" ] || [ -z "$SCW_SECRET_KEY" ]; then
        log_error "Les variables SCW_ACCESS_KEY et SCW_SECRET_KEY doivent être définies."
        log_info "Exécutez : export SCW_ACCESS_KEY='votre_clé' && export SCW_SECRET_KEY='votre_secret'"
        exit 1
    fi

    log_info "Prérequis OK"
}

# --- Création du serveur via l'API Scaleway ---
create_server() {
    log_info "Création du serveur '$SERVER_NAME' ($INSTANCE_TYPE) en zone $ZONE..."

    # Appel à l'API Scaleway pour créer une instance
    RESPONSE=$(curl -s -X POST \
        -H "X-Auth-Token: $SCW_SECRET_KEY" \
        -H "Content-Type: application/json" \
        -d "{
            \"name\": \"$SERVER_NAME\",
            \"commercial_type\": \"$INSTANCE_TYPE\",
            \"image\": \"$IMAGE\",
            \"project\": \"$SCW_PROJECT_ID\"
        }" \
        "https://api.scaleway.com/instance/v1/zones/$ZONE/servers")

    # Vérifier si la création a réussi
    SERVER_ID=$(echo "$RESPONSE" | grep -o '"id":"[^"]*"' | head -1 | cut -d'"' -f4)

    if [ -z "$SERVER_ID" ]; then
        log_error "Échec de la création du serveur"
        echo "$RESPONSE"
        exit 1
    fi

    log_info "Serveur créé avec succès ! ID : $SERVER_ID"
}

# --- Démarrage du serveur ---
start_server() {
    log_info "Démarrage du serveur $SERVER_ID..."

    curl -s -X POST \
        -H "X-Auth-Token: $SCW_SECRET_KEY" \
        -H "Content-Type: application/json" \
        -d '{"action": "poweron"}' \
        "https://api.scaleway.com/instance/v1/zones/$ZONE/servers/$SERVER_ID/action" > /dev/null

    log_info "Serveur démarré"
}

# --- Vérification du serveur ---
verify_server() {
    log_info "Vérification du serveur..."

    RESPONSE=$(curl -s -X GET \
        -H "X-Auth-Token: $SCW_SECRET_KEY" \
        "https://api.scaleway.com/instance/v1/zones/$ZONE/servers/$SERVER_ID")

    STATE=$(echo "$RESPONSE" | grep -o '"state":"[^"]*"' | head -1 | cut -d'"' -f4)
    log_info "État du serveur : $STATE"
}

# --- Exécution principale ---
log_info "=========================================="
log_info "  Création serveur LocaDjelo - Scaleway"
log_info "=========================================="

check_prerequisites
create_server
start_server
verify_server

log_info "=========================================="
log_info "  Serveur prêt !"
log_info "=========================================="