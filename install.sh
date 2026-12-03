#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

DO_PACKAGES=true
DO_AUR=true
DO_FLATPAK=true
DO_DOTFILES=true
DO_PLUGINS=true
DO_VSCODE_EXT=true
DO_GREETER=true
DO_SERVICES=true

usage() {
    cat <<EOF
Uso: $(basename "$0") [opciones]

Instala paquetes de CachyOS + Noctalia + Hyprland + desarrollo (+ Steam y Sonora),
despliega los dotfiles, configura plugins de Noctalia, extensiones de VS Code y servicios.

Opciones:
  --only-dotfiles   Solo copia/aplica dotfiles (sin instalar paquetes ni tocar servicios)
  --only-packages   Solo instala paquetes/AUR/Flatpak (sin tocar dotfiles)
  --no-aur          Omite paquetes de AUR
  --no-flatpak      Omite paquetes Flatpak
  --no-greeter      No modifica /etc/greetd/config.toml ni habilita greetd
  --no-vscode-ext   Omite la instalación de extensiones de VS Code
  -h, --help        Muestra esta ayuda
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --only-dotfiles)
            DO_PACKAGES=false; DO_AUR=false; DO_FLATPAK=false; DO_VSCODE_EXT=false; DO_GREETER=false; DO_SERVICES=false
            ;;
        --only-packages)
            DO_DOTFILES=false; DO_PLUGINS=false; DO_GREETER=false; DO_SERVICES=false
            ;;
        --no-aur)        DO_AUR=false ;;
        --no-flatpak)    DO_FLATPAK=false ;;
        --no-greeter)    DO_GREETER=false ;;
        --no-vscode-ext) DO_VSCODE_EXT=false ;;
        -h|--help)       usage; exit 0 ;;
        *)               echo "Opción desconocida: $1" >&2; usage; exit 1 ;;
    esac
    shift
done

info() { printf '\n\033[1;36m==>\033[0m \033[1m%s\033[0m\n' "$*"; }
ok()   { printf '\033[1;32m[OK]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[WARN]\033[0m %s\n' "$*"; }
err()  { printf '\033[1;31m[ERROR]\033[0m %s\n' "$*" >&2; }

if [[ "$EUID" -eq 0 ]]; then
    err "No ejecutes este script como root. Corrélo con tu usuario normal (pedirá sudo cuando haga falta)."
    exit 1
fi

read_pkg_file() {
    grep -vE '^\s*(#|$)' "$1" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//'
}

FAILED_AUR=()
FAILED_VSCODE=()

ensure_sudo() {
    sudo -v
    # Keep sudo alive while script runs
    while true; do
        sudo -n true
        sleep 50
        kill -0 "$$" 2>/dev/null || exit
    done 2>/dev/null &
    SUDO_KEEPALIVE_PID=$!
    trap 'kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true' EXIT
}

ensure_paru() {
    if command -v paru >/dev/null 2>&1; then
        return 0
    fi
    info "Instalando paru (AUR helper)..."
    if pacman -Si paru >/dev/null 2>&1; then
        sudo pacman -S --needed --noconfirm paru
    else
        sudo pacman -S --needed --noconfirm base-devel git
        local tmpdir
        tmpdir="$(mktemp -d)"
        git clone https://aur.archlinux.org/paru-bin.git "$tmpdir/paru-bin"
        (cd "$tmpdir/paru-bin" && makepkg -si --noconfirm)
        rm -rf "$tmpdir"
    fi
}

