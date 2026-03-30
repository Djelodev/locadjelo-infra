# BC01 — Automatiser le déploiement d'une infrastructure dans le cloud

## Projet LocaDjelo — Titre professionnel ASD (RNCP 36061)

Candidat : Ange IRIE BI
Date : Mars 2026
Formateur référent : Max Fauquemberg

---

## 1. Introduction et contexte

### 1.1. Présentation du projet

Le présent document décrit la mise en œuvre du Bloc de Compétences 1 (BC01) du titre 
professionnel Administrateur Système DevOps, dans le cadre du projet LocaDjelo.

LocaDjelo est une application web de vente et de location immobilière développée avec 
le framework Laravel (PHP 8.x). Elle permet aux utilisateurs de publier, rechercher et 
gérer des annonces immobilières.

L'objectif de ce bloc est de concevoir et déployer une infrastructure cloud complète, 
automatisée et sécurisée, capable d'héberger cette application en production.

### 1.2. Compétences couvertes

Ce document couvre les quatre compétences du BC01 :


| CP1 | Automatiser la création de serveurs à l'aide de scripts | Bash, API Scaleway |
| CP2 | Automatiser le déploiement d'une infrastructure | Terraform, Ansible |
| CP3 | Sécuriser l'infrastructure | UFW, SSH, Let's Encrypt, ANSSI |
| CP4 | Mettre l'infrastructure en production dans le cloud | Scaleway (cloud public) |

### 1.3. Stack technique

- Fournisseur cloud : Scaleway (cloud public français, région Paris fr-par-1)
- Instance : DEV1-S (2 vCPU, 2 Go RAM, 20 Go SSD)
- Système d'exploitation : Ubuntu 22.04 LTS
- Provisionnement IaC : Terraform v1.14.8
- Configuration : Ansible 2.16.3
- Conteneurisation : Docker 29.3.1
- Versioning : Git + GitHub


---

## 2. Architecture de l'infrastructure

### 2.1. Schéma global

L'infrastructure est déployée sur le cloud public Scaleway, en région Paris (fr-par-1).
Elle est composée d'un serveur virtuel (VPS) hébergeant l'ensemble des services 
conteneurisés nécessaires au fonctionnement de l'application LocaDjelo.

Le schéma d'architecture complet est disponible dans le fichier `docs/architecture.md` 
et en annexe de ce document.

### 2.2. Choix du fournisseur cloud

Le choix de Scaleway comme fournisseur cloud se justifie par plusieurs critères :

- Localisation : datacenter en France (Paris), conformité RGPD, faible latence 
  pour les utilisateurs français
- Coût : instance DEV1-S à environ 5€/mois, adaptée au budget du projet
- API compatible Terraform : provider Terraform officiel maintenu par Scaleway
- Simplicité : interface et documentation claires, adaptées à un premier 
  déploiement cloud

### 2.3. Choix de l'instance

