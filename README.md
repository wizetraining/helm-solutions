# helm-solutions

Solutions des labs de la formation Helm : le manifeste de départ et la chart `countvisit` telle
qu'elle doit être à la fin de chaque lab.

```bash
git clone https://github.com/wizetraining/helm-solutions.git ~/helm-solutions
```

| Dossier | Contenu | Version de la chart |
| --- | --- | --- |
| `lab01/` | `countvisit.yaml` : toute l'application en un seul manifeste, sans Helm | - |
| `lab02/` | `podinfo-values.yaml` : valeurs de la chart podinfo | - |
| `lab03/countvisit` | première chart : les manifestes du Lab 01 paramétrés | 0.1.0 |
| `lab04/` | `values-prod.yaml` : valeurs de la release de production | - |
| `lab05/countvisit` | helpers, labels standard, conditions, boucles, `required` | 0.2.0 |
| `lab06/countvisit` | checksum, mot de passe généré et conservé, `existingSecret`, fichier SQL, schéma des valeurs | 0.3.0 |
| `lab07/countvisit` | Ingress optionnel (Traefik), TLS ; `values-ingress.yaml`, `values-tls.yaml` | 0.4.0 |
| `lab08/countvisit` + `lab08/postgres` | PostgreSQL extrait dans une chart dépendante, base externe possible | 0.5.0 |
| `lab09/countvisit` + `lab09/postgres` | hooks de sauvegarde, tests `helm test` | 0.6.0 |
| `lab10/countvisit` + `lab10/postgres` | métadonnées de publication, images privées | 1.0.0 |
| `lab11/` | valeurs et Application Argo CD | - |

La version de la formation en une journée utilise `lab01`, `lab02`, `lab03` et `lab05` (son Lab 06,
« Packager et distribuer », part de la chart `lab05/countvisit`).

## Utiliser une solution

Copiez toujours la solution dans votre dossier de travail ; ne travaillez pas dans ce dépôt.

```bash
cp -R ~/helm-solutions/lab05/countvisit ~/helm-labs/lab06/
```

À partir du Lab 08, la chart `countvisit` dépend de la chart `postgres` voisine
(`repository: file://../postgres`). Copiez les deux dossiers, puis reconstruisez la dépendance :

```bash
cp -R ~/helm-solutions/lab09/countvisit ~/helm-solutions/lab09/postgres ~/helm-labs/lab10/
helm dependency build ~/helm-labs/lab10/countvisit
```

Les archives `.tgz` produites par `helm dependency` et `helm package` ne sont pas versionnées.

## Vérifier une chart

```bash
helm lint countvisit
helm template countvisit countvisit -n countvisit | less
```

Jusqu'au Lab 05 compris, le mot de passe de la base est obligatoire :
`--set postgres.password=...`. À partir du Lab 06, il est généré s'il n'est pas fourni.
