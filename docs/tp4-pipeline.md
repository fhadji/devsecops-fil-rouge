# TP 4 · Pipeline durci

Le workflow `.github/workflows/ci.yml` tourne sur chaque pull request et sur `main`, avec des droits minimaux et trois jobs de sécurité.

## Règles appliquées

- Déclencheurs `pull_request` et `push` sur `main`, jamais `pull_request_target`.
- `permissions: contents: read` au niveau du workflow.
- Actions et images d'outils épinglées par empreinte, version en commentaire.
- Aucun secret global, aucune expression `${{ github.event... }}` dans un `run`.
- Plus de `curl | bash` ni de `|| true`.

## Jobs

| Job | Outil | Échoue si |
| --- | --- | --- |
| `secrets` | gitleaks, tout l'historique | un secret est trouvé |
| `sast` | Semgrep | une règle de gravité ERROR est trouvée |
| `sca` | Trivy | une vulnérabilité CRITICAL ou HIGH a un correctif |

## Preuve

La branche `tp4-preuve-secret` ajoute un faux secret : le job `secrets` échoue ([PR #2](https://github.com/fhadji/devsecops-fil-rouge/pull/2), fermée sans fusion). Le pipeline est vert sur `main`.
