#!/bin/bash
set -Eeuo pipefail

REPO_INPUT="${1:-}"
LOG_FILE="./ci.log"
WORK_DIR="./ci_workspace"

log() {
    local level="$1"
    shift
    local msg="$*"
    printf '[%s] [%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$level" "$msg" | tee -a "$LOG_FILE"
}

on_error() {
    local exit_code=$?
    log "ERROR" "Échec du pipeline CI (code de sortie : ${exit_code})."
    exit "$exit_code"
}

trap on_error ERR

if [ -z "$REPO_INPUT" ]; then
    echo "Usage : $0 <url_git_ou_chemin_depot_local>" >&2
    exit 1
fi

prepare_repo() {
    mkdir -p "$WORK_DIR"

    if [ -d "$REPO_INPUT/.git" ]; then
        log "INFO" "Dépôt local détecté : $REPO_INPUT."
        git -C "$REPO_INPUT" status --short | tee -a "$LOG_FILE"
        if git -C "$REPO_INPUT" remote | grep -q .; then
            if git -C "$REPO_INPUT" rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1; then
                log "INFO" "Mise à jour du dépôt local via git pull..."
                git -C "$REPO_INPUT" pull --ff-only
            else
                log "INFO" "Remote présent mais pas de branche amont configurée ; git pull ignoré."
            fi
        else
            log "INFO" "Dépôt local sans remote : étape pull ignorée."
        fi
    elif [[ "$REPO_INPUT" == http://* || "$REPO_INPUT" == https://* || "$REPO_INPUT" == git@* ]]; then
        local repo_name
        repo_name=$(basename "$REPO_INPUT" .git)
        local target_dir="${WORK_DIR}/${repo_name}"

        if [ -d "$target_dir/.git" ]; then
            log "INFO" "Mise à jour du dépôt existant dans '$target_dir'..."
            git -C "$target_dir" pull --ff-only
        else
            log "INFO" "Clonage de '$REPO_INPUT' dans '$target_dir'..."
            git clone "$REPO_INPUT" "$target_dir"
        fi
    else
        log "ERROR" "Source invalide : '$REPO_INPUT' n'est ni un dépôt Git local ni une URL valide."
        return 1
    fi
}

run_tests() {
    log "INFO" "Exécution des tests..."
    local script_count=0

    while IFS= read -r -d '' sh_file; do
        script_count=$((script_count + 1))
        bash -n "$sh_file"
        log "INFO" "Syntaxe OK : $sh_file"
    done < <(find . -maxdepth 2 -type f -name "*.sh" -print0)

    if [ "$script_count" -eq 0 ]; then
        log "ERROR" "Aucun script .sh trouvé pour la vérification."
        return 1
    fi

    log "INFO" "Tous les tests sont passés ($script_count script(s) vérifié(s))."
}

log "INFO" "=== Démarrage du pipeline CI ==="
prepare_repo
run_tests
log "INFO" "=== Pipeline CI terminé avec succès ==="
exit 0
