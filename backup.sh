#!/bin/bash
set -Eeuo pipefail

SOURCE_DIR="${1:-./data}"
BACKUP_DIR="${2:-./backups}"
RETENTION_DAYS=7

if [ ! -d "$SOURCE_DIR" ]; then
    echo "Erreur : le dossier source '$SOURCE_DIR' n'existe pas." >&2
    exit 1
fi

mkdir -p "$BACKUP_DIR"

TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
ARCHIVE_NAME="backup_$(basename "$SOURCE_DIR")_${TIMESTAMP}.tar.gz"
ARCHIVE_PATH="${BACKUP_DIR}/${ARCHIVE_NAME}"

echo "Création de l'archive '$ARCHIVE_PATH' depuis '$SOURCE_DIR'..."
tar -czf "$ARCHIVE_PATH" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")"
echo "Archive créée avec succès."

for fichier in "$BACKUP_DIR"/backup_*.tar.gz; do
    [ -e "$fichier" ] || continue

    while IFS= read -r old_file; do
        echo "Suppression de l'ancienne sauvegarde : $old_file"
        rm -f "$old_file"
    done < <(find "$fichier" -maxdepth 0 -type f -mtime +"$RETENTION_DAYS")
done

exit 0
