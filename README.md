## Intégration Continue & Livraison (CI/CD) — Membre 4

### 1. Architecture et Déclenchement
L'intégration continue est orchestrée par un **Pipeline Multibranche Jenkins** connecté au dépôt GitHub `Amir-Mijaoui/project-devops`. 
* **Exposition du serveur local :** Un tunnel HTTPS sécurisé via **ngrok** (`https://automaker-prelude-skillet.ngrok-free.dev/github-webhook/`) relaie en temps réel les événements GitHub vers l'instance Jenkins locale (`localhost:8080`).
* **Événements écoutés :** `push`, `pull_request` et `create` (branches et balises), tous validés en `HTTP 200 OK`.
* **Filtrage des références :** Expression régulière `(dev|PR-.*|v[0-9]+\.[0-9]+\.[0-9]+)` couplée à la découverte automatique des branches, des demandes d'extraction et des balises (*Tags*).

### 2. Les 3 Flux CI/CD Automatisés (`Jenkinsfile`)
Le `Jenkinsfile` déclaratif adapte dynamiquement son exécution selon le contexte Git :

| Flux | Déclencheur Git | Objectif principal |
| :--- | :--- | :--- |
| **Flux 1 — Validation PR** | Ouverture ou mise à jour d'une Pull Request vers `dev` (`PR-*`) | Vérification de la qualité du code, tests unitaires et validation avant fusion. |
| **Flux 2 — Intégration `dev`** | Push ou fusion (*Merge*) sur la branche `dev` | Build complet de l'application, tests d'intégration et build de l'image Docker. |
| **Flux 3 — Release Tag** | Création d'une balise sémantique (`v1.0.0`) | Génération d'une image Docker versionnée (`v1.0.0-b<BUILD_NUMBER>`) prête pour la livraison. |

### 3. Étapes du Pipeline et Exécution Parallèle
Chaque exécution enchaîne les étapes suivantes :
1. **Préparation & Environnement (`Setup`) :** Vérification des outils (`git`, `node`, `docker`) et journalisation dans `setup.log`.
2. **Matrice de Build Parallèle (`Parallel Build`) :** Compilation et tests simultanés sur deux environnements distincts (**Node.js 18** et **Node.js 20**) pour garantir la compatibilité multi-versions (`build_v18.log`, `build_v20.log`).
3. **Construction & Test de Fumée Docker (`Docker Build & Smoke Test`) :** Construction de l'image applicative, lancement d'un conteneur de test et vérification de la disponibilité HTTP (`docker_run.log`, `smoke_result.txt`).
4. **Génération de Rapport & Archivage (`Archive Artifacts`) :** Production d'un rapport de synthèse (`pipeline_report.txt`) et archivage systématique des **6 artefacts** dans Jenkins à l'issue de chaque build.
CI/CD verification test

Test rapide avant video

Test rapide avant video

Test rapide avant video

Test rapide
Test rapide
Test rapide
Test rapide
Test rapide
Test rapide
Test rapide
Test rapide
Quick re-test

Test rapide avant video

Test rapide