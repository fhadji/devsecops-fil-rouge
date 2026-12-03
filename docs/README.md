# Mon travail sur Cantine

Ce dossier documente, TP par TP, ce qui a été fait sur ce fork : le constat, les corrections, les résultats et les preuves.
Le code reste à sa place habituelle (`app/`, `infra/`, `k8s/`, `.github/`) ; l'énoncé du formateur est dans le [README](../README.md).

## Avancement

| TP | Sujet | Statut | Fiche | Commit ou PR |
| --- | --- | --- | --- | --- |
| 0 | Prise en main | Fait | - | - |
| 1 | Les secrets (gitleaks) | Fait | [tp1-secrets.md](tp1-secrets.md) | [3e58d14](https://github.com/fhadji/devsecops-fil-rouge/commit/3e58d14) |
| 2 | Analyse statique (Semgrep) | Fait | [tp2-sast.md](tp2-sast.md) | [3e58d14](https://github.com/fhadji/devsecops-fil-rouge/commit/3e58d14) |
| 3 | Dépendances (Trivy, Dependabot) | Fait | [tp3-dependances.md](tp3-dependances.md) | [3e58d14](https://github.com/fhadji/devsecops-fil-rouge/commit/3e58d14) |
| 4 | Pipeline durci | Fait | [tp4-pipeline.md](tp4-pipeline.md) | [PR #1](https://github.com/fhadji/devsecops-fil-rouge/pull/1), preuve [PR #2](https://github.com/fhadji/devsecops-fil-rouge/pull/2) |
| 5 | Image, SBOM, signature | Fait | [tp5-image.md](tp5-image.md) | [30697d3](https://github.com/fhadji/devsecops-fil-rouge/commit/30697d3), [PR #3](https://github.com/fhadji/devsecops-fil-rouge/pull/3) |
| Atelier | Attaque puis défense | À faire | - | - |
| 6 | Le cluster dit non | Fait | [tp6-cluster.md](tp6-cluster.md) | [34805f0](https://github.com/fhadji/devsecops-fil-rouge/commit/34805f0) |

## Où trouver quoi

| Dossier | Contenu |
| --- | --- |
| `app/` | L'API Flask et ses dépendances |
| `.github/workflows/ci.yml` | Le pipeline : tests, secrets, sast, sca, image |
| `Dockerfile`, `.dockerignore` | L'image durcie (TP 5) |
| `k8s/` | Le manifeste durci et la politique Kyverno (TP 6) |
| `infra/` | Le Terraform (atelier) |
| `docs/` | Ces fiches et les captures |
| `scripts/` | Les scripts PowerShell qui rejouent les mesures des TP 5 et 6 |

## Branches

| Branche | Rôle |
| --- | --- |
| `main` | Version de travail, tous les TP fusionnés |
| `tp4-pipeline`, `tp5-image` | Branches des PR #1 et #3, déjà fusionnées |
| `tp4-preuve-secret` | Preuve du TP 4 : faux secret volontaire, PR #2 fermée sans fusion |
