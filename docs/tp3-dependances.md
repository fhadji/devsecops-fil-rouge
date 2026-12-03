# TP 3 · Dépendances et priorisation

Trivy ne trouve plus aucune vulnérabilité dans `app/requirements.txt` ; l'image passe à Python 3.12 et Dependabot est activé.

## Les cinq plus graves (CVSS), dans mon ordre de correction

| Ordre | CVE | Paquet | CVSS | EPSS | KEV | Atteignable dans Cantine |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | CVE-2020-14343 | PyYAML 5.3.1 | 9,8 | 6,24 % | Non | Oui, `/import` |
| 2 | CVE-2024-34069 | Werkzeug 1.0.1 | 7,5 | 3,40 % | Non | Oui tant que `debug=True` |
| 3 | CVE-2022-29361 | Werkzeug 1.0.1 | 9,8 | 7,55 % | Non | En partie, il faut un proxy |
| 4 | CVE-2023-25577 | Werkzeug 1.0.1 | 7,5 | 1,43 % | Non | Peu, pas de formulaire |
| 5 | CVE-2023-30861 | Flask 1.1.2 | 7,5 | 1,26 % | Non | Non, pas de session |

EPSS relevé les 30/11 et 01/12/2026. L'ordre n'est pas celui du CVSS : on priorise d'abord l'exploitation réelle (KEV, EPSS) et l'atteignabilité ; le CVSS départage à égalité.

## Mise à jour

Flask 3.1.3, Werkzeug 3.1.9, Jinja2 3.1.6, MarkupSafe 3.0.4, itsdangerous 2.2.0, click 8.5.1, PyYAML 6.0.4, requests 2.34.2. Python 3.8, en fin de vie depuis octobre 2024, ne permettait plus d'installer les versions corrigées.

## Preuves

![Diff requirements.txt](captures/tp3-diff-requirements.jpg)
![Trivy 0 vulnérabilité](captures/tp3-trivy.jpg)
![Dependabot activé](captures/tp3-dependabot.jpg)
