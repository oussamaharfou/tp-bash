# Réponses aux questions de réflexion — TP N° 2

## Exercice 2.3
Sans `set -Eeuo pipefail`, si `tar` échoue, Bash ne s'arrête pas automatiquement et continue d'exécuter les instructions suivantes (affichage d'un faux succès ou poursuite du traitement sur des données incomplètes). Avec `set -Eeuo pipefail`, toute erreur de commande (`-e`), variable non définie (`-u`), erreur dans un pipe (`-o pipefail`) ou erreur dans une fonction/sous-shell (`-E`) interrompt l'exécution.

## Exercice 2.4
Le démon `cron` s'exécute en arrière-plan avec un environnement minimal (répertoire courant différent de celui du projet et variable `PATH` réduite). Les chemins absolus garantissent que `cron` localise correctement le script, les dossiers cibles et le fichier de log, contrairement aux chemins relatifs qui dépendent du répertoire depuis lequel on lance la commande dans le terminal.

## Exercice 2.5
- **Étapes à ajouter pour un vrai pipeline CI :** nettoyage/isolation du workspace, analyse statique / linting (ex. `shellcheck`), tests unitaires et d'intégration avec couverture, build / packaging (ex. image Docker), archivage d'artefacts et notifications de statut.
- **Points de défaillance à gérer via les codes de retour :** paramètres d'entrée manquants/invalides, erreurs réseau ou d'authentification Git (`clone`/`pull`), erreurs de build/compilation, échecs de tests ou de lint, et erreurs d'E/S (permissions, disque plein).
