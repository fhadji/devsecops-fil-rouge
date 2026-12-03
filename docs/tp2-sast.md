# TP 2 · Analyse statique du code

Semgrep (`p/python`, `p/flask`) ne remonte plus aucun résultat sur `app/` : 151 règles, 0 résultat.

## Tri des résultats (code d'origine)

| Ligne | Problème | Vrai ou faux positif | Gravité | Correction |
| --- | --- | --- | --- | --- |
| 32 | Injection SQL dans `/menus` | Vrai | Critique | Requête paramétrée (`?`) |
| 39 | Injection de commande dans `/ping` | Vrai | Critique | Route supprimée |
| 45 | `yaml.load` avec `yaml.Loader` | Vrai | Haute | `yaml.safe_load` |
| 51 | `debug=True` | Vrai | Haute | `debug=False` |
| 51 | Écoute sur `0.0.0.0` | Faux positif (conteneur) | Basse | `# nosemgrep` justifié, revue 2027-06-01 |

## Ce que Semgrep ne voit pas

La configuration hors de `app/`, les dépendances, la logique métier (aucune authentification sur `/import`) et ce qui se passe à l'exécution.

## Preuves

![Diff app.py](captures/tp2-diff-app.jpg)
![Semgrep 0 résultat](captures/tp2-semgrep.jpg)
