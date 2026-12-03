# TP 6 · Le cluster dit non

Sur un cluster kind local, le namespace `cantine` refuse les pods dangereux (Pod Security Standards) et les images non signées par le pipeline (Kyverno).

## Résultats

| Test | Résultat |
| --- | --- |
| Manifeste vulnérable dans un namespace `restricted` | Deployment créé, 0 pod : `forbidden: violates PodSecurity "restricted:latest"` |
| Manifeste durci, image signée par empreinte | Pod `Running` |
| Image non signée (`nginx:1.27`) avec Kyverno | Refusée : `no signatures found` |
| Image signée par le workflow | Acceptée |

## Manifeste durci (`k8s/deployment.yaml`)

Namespace dédié, image par empreinte, secret via `secretKeyRef`, `runAsNonRoot` (uid 10001), aucun privilège, capabilities retirées, système de fichiers en lecture seule, seccomp `RuntimeDefault`, ressources et sondes `/health`.

## Réponses

- **Que dit `kubectl apply` pour le manifeste vulnérable ?** Un simple avertissement ; le refus a lieu quand le ReplicaSet crée les pods.
- **Quand a lieu le refus de Kyverno ?** À l'admission, avant l'enregistrement de l'objet : rien n'est créé ni planifié.
- **Et en mode `Audit` ?** Rien ne serait bloqué ; la violation serait seulement notée dans un rapport.
- **Clé d'accès dans la CI ou OIDC ?** Une clé statique dure indéfiniment et peut fuiter ; un jeton OIDC est temporaire et lié au dépôt, au workflow et à la branche.