install_native_packages() {
    info "Actualizando sistema e instalando paquetes oficiales/CachyOS..."
    sudo pacman -Syu --noconfirm

    local pkgs=()
    mapfile -t desktop_pkgs < <(read_pkg_file "$REPO_DIR/packages/native-desktop.txt")
    mapfile -t dev_pkgs     < <(read_pkg_file "$REPO_DIR/packages/native-dev.txt")
    pkgs=("${desktop_pkgs[@]}" "${dev_pkgs[@]}")

    # Filter out any package missing from sync repos (e.g. if run on vanilla Arch without CachyOS repos)
    local available=()
    local missing=()
    for p in "${pkgs[@]}"; do
        if pacman -Si "$p" >/dev/null 2>&1; then
            available+=("$p")
        else
            missing+=("$p")
        fi
    done

    if [[ ${#missing[@]} -gt 0 ]]; then
        warn "Algunos paquetes no están en tus repositorios activos y se omitirán: ${missing[*]}"
    fi

    if [[ ${#available[@]} -gt 0 ]]; then
        sudo pacman -S --needed --noconfirm "${available[@]}"
    fi
    ok "Paquetes nativos instalados."
}

install_aur_packages() {
    ensure_paru
    info "Instalando paquetes de AUR con paru..."
    local aur_pkgs=()
    mapfile -t aur_pkgs < <(read_pkg_file "$REPO_DIR/packages/aur.txt")

    if [[ ${#aur_pkgs[@]} -eq 0 ]]; then
        return 0
    fi

    if ! paru -S --needed --noconfirm "${aur_pkgs[@]}"; then
        warn "Falló la instalación en bloque de AUR; reintentando paquete por paquete..."
        for p in "${aur_pkgs[@]}"; do
            if ! paru -S --needed --noconfirm "$p"; then
                warn "No se pudo instalar desde AUR: $p"
                FAILED_AUR+=("$p")
            fi
        done
    fi
    ok "Proceso de paquetes AUR finalizado."
}

install_flatpak_packages() {
    if ! command -v flatpak >/dev/null 2>&1; then
        warn "flatpak no está instalado; omitiendo Flatpaks."
        return 0
    fi
    info "Configurando Flathub e instalando apps Flatpak..."
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    while IFS= read -r app; do
        [[ -z "$app" ]] && continue
        flatpak install -y --noninteractive flathub "$app" || warn "No se pudo instalar Flatpak: $app"
    done < <(read_pkg_file "$REPO_DIR/packages/flatpak.txt")
    ok "Apps Flatpak instaladas."
}

install_dotnet_tools() {
    if ! command -v dotnet >/dev/null 2>&1; then
        return 0
    fi
    info "Instalando csharp-ls (LSP para C# en Zed)..."
    mkdir -p "$HOME/.local/bin"
    dotnet tool install -g csharp-ls >/dev/null 2>&1 || dotnet tool update -g csharp-ls >/dev/null 2>&1 || warn "No se pudo instalar csharp-ls"
    if [[ -x "$HOME/.dotnet/tools/csharp-ls" ]]; then
        ln -sf "$HOME/.dotnet/tools/csharp-ls" "$HOME/.local/bin/csharp-ls"
        ok "csharp-ls enlazado en ~/.local/bin/csharp-ls"
    fi
}

backup_and_copy_file() {
    local src="$1"
    local dst="$2"

    mkdir -p "$(dirname "$dst")"
    if [[ -e "$dst" || -L "$dst" ]]; then
        local rel="${dst#"$HOME"/}"
        mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
        cp -a "$dst" "$BACKUP_DIR/$rel" 2>/dev/null || true
    fi

    cp -a "$src" "$dst"
    # Replace __HOME__ placeholder with current user's $HOME on text files
    if grep -Iq "__HOME__" "$dst" 2>/dev/null; then
        sed -i "s|__HOME__|$HOME|g" "$dst"
    fi
}

deploy_tree() {
    local src_root="$1"
    local dst_root="$2"

    while IFS= read -r -d '' file; do
        local rel="${file#"$src_root"/}"
        backup_and_copy_file "$file" "$dst_root/$rel"
    done < <(find "$src_root" -type f -print0)
}

deploy_dotfiles() {
    info "Desplegando dotfiles (respaldo automático en $BACKUP_DIR)..."

    deploy_tree "$REPO_DIR/config" "$HOME/.config"
    deploy_tree "$REPO_DIR/home"   "$HOME"
    deploy_tree "$REPO_DIR/local"  "$HOME/.local"
    deploy_tree "$REPO_DIR/cache"  "$HOME/.cache"

    # Ensure executable bit on scripts
    chmod +x "$HOME/.config/noctalia/scripts/"*.sh 2>/dev/null || true

    # Create wallpapers directory (empty, since wallpapers are not bundled)
    mkdir -p "$HOME/Pictures/Wallpapers" "$HOME/.local/bin"

    # Restore GTK-4 adw-gtk3-dark symlinks if theme is installed
    if [[ -d /usr/share/themes/adw-gtk3-dark/gtk-4.0 ]]; then
        ln -sfn /usr/share/themes/adw-gtk3-dark/gtk-4.0/assets       "$HOME/.config/gtk-4.0/assets"
        ln -sfn /usr/share/themes/adw-gtk3-dark/gtk-4.0/gtk-dark.css "$HOME/.config/gtk-4.0/gtk-dark.css"
    fi

    # Copy CachyOS Bibata cursor theme & default cursor index from /etc/skel if available
    if [[ -d /etc/skel/.icons/default && ! -e "$HOME/.icons/default" ]]; then
        mkdir -p "$HOME/.icons"
        cp -a /etc/skel/.icons/default "$HOME/.icons/"
    fi
    if [[ -d /etc/skel/.local/share/icons/Bibata-Modern-Ice && ! -e "$HOME/.local/share/icons/Bibata-Modern-Ice" ]]; then
        mkdir -p "$HOME/.local/share/icons"
        cp -a /etc/skel/.local/share/icons/Bibata-Modern-Ice "$HOME/.local/share/icons/"
    fi

    # Mark Noctalia setup complete so welcome wizard doesn't overwrite settings
    touch "$HOME/.local/state/noctalia/.setup-complete"

    ok "Dotfiles desplegados correctamente."
}

install_noctalia_plugins() {
    info "Configurando plugins de Noctalia..."
    bash "$REPO_DIR/scripts/install-noctalia-plugins.sh"
    ok "Plugins de Noctalia configurados."
}

install_vscode_extensions() {
    if ! command -v code >/dev/null 2>&1; then
        warn "VS Code (code) no encontrado en PATH; omitiendo extensiones."
        return 0
    fi
    info "Instalando extensiones de VS Code..."
    while IFS= read -r ext; do
        [[ -z "$ext" ]] && continue
        if ! code --install-extension "$ext" --force >/dev/null 2>&1; then
            warn "No se pudo instalar extensión de VS Code: $ext"
            FAILED_VSCODE+=("$ext")
        fi
    done < <(read_pkg_file "$REPO_DIR/packages/vscode-extensions.txt")
    ok "Extensiones de VS Code procesadas."
}

configure_greeter() {
    if [[ ! -f "$REPO_DIR/system/greetd/config.toml" ]]; then
        return 0
    fi
    info "Configurando Noctalia Greeter (greetd)..."
    sudo mkdir -p /etc/greetd
    if [[ -f /etc/greetd/config.toml ]]; then
        sudo cp -a /etc/greetd/config.toml "/etc/greetd/config.toml.bak.$(date +%Y%m%d-%H%M%S)"
    fi
    sudo cp "$REPO_DIR/system/greetd/config.toml" /etc/greetd/config.toml
    # Disable conflicting display managers if present, then enable greetd
    for dm in sddm gdm lightdm ly; do
        if systemctl is-enabled "${dm}.service" >/dev/null 2>&1; then
            sudo systemctl disable "${dm}.service" || true
        fi
    done
    sudo systemctl enable greetd.service
    ok "Noctalia Greeter habilitado."
}

configure_services_and_shell() {
    info "Habilitando servicios del sistema y de usuario..."
    for svc in bluetooth.service power-profiles-daemon.service ufw.service; do
        if systemctl list-unit-files "$svc" >/dev/null 2>&1; then
            sudo systemctl enable --now "$svc" >/dev/null 2>&1 || sudo systemctl enable "$svc" >/dev/null 2>&1 || true
        fi
    done

    for usvc in gnome-keyring-daemon.socket podman.socket; do
        systemctl --user enable "$usvc" >/dev/null 2>&1 || true
    done

    # Initialize git-lfs if available
    if command -v git-lfs >/dev/null 2>&1; then
        git lfs install >/dev/null 2>&1 || true
    fi

    # Set Fish as default shell
    if command -v fish >/dev/null 2>&1; then
        local fish_path
        fish_path="$(command -v fish)"
        if [[ "${SHELL:-}" != "$fish_path" ]]; then
            info "Cambiando shell por defecto a Fish ($fish_path)..."
            sudo chsh -s "$fish_path" "$USER" || warn "No se pudo cambiar el shell automáticamente; corré: chsh -s $fish_path"
        fi
    fi
    ok "Servicios y shell configurados."
}

main() {
    echo "============================================================"
    echo "  dotfilesoldwachinmachine — CachyOS + Hyprland + Noctalia  "
    echo "============================================================"

    if $DO_PACKAGES || $DO_AUR || $DO_GREETER || $DO_SERVICES; then
        ensure_sudo
    fi

    $DO_PACKAGES   && install_native_packages
    $DO_AUR        && install_aur_packages
    $DO_FLATPAK    && install_flatpak_packages
    $DO_PACKAGES   && install_dotnet_tools
    $DO_DOTFILES   && deploy_dotfiles
    $DO_PLUGINS    && install_noctalia_plugins
    $DO_VSCODE_EXT && install_vscode_extensions
    $DO_GREETER    && configure_greeter
    $DO_SERVICES   && configure_services_and_shell

    echo ""
    echo "============================================================"
    ok "Migración completada."
    if [[ -d "$BACKUP_DIR" ]]; then
        echo "  Respaldo de configs previas: $BACKUP_DIR"
    fi
    if [[ ${#FAILED_AUR[@]} -gt 0 ]]; then
        warn "Paquetes AUR que fallaron (reintentar manualmente): ${FAILED_AUR[*]}"
    fi
    if [[ ${#FAILED_VSCODE[@]} -gt 0 ]]; then
        warn "Extensiones VS Code que fallaron: ${FAILED_VSCODE[*]}"
    fi
    echo ""
    echo "  Próximos pasos recomendados:"
    echo "   1. Reiniciá la PC para entrar por Noctalia Greeter -> Hyprland."
    echo "   2. Presioná SUPER + W para elegir un wallpaper desde Wallhaven."
    echo "   3. (Opcional) Si querés restaurar claves locales de Fish, ponelas en ~/.config/fish/user.fish"
    echo "============================================================"
}

main "$@"
