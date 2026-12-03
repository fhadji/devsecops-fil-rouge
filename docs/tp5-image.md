# TP 5 · Image, SBOM et signature

L'image durcie est 7 fois plus légère, sans vulnérabilité critique, sans root et sans secret ; elle est publiée sur GHCR et signée par le pipeline.

## Avant / après

| Mesure | v1 (d'origine) | v2 (durcie) |
| --- | --- | --- |
| Image de base | `python:3.8` (Debian 12) | `python:3.12-slim` épinglée par empreinte (Debian 13) |
| Taille | 1,48 Go | 194 Mo |
| Vulnérabilités CRITICAL | 233 | 0 |
| Vulnérabilités HIGH | 2 979 | 54 |
| Hadolint | 1 erreur, 3 avertissements | 1 info |
| Utilisateur | root | `cantine` (uid 10001) |
| Secret dans `docker history` | Oui, `ENV PAYMENT_API_KEY=...` | Non |
| Healthcheck | Non | Oui, `healthy` |

## Dockerfile

Deux étapes (dépendances, puis image finale minimale), `COPY` ciblés et `.dockerignore`, utilisateur non root, forme exec, `HEALTHCHECK`.

## SBOM

Généré au format CycloneDX. Il indique Flask 3.1.3 et OpenSSL 3.5.9. Si une faille sort demain dans OpenSSL, le SBOM dit en une minute quelles images sont touchées.

## Publication et signature

Le job `image` ne tourne que sur `main` et seulement si les autres jobs sont verts. Il construit, scanne, produit le SBOM, pousse sur `ghcr.io/fhadji/cantine` puis signe par empreinte avec cosign en mode keyless.
