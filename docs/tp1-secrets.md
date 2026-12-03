# TP 1 · Les secrets

Gitleaks trouvait 3 secrets dans les fichiers et 4 dans l'historique ; la relecture en a révélé 5 de plus. Après correction : aucun secret dans les fichiers ni dans l'historique (détections anciennes révoquées et listées dans `.gitleaksignore`).

## Constat

| Secret | Emplacement | Vu par gitleaks |
| --- | --- | --- |
| Clé de paiement | `Dockerfile`, `app/app.py`, `infra/main.tf` | Oui |
| Clé de paiement live | `.env`, commit `1c6770d` (historique) | Oui |
| `SECRET_KEY` Flask | `app/app.py` | Non |
| Clés AWS | `infra/main.tf` | Non |
| Clé de paiement | `k8s/deployment.yaml` | Non |
| Mot de passe de base | `.env`, commit `1c6770d` (historique) | Non |

## Corrections

- `app/app.py` lit `SECRET_KEY` et `PAYMENT_API_KEY` dans les variables d'environnement.
- `Dockerfile` : plus de `ENV PAYMENT_API_KEY`.
- `infra/main.tf` : plus de clés dans le provider ; `$PAYMENT_API_KEY` dans le `user_data`.
- `k8s/deployment.yaml` : `secretKeyRef` vers le Secret `cantine-secrets`.
- `.gitignore` : `.env` et `gitleaks.json`. `.gitleaksignore` : empreintes de l'historique, datées.

## À retenir

Un secret poussé se **révoque d'abord** ; l'historique se nettoie ensuite. Supprimer le fichier ne suffit pas : Git garde tout.

## Preuves

![Diff Dockerfile et app.py](captures/tp1-diff-dockerfile-app.jpg)
![Diff main.tf et deployment.yaml](captures/tp1-diff-maintf-k8s.jpg)
![gitleaks dir](captures/tp1-gitleaks-dir.jpg)
![gitleaks historique](captures/tp1-gitleaks-historique.jpg)
