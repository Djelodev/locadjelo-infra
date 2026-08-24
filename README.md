# LocaDjelo — Infrastructure cloud automatisée et sécurisée

> Provisionnement, configuration et sécurisation d'un serveur de production Scaleway, **de zéro à en ligne, en une commande.**

![Terraform](https://img.shields.io/badge/Terraform-844FBA?style=flat&logo=terraform&logoColor=white)
![Ansible](https://img.shields.io/badge/Ansible-EE0000?style=flat&logo=ansible&logoColor=white)
![Scaleway](https://img.shields.io/badge/Scaleway-4F0599?style=flat&logo=scaleway&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=flat&logo=docker&logoColor=white)
![Kubernetes](https://img.shields.io/badge/K3s-FFC61C?style=flat&logo=k3s&logoColor=black)
![Ubuntu](https://img.shields.io/badge/Ubuntu%20Server%2022.04-E95420?style=flat&logo=ubuntu&logoColor=white)
![Prometheus](https://img.shields.io/badge/Prometheus-E6522C?style=flat&logo=prometheus&logoColor=white)

---

## Le problème

Déployer une infrastructure de production à la main, c'est long, non reproductible, et chaque étape oubliée devient une faille. Sur ce projet, je suis parti d'un compte Scaleway vide et j'ai automatisé **toute la chaîne** : la création du serveur, sa configuration, son durcissement.

Résultat : un déploiement complet passe de **plusieurs heures de travail manuel** à **une seule commande**, avec un résultat identique à chaque exécution.

---

## Architecture

```mermaid
flowchart TB
    subgraph LOCAL["Poste de travail"]
        TF["Terraform<br/><i>provisionnement</i>"]
        AN["Ansible<br/><i>configuration</i>"]
    end

    subgraph SCW["Scaleway — Production"]
        IP["IP publique"]
        SRV["Instance Ubuntu Server 22.04"]

        subgraph SEC["Durcissement ANSSI"]
            UFW["UFW — 3 ports<br/>22 / 80 / 443"]
            SSH["SSH par clé uniquement<br/>PasswordAuthentication no"]
            F2B["Fail2ban"]
        end

        subgraph RUN["Services conteneurisés"]
            NGX["Nginx<br/><i>reverse proxy + TLS</i>"]
            PHP["PHP-FPM / Laravel"]
            SQL["MySQL 8"]
            RDS["Redis"]
            APP["Application métier"]
        end

        subgraph OBS["Supervision"]
            PRM["Prometheus"]
            GRF["Grafana"]
            ALM["Alertmanager"]
        end
    end

    TF -->|"crée l'instance,<br/>l'IP et la clé SSH"| SRV
    AN -->|"14 tâches<br/>idempotentes"| SRV
    IP --> SRV
    SRV --> SEC
    SRV --> RUN
    OBS -.->|"scrape les métriques"| RUN
    ALM -.->|"alertes sur seuils"| OBS
```

---

## Ce que ça donne concrètement

| | Avant | Après |
|---|---|---|
| **Déploiement complet** | plusieurs heures, manuel | 1 commande |
| **Reproductibilité** | dépend de qui le fait | identique à chaque exécution |
| **Accès par mot de passe** | activé par défaut | **supprimé** — clé SSH uniquement |
| **Surface d'exposition** | tous les ports ouverts | **3 ports** (22 / 80 / 443) |
| **Attaques par force brute** | non filtrées | bloquées par Fail2ban |
| **Secrets dans le dépôt** | risque classique | `.tfvars`, `.env`, `tfstate` exclus par `.gitignore` |

---

## Contenu de ce dépôt

```
locadjelo-infra/
├── terraform/                  # Provisionnement de l'infrastructure Scaleway
│   ├── main.tf                 #   clé IAM SSH, IP publique, instance, outputs
│   ├── providers.tf            #   configuration du provider Scaleway
│   └── variables.tf            #   variables paramétrables (type, image, projet)
│
├── ansible/                    # Configuration et durcissement du serveur
│   ├── inventory.ini           #   inventaire des hôtes de production
│   └── playbook.yml            #   14 tâches idempotentes
│
├── scripts/
│   └── create_server.sh        # Script Bash de création automatique du serveur
│
├── docs/
│   ├── architecture.md         # Schéma et décisions d'architecture
│   └── BC01_Infrastructure_Cloud.md   # Documentation technique complète
│
└── .gitignore                  # Exclusion stricte des secrets et du tfstate
```

> **Périmètre.** Ce dépôt contient la couche **provisionnement + configuration système**.
> Le déploiement applicatif (conteneurs, orchestration K3s, stack de supervision) a été
> réalisé sur le serveur de production et sera progressivement versionné ici — voir
> [Feuille de route](#feuille-de-route).

---

## Déploiement

### Prérequis

- [Terraform](https://developer.hashicorp.com/terraform/downloads) ≥ 1.5
- [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/) ≥ 2.14
- Un compte Scaleway avec une clé API
- Une paire de clés SSH (`~/.ssh/locadjelo` / `locadjelo.pub`)

### 1 — Configuration

```bash
git clone https://github.com/Djelodev/locadjelo-infra.git
cd locadjelo-infra

# Renseigner les variables sensibles (fichier ignoré par Git)
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
```

```hcl
# terraform/terraform.tfvars
scaleway_project_id = "votre-project-id"
instance_name       = "locadjelo-prod"
instance_type       = "DEV1-S"
instance_image      = "ubuntu_jammy"
```

### 2 — Provisionnement

```bash
cd terraform
terraform init
terraform apply
```

Terraform crée l'IP publique, l'instance Ubuntu Server 22.04 et enregistre la clé SSH,
puis affiche l'adresse du serveur :

```
Outputs:
server_public_ip = "51.xx.xx.xx"
server_id        = "fr-par-1/xxxxxxxx-xxxx-xxxx"
```

### 3 — Configuration et durcissement

```bash
cd ../ansible
# Reporter l'IP retournée par Terraform dans inventory.ini
ansible-playbook -i inventory.ini playbook.yml
```

Le serveur est prêt : à jour, Docker installé, pare-feu actif, SSH durci.

---

## Sécurisation

Le durcissement suit les [recommandations ANSSI](https://cyber.gouv.fr/publications/recommandations-pour-un-usage-securise-dopenssh)
pour la configuration d'un serveur Linux exposé sur Internet.

**Accès**
- Authentification par mot de passe désactivée (`PasswordAuthentication no`)
- Connexion root par mot de passe interdite (`PermitRootLogin prohibit-password`)
- Accès exclusivement par clé SSH

**Réseau**
- UFW en politique `deny` par défaut
- Trois ports ouverts uniquement : 22 (SSH), 80 (HTTP), 443 (HTTPS)
- Fail2ban en surveillance des tentatives d'authentification

**Chaîne de déploiement**
- Aucun secret dans le dépôt : `*.tfvars`, `.env`, `secrets/`, `*.tfstate` exclus
- Playbook idempotent : rejouable sans effet de bord

---

## Décisions techniques

**Pourquoi Scaleway plutôt qu'AWS ou Azure ?**
Cloud souverain européen, hébergement en France, tarification lisible et provider Terraform
complet. Sur un projet de production réelle avec un budget contraint, le rapport
maîtrise/coût était le meilleur.

**Pourquoi séparer Terraform et Ansible ?**
Chacun son domaine. Terraform gère l'état de l'infrastructure — ce qui existe. Ansible gère
l'état du système — ce qui est configuré dessus. Mélanger les deux rend le `terraform destroy`
imprévisible et la configuration difficile à rejouer.

**Pourquoi K3s plutôt que Kubernetes complet ?**
Une distribution Kubernetes certifiée, en un binaire, sur un serveur unique. Toute la
sémantique K8s sans l'empreinte mémoire d'un cluster complet — le bon compromis pour une
production de cette taille.

**Pourquoi des tâches idempotentes ?**
Le playbook doit pouvoir être rejoué à tout moment sans casser l'existant. C'est ce qui
transforme un script de déploiement en outil d'exploitation.

---

## Feuille de route

- [ ] Versionner les manifests des services conteneurisés
- [ ] Versionner la stack de supervision (Prometheus, Grafana, Alertmanager)
- [ ] Pipeline CI/CD GitHub Actions : Terraform puis Ansible à chaque push
- [ ] Migration vers GitOps (ArgoCD) — passage d'un modèle push à un modèle pull
- [ ] Scan de vulnérabilités des images dans la CI (Trivy)
- [ ] Chiffrement des secrets versionnés (SOPS)
- [ ] Définition de SLO et alerting sur budget d'erreur
- [ ] Runbooks d'incident et postmortems

---

## Auteur

**Ange IRIE BI** — Master 1 Systèmes, Réseaux & Cloud Computing (ESGI Toulouse)
Recherche une alternance de 2 ans en Cloud / DevOps / Systèmes à partir de septembre 2026.

[LinkedIn](https://linkedin.com/in/angeiriebi) · [GitHub](https://github.com/Djelodev) · iriebiange01@gmail.com
