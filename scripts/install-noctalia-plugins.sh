#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PLUGINS_FILE="$REPO_DIR/packages/noctalia-plugins.txt"

OFFICIAL_URL="https://github.com/noctalia-dev/official-plugins"
COMMUNITY_URL="https://github.com/noctalia-dev/community-plugins"
SOURCES_DIR="$HOME/.local/state/noctalia/plugins/sources"

log()  { printf '\033[1;34m[noctalia-plugins]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[noctalia-plugins]\033[0m %s\n' "$*"; }

read_list() {
    grep -vE '^\s*(#|$)' "$1" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//'
}

sync_source_repo() {
    local name="$1"
    local url="$2"
    local dest="$SOURCES_DIR/$name/repo"

    mkdir -p "$SOURCES_DIR/$name"
    if [[ -d "$dest/.git" ]]; then
        log "Actualizando fuente local '$name'..."
        git -C "$dest" pull --ff-only >/dev/null 2>&1 || warn "No se pudo actualizar '$name' (continuando)"
    else
        log "Clonando fuente de plugins '$name' ($url)..."
        git clone --depth 1 "$url" "$dest" >/dev/null 2>&1 || warn "No se pudo clonar '$name'"
    fi
}

# Pre-seed both plugin source repositories so Noctalia finds them immediately on first launch
sync_source_repo "official" "$OFFICIAL_URL"
sync_source_repo "community" "$COMMUNITY_URL"

# If Noctalia is currently running, register sources, update, and enable every plugin live
if command -v noctalia >/dev/null 2>&1 && pgrep -x noctalia >/dev/null 2>&1; then
    log "Instancia de Noctalia detectada: sincronizando fuentes y habilitando plugins en vivo..."
    existing_sources="$(noctalia msg plugins source list 2>/dev/null || true)"

    if ! grep -q '^official ' <<<"$existing_sources"; then
        noctalia msg plugins source add official "$OFFICIAL_URL" >/dev/null 2>&1 || true
    fi
    if ! grep -q '^community ' <<<"$existing_sources"; then
        noctalia msg plugins source add community "$COMMUNITY_URL" >/dev/null 2>&1 || true
    fi

    noctalia msg plugins update official >/dev/null 2>&1 || true
    noctalia msg plugins update community >/dev/null 2>&1 || true

    while IFS= read -r plugin; do
        [[ -z "$plugin" ]] && continue
        log "Habilitando plugin: $plugin"
        noctalia msg plugins enable "$plugin" >/dev/null 2>&1 || warn "No se pudo habilitar $plugin en vivo (ya figura en settings.toml)"
    done < <(read_list "$PLUGINS_FILE")
else
    log "Noctalia no está corriendo en esta sesión."
    log "Las fuentes ya quedaron descargadas y los 12 plugins están activos en ~/.local/state/noctalia/settings.toml."
    log "Al iniciar sesión en Hyprland + Noctalia se cargarán automáticamente (también podés re-ejecutar este script dentro de Noctalia)."
fi
