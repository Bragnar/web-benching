# Web Benching

**Benchmark de performances de stacks web** (backend + frontend lourd)

Ce dépôt permet de comparer les performances de différents serveurs web (Nginx vs Axum) lorsqu’ils servent des dashboards frontend riches (CoreUI, TailAdmin, etc.).

L’objectif est de mesurer la consommation de ressources (CPU, mémoire) et le temps de chargement sous charge réaliste.

## Objectif du projet

- Comparer **Nginx** (serveur statique) et **Axum** (Rust) sur des applications frontend lourdes (Angular + CoreUI).
- Mesurer l’impact du serveur sur la consommation de ressources et les temps de réponse.
- Fournir des scripts reproductibles pour lancer les benchmarks avec Podman.

## Technologies utilisées

- **Backend** : Axum (Rust) + Nginx
- **Frontend** : CoreUI Angular, CoreUI React, CoreUI Vue, CoreUI HTML, TailAdmin…
- **Conteneurs** : Podman (principalement)
- **Benchmark** : `podman stats` + boucle de requêtes `curl` en arrière-plan
- **Scripts** : Bash + Python (génération de graphes)
- **Langages** : Rust, Shell, Python, Dockerfile

## Structure du projet

```
web-benching/
├── frontends/              # Templates frontend clonés et buildés
│   ├── coreui/
│   │   ├── coreui-angular/
│   │   ├── coreui-react/
│   │   ├── coreui-vue/
│   │   ├── coreui-html/
│   │   └── ...
│   └── tailadmin/
│       └── ...
├── servers/
│   ├── nginx/                  # Configuration Nginx
│   └── axum/                   # Projet Rust Axum
├── bench/                      # Scripts de benchmarking
│   ├── launch-all-coreui.sh    # Lancement de tous les conteneur coreui, pour tests manuels
│   ├── stop-all-coreui.sh      # Arrêt de tous les conteneur coreui
│   ├── bench-all-coreui.sh    # Lancement de la séquence de bench sur coreui
│   ├── json_to_graphs.py           # Conversion résultats → graphes
│   └── ...
├── results/                # Résultats des benchmarks (JSON + Markdown)
├── setup_coreui.sh         # Installation des templates CoreUI
├── setup_tailadmin.sh      # Installation des templates TailAdmin
└── README.md
```

## Prérequis

- Podman (recommandé) ou Docker
- Rust + Cargo (pour Axum)
- Node.js + npm (pour builder les frontends)
- `jq` et `curl`

## Installation rapide

```bash
# 1. Cloner le dépôt
git clone https://github.com/Bragnar/web-benching.git
cd web-benching

# 2. Installer les templates frontend
./setup_coreui.sh

# 3. Builder les images
cd servers/nginx && podman build -t bench-nginx .
cd ../axum && podman build -t bench-axum:latest .
```

## Lancer un benchmark

```bash
# Benchmark complet des templates CoreUI
./bench/bench-all-coreui.sh
```

Les résultats sont générés dans le dossier `results/` (fichier JSON + table Markdown).

## Fonctionnalités

- Boucle de requêtes `curl` en tâche de fond pendant les mesures
- Mesure en temps réel via `podman stats`
- Comparaison Nginx vs Axum sur les mêmes frontends
- Génération automatique de tableaux Markdown
- Support SPA (Angular, React, Vue) avec fallback `index.html`

## À venir

- Ajout d’autres templates (AdminLTE, Flowbite, Materio…)
- Support de k6 pour des scénarios plus réalistes
- Visualisation avec Grafana / Netdata
- Comparaison avec d’autres backends Rust (Actix Web, Rocket…)

## Contribution

Les contributions sont les bienvenues !  
N’hésite pas à ouvrir une issue ou une Pull Request si tu veux ajouter un nouveau template ou améliorer les scripts.
