# Architecture de l'infrastructure LocaDjelo

## Vue d'ensemble
L'infrastructure est déployée sur Scaleway (cloud public, région Paris fr-par-1)
sur une instance DEV1-S (2 vCPU, 2 Go RAM, 20 Go SSD, Ubuntu 22.04 LTS).

## Flux de déploiement
1. Le développeur pousse le code sur GitHub
2. GitHub Actions déclenche le pipeline CI/CD
3. Terraform provisionne les serveurs sur Scaleway
4. Ansible configure les serveurs (Docker, sécurité, dépendances)

## Containers Docker (orchestrés par K3s)
- **Nginx** : reverse proxy, serveur web, terminaison TLS
- **PHP-FPM + Laravel** : application LocaDjelo
- **MySQL 8.0** : base de données relationnelle
- **Redis** : cache et gestion des sessions

## Sécurité (recommandations ANSSI)
- Pare-feu UFW : seuls ports 22 (SSH), 80 (HTTP), 443 (HTTPS)
- Authentification SSH par clé uniquement (mot de passe désactivé)
- Certificats TLS via Let's Encrypt (HTTPS obligatoire)
- Fail2ban : protection contre les attaques brute force

## Supervision (BC03)
- **Prometheus** : collecte des métriques (node_exporter, mysqld_exporter, nginx_exporter)
- **Grafana** : dashboards de visualisation
- **Alertmanager** : alertes par email/Slack en cas de dépassement des seuils

## Stockage persistant
- Volumes Docker pour les données MySQL
- Volumes Docker pour les métriques Prometheus
```

Crée ce fichier, puis commit et push :
```
git add .
git commit -m "docs: schéma d'architecture et documentation infrastructure"
git push origin develop