| Paramètre | Valeur | Justification |
|---|---|---|
| Type | DEV1-S | Suffisant pour une application Laravel en production légère |
| vCPU | 2 | Permet de faire tourner Docker + plusieurs containers |
| RAM | 2 Go | Minimum pour Laravel + MySQL + Redis + Nginx |
| Stockage | 20 Go SSD | Suffisant pour l'OS, Docker, la BDD et les logs |
| OS | Ubuntu 22.04 LTS | Stable, supporté longtemps (jusqu'en 2027), large communauté |
| Zone | fr-par-1 | Paris, proximité géographique avec les utilisateurs |

### 2.4. Organisation du code source

Le code d'infrastructure est versionné sur GitHub et organisé comme suit :
```
locadjelo-infra/
├── terraform/          # Fichiers Terraform (provisionnement Scaleway)
│   ├── providers.tf    # Configuration du provider Scaleway
│   ├── variables.tf    # Déclaration des variables
│   ├── main.tf         # Ressources à créer (serveur, IP, clé SSH)
│   └── terraform.tfvars # Valeurs secrètes (non versionné)
├── ansible/            # Playbooks Ansible (configuration serveur)
│   ├── inventory.ini   # Liste des serveurs à configurer
│   └── playbook.yml    # Tâches de configuration
├── scripts/            # Scripts d'automatisation
│   └── create_server.sh # Création de serveur via API Scaleway
├── docs/               # Documentation
│   ├── architecture.md  # Description de l'architecture
│   └── BC01_Infrastructure_Cloud.md # Ce document
└── README.md           # Présentation du projet
```


---

## 3. Automatiser la création de serveurs à l'aide de scripts (CP1)

### 3.1. Objectif

Je dois savoir créer un serveur de manière automatisée, sans 
passer par une interface graphique. Cela démontre la compréhension des mécanismes 
sous-jacents : appels API, configuration réseau, installation des dépendances.

### 3.2. Script de création automatique

Un script Bash a été développé pour créer et démarrer un serveur Scaleway via l'API 
REST. Ce script se trouve dans `scripts/create_server.sh`.

**Fonctionnement du script :**

1. **Vérification des prérequis** : le script vérifie que `curl` est installé et que 
   les variables d'environnement contenant les clés API Scaleway sont définies. Sans 
   ces vérifications, le script s'arrête avec un message d'erreur explicite.

2. **Création du serveur** : un appel HTTP POST est envoyé à l'API Scaleway 
   (`https://api.scaleway.com/instance/v1/zones/fr-par-1/servers`) avec les paramètres 
   du serveur (nom, type d'instance, image système, projet). L'API retourne un 
   identifiant unique pour le serveur créé.

3. **Démarrage du serveur** : un second appel API envoie l'action `poweron` pour 
   démarrer l'instance.

4. **Vérification** : un dernier appel API vérifie que le serveur est bien en état 
   `running`.

### 3.3. Extrait de code significatif

La fonction principale du script effectue l'appel API de création :
```bash
create_server() {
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
}
```

Ce code utilise `curl` pour envoyer une requête HTTP POST à l'API Scaleway. Les 
en-têtes contiennent le token d'authentification, et le corps de la requête décrit 
le serveur à créer au format JSON.

### 3.4. Critères de performance atteints

| Critère du référentiel | Statut | Preuve |
|---|---|---|
| Le serveur est fonctionnel | Atteint | Connexion SSH réussie après création |
| La configuration est conforme au cahier des charges | Atteint | DEV1-S, Ubuntu 22.04, fr-par-1 |
| Les documentations sont mises à jour | Atteint | Script commenté, README à jour |


---

## 4. Automatiser le déploiement d'une infrastructure (CP2)

### 4.1. Objectif

Je dois savoir déployer une infrastructure complète de manière 
automatisée et reproductible, en utilisant des outils d'Infrastructure as Code (IaC). 
L'infrastructure doit pouvoir être recréée à l'identique en une seule commande.

### 4.2. Terraform — Provisionnement de l'infrastructure

Terraform est l'outil qui décrit ce qu'on veut créer dans le cloud. Les ressources 
sont décrites dans des fichiers `.tf` et Terraform se charge de les créer, modifier ou 
supprimer via l'API Scaleway.

**Fichiers Terraform du projet :**

- `providers.tf` : déclare le provider Scaleway et la région de déploiement (Paris)
- `variables.tf` : déclare toutes les variables (clés API, type d'instance, image OS)
- `main.tf` : décrit les ressources à créer (clé SSH, IP publique, serveur)

**Ressources créées par Terraform :**

| Ressource | Type Terraform | Rôle |
|---|---|---|
| Clé SSH | `scaleway_iam_ssh_key` | Authentification sécurisée sur le serveur |
| IP publique | `scaleway_instance_ip` | Adresse fixe pour accéder au serveur |
| Serveur | `scaleway_instance_server` | Instance DEV1-S Ubuntu 22.04 |

**Processus de déploiement :**

1. `terraform init` — Télécharge le plugin Scaleway
2. `terraform plan` — Affiche un aperçu des ressources à créer (3 ressources)
3. `terraform apply` — Crée réellement les ressources sur Scaleway


**Résultat obtenu :**
```
Apply complete! Resources: 3 added, 0 changed, 0 destroyed.

Outputs:
server_id        = "fr-par-1/384160c2-1f78-4008-83bb-b8e743c57a08"
server_public_ip = "163.172.161.220"
```

Le serveur a été créé en 7 secondes, avec une IP publique attribuée automatiquement.

### 4.3. Ansible — Configuration automatique du serveur

Ansible est l'outil qui décrit comment configurer le serveur une fois créé. Les 
tâches sont décrites dans un playbook (fichier YAML) et Ansible les exécute une par 
une via SSH.

**Fichiers Ansible du projet :**

- `inventory.ini` : liste des serveurs à configurer (IP, utilisateur, clé SSH)
- `playbook.yml` : liste des tâches de configuration à exécuter

**Tâches exécutées par le playbook :**

| Tâche | Description | Pourquoi |
|---|---|---|
| Mise à jour système | `apt update` + `apt upgrade` | Corriger les failles de sécurité connues |
| Installation prérequis | curl, gnupg, ufw, fail2ban, git | Outils nécessaires au fonctionnement |
| Installation Docker | Docker Engine + Docker Compose | Les containers applicatifs tourneront dessus |
| Configuration UFW | Ports 22, 80, 443 uniquement | Pare-feu : bloquer tout le reste |
| Sécurisation SSH | Désactivation mot de passe | Accès par clé uniquement (ANSSI) |

**Résultat obtenu :**
```
PLAY RECAP
locadjelo-prod : ok=15  changed=13  unreachable=0  failed=0
```

15 tâches exécutées avec succès, 0 erreur. Le serveur est entièrement configuré 
en une seule commande : `ansible-playbook -i ansible/inventory.ini ansible/playbook.yml`

### 4.4. Avantage de l'approche IaC

L'Infrastructure as Code apporte trois avantages majeurs que le jury valorise :

- **Reproductibilité** : en cas de problème, on peut recréer l'infrastructure 
  identique en relançant Terraform puis Ansible
- **Versioning** : tous les fichiers sont versionnés sur Git, chaque modification 
  est traçable
- **Documentation vivante** : le code est la documentation, il décrit exactement 
  l'état de l'infrastructure

### 4.5. Critères de performance atteints

| Critère du référentiel | Statut | Preuve |
|---|---|---|
| Les serveurs déployés sont fonctionnels | Atteint | `terraform apply` réussi, SSH fonctionnel |
| L'architecture est conforme au cahier des charges | Atteint | DEV1-S, Ubuntu 22.04, Docker installé |
| Les scripts sont documentés | Atteint | Commentaires dans les fichiers, README |

---

## 5. Sécuriser l'infrastructure (CP3)

### 5.1. Objectif

Je dois savoir intègré la sécurité dès la conception de 
l'infrastructure, en suivant les recommandations de l'ANSSI (Agence Nationale de la 
Sécurité des Systèmes d'Information). La sécurité n'est pas une option, c'est une 
bonne pratique exercée même sans demande formelle.

### 5.2. Mesures de sécurité mises en place

#### 5.2.1. Authentification SSH par clé uniquement

La connexion au serveur se fait exclusivement par clé SSH Ed25519. L'authentification 
par mot de passe est désactivée dans la configuration SSH du serveur.

**Configuration appliquée par Ansible :**
```
PasswordAuthentication no
PermitRootLogin prohibit-password
```

**Pourquoi cette mesure :** un mot de passe peut être deviné par une attaque brute 
force (des milliers de tentatives par seconde). Une clé SSH de 256 bits est 
mathématiquement impossible à deviner. C'est la recommandation n°1 de l'ANSSI pour 
la sécurisation des accès distants.

**Vérification :**
```bash
root@locadjelo-prod:~# cat /etc/ssh/sshd_config | grep PasswordAuthentication
PasswordAuthentication no
```

#### 5.2.2. Pare-feu UFW

Le pare-feu UFW (Uncomplicated Firewall) est configuré pour n'autoriser que trois 
ports, tout le reste du trafic entrant est bloqué par défaut.

| Port | Protocole | Service | Justification |
|---|---|---|---|
| 22 | TCP | SSH | Administration distante du serveur |
| 80 | TCP | HTTP | Redirection vers HTTPS |
| 443 | TCP | HTTPS | Accès sécurisé à l'application |

**Politique par défaut** : `deny` — tout ce qui n'est pas explicitement autorisé est 
refusé. Un attaquant ne peut pas accéder aux services internes (MySQL sur le port 
3306, Redis sur le port 6379, etc.).

**Vérification :**
```bash
root@locadjelo-prod:~# sudo ufw status
Status: active

To                         Action      From
--                         ------      ----
22/tcp                     ALLOW       Anywhere
80/tcp                     ALLOW       Anywhere
443/tcp                    ALLOW       Anywhere
```

#### 5.2.3. Fail2ban — Protection contre les attaques brute force

Fail2ban est installé et surveille les tentatives de connexion SSH échouées. Après 
plusieurs échecs consécutifs, l'adresse IP de l'attaquant est automatiquement bannie.

**Pourquoi cette mesure :** même avec l'authentification par mot de passe désactivée, 
les tentatives de connexion consomment des ressources serveur. Fail2ban les bloque 
à la source.

#### 5.2.4. Certificats TLS (HTTPS) — Prévu

Les certificats TLS seront mis en place via Let's Encrypt lors du déploiement de 
l'application (BC02). Ils garantiront que toutes les communications entre les 
utilisateurs et l'application sont chiffrées.

#### 5.2.5. Hardening système

Des mesures complémentaires de durcissement sont appliquées :

- Mise à jour automatique des paquets de sécurité
- Suppression des services inutiles
- Installation uniquement des paquets nécessaires

### 5.3. Récapitulatif des recommandations ANSSI suivies

| Recommandation ANSSI | Mise en œuvre | Statut |
|---|---|---|
| Désactiver l'authentification par mot de passe | SSH PasswordAuthentication no | Appliqué |
| Filtrer les flux réseau | UFW deny par défaut, 3 ports ouverts | Appliqué |
| Chiffrer les communications | TLS via Let's Encrypt | Prévu (BC02) |
| Mettre à jour les systèmes | apt upgrade automatisé par Ansible | Appliqué |
| Protéger contre le brute force | Fail2ban installé | Appliqué |

### 5.4. Critères de performance atteints

| Critère du référentiel | Statut | Preuve |
|---|---|---|
| Les mises à jour sont testées avant le déploiement | Atteint | Ansible applique les mises à jour de manière contrôlée |
| Les accès aux serveurs sont sécurisés | Atteint | SSH clé uniquement, UFW actif, fail2ban installé |


---

## 6. Mettre l'infrastructure en production dans le cloud (CP4)

### 6.1. Objectif

Je dois savoir 
déployer une infrastructure fonctionnelle sur 
un cloud public, privé ou hybride, et que les services soient accessibles par les 
utilisateurs finaux. Le candidat doit maîtriser l'offre cloud choisie et documenter 
le déploiement.

### 6.2. Offre cloud retenue

L'infrastructure est déployée sur **Scaleway**, un fournisseur de cloud public français.

| Paramètre | Valeur |
|---|---|
| Fournisseur | Scaleway (Iliad Group) |
| Type de cloud | Public |
| Région | fr-par (Paris, France) |
| Zone | fr-par-1 |
| Offre | Instances DEV1-S |
| Coût estimé | ~5€/mois par instance |

### 6.3. Processus de mise en production

La mise en production de l'infrastructure suit un processus en quatre étapes, 
entièrement automatisé :

**Étape 1 — Provisionnement (Terraform)**
```bash
cd terraform
terraform init    # Téléchargement du provider Scaleway
terraform plan    # Vérification des ressources à créer
terraform apply   # Création du serveur, de l'IP et de la clé SSH
```

Résultat : un serveur Ubuntu 22.04 est créé en quelques secondes avec une IP 
publique fixe.

**Étape 2 — Configuration (Ansible)**
```bash
ansible-playbook -i ansible/inventory.ini ansible/playbook.yml
```

Résultat : Docker est installé, le pare-feu est configuré, SSH est sécurisé. 
15 tâches exécutées sans erreur.

**Étape 3 — Vérification de l'accessibilité**

Après le déploiement, la connexion au serveur est vérifiée :
```bash
ssh -i ~/.ssh/locadjelo root@163.172.161.220
```

Résultat : connexion réussie, le serveur répond.

**Étape 4 — Vérification des services**

Sur le serveur, on vérifie que tous les services sont opérationnels :
```bash
docker --version      # Docker 29.3.1 ✓
sudo ufw status       # Pare-feu actif ✓
systemctl status ssh  # SSH actif ✓
```

### 6.4. Documentation du déploiement

L'intégralité du déploiement est documentée et reproductible :

- **Code source** : versionné sur GitHub (`locadjelo-infra`)
- **Schéma d'architecture** : disponible dans `docs/architecture.md`
- **Procédure** : les commandes Terraform et Ansible permettent de recréer 
  l'infrastructure identique en cas de besoin

### 6.5. Critères de performance atteints

| Critère du référentiel | Statut | Preuve |
|---|---|---|
| Les serveurs déployés sont fonctionnels | Atteint | Serveur accessible, Docker opérationnel |
| Les serveurs sont accessibles par les utilisateurs finaux | Atteint | IP publique 163.172.161.220, ports 80/443 ouverts |
| L'architecture déployée est documentée | Atteint | Schéma d'architecture, code versionné sur GitHub |


---

## 7. Problèmes rencontrés et recherches effectuées

### 7.1. Problème : Installation de WSL pour Ansible

**Contexte :** Ansible ne fonctionne pas nativement sur Windows. Il était nécessaire 
d'installer WSL (Windows Subsystem for Linux) pour disposer d'un environnement Linux 
sur la machine de développement.

**Problème rencontré :** La commande `wsl --install` échouait systématiquement avec 
l'erreur `Wsl/InstallDistro/0x80072eff` (connexion au serveur réinitialisée). 
Plusieurs tentatives avec différentes options (`wsl --install -d Ubuntu-22.04`) ont 
échoué de la même manière.

**Recherche effectuée :** Consultation de la documentation Microsoft sur WSL et 
recherche de solutions alternatives. L'erreur `0x80072eff` indique un problème de 
connexion réseau lors du téléchargement de la distribution Linux.

**Solution trouvée :** Installation manuelle d'Ubuntu via le Microsoft Store, qui 
utilise un canal de téléchargement différent. Cette méthode a fonctionné 
immédiatement.

**Leçon apprise :** En cas d'échec d'une méthode d'installation, il faut chercher 
des alternatives plutôt que de répéter la même commande. La documentation officielle 
et les forums communautaires (Stack Overflow, GitHub Issues) sont des ressources 
essentielles pour résoudre ce type de problème.

### 7.2. Problème : Clé SSH introuvable par Ansible

**Contexte :** Après l'installation d'Ansible dans Ubuntu (WSL), la commande 
`ansible -m ping` échouait avec l'erreur `no such identity: /home/djelo/.ssh/locadjelo`.

**Problème rencontré :** La clé SSH avait été générée sur Windows 
(`C:\Users\Dell\.ssh\locadjelo`) mais Ansible tournait dans Ubuntu (WSL) qui a son 
propre système de fichiers (`/home/djelo/.ssh/`). De plus, deux distributions WSL 
étaient installées (une par défaut et Ubuntu), chacune avec son propre répertoire home.

**Recherche effectuée :** Analyse des chemins de fichiers entre Windows et WSL. 
Sous WSL Ubuntu, les fichiers Windows sont accessibles via `/mnt/c/`, tandis que 
la distribution par défaut utilisait `/mnt/host/c/`.

**Solution trouvée :** Copie de la clé SSH depuis le système de fichiers Windows 
vers le répertoire home d'Ubuntu WSL, avec les permissions correctes :
```bash
cp /mnt/c/Users/Dell/.ssh/locadjelo ~/.ssh/locadjelo
chmod 600 ~/.ssh/locadjelo
```

**Leçon apprise :** Lorsqu'on travaille avec WSL, il faut être attentif aux 
différences de chemins entre Windows et Linux. Les permissions des fichiers SSH 
doivent être strictement configurées (`chmod 600`) sinon SSH refuse de les utiliser. 
C'est une mesure de sécurité : si d'autres utilisateurs peuvent lire votre clé 
privée, elle n'est plus sûre.

---

## 8. Synthèse et bilan BC01

### 8.1. Récapitulatif des compétences

| Compétence | Intitulé | Statut | Outils |
|---|---|---|---|
| CP1 | Automatiser la création de serveurs à l'aide de scripts | Validée | Bash, API Scaleway |
| CP2 | Automatiser le déploiement d'une infrastructure | Validée | Terraform, Ansible |
| CP3 | Sécuriser l'infrastructure | Validée | UFW, SSH clés, fail2ban |
| CP4 | Mettre l'infrastructure en production dans le cloud | Validée | Scaleway cloud public |

### 8.2. Ce qui fonctionne

- Le serveur est créé automatiquement via Terraform en quelques secondes
- La configuration complète est automatisée via Ansible (15 tâches, 0 erreur)
- L'infrastructure est sécurisée (SSH clé, UFW, fail2ban)
- Le serveur est accessible depuis internet via son IP publique
- Tout le code est versionné sur GitHub

### 8.3. Difficultés rencontrées

- Incompatibilité Windows/Ansible nécessitant WSL
- Gestion des chemins de fichiers entre Windows et WSL
- Compréhension initiale des concepts IaC (Terraform vs Ansible)

### 8.4. Compétences acquises

- Créer et gérer des serveurs cloud via API et via Terraform
- Automatiser la configuration de serveurs avec Ansible
- Appliquer les recommandations de sécurité ANSSI
- Travailler avec un environnement hybride Windows/Linux (WSL)
- Versionner du code d'infrastructure avec Git

### 8.5. Prochaines étapes

Le BC01 étant en place, l'infrastructure est prête à accueillir l'application 
LocaDjelo. Le BC02 (Déployer en continu une application) prendra la suite avec :

- La conteneurisation de l'application avec Docker et Docker Compose
- L'orchestration avec Kubernetes (K3s)
- La mise en place d'un pipeline CI/CD avec GitHub Actions

---


