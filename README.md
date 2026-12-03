# dotfilesoldwachinmachine

Dotfiles y script de instalación en **un solo comando** para migrar el entorno **CachyOS + Hyprland (Lua) + Noctalia Shell + Fish** junto con todos los plugins de Noctalia, herramientas/IDEs de desarrollo, **Sonora** y **Steam** (sin juegos ni launchers de gaming extra, ni wallpapers).

---

## Instalación en un solo comando (PC nueva con CachyOS)

Como este repositorio es **privado**, la forma más rápida y segura de instalar todo de una sola vez en una PC nueva es con GitHub CLI (`gh`):

```bash
sudo pacman -S --needed --noconfirm git github-cli && gh auth login && gh repo clone JulianLAGG/dotfilesoldwachinmachine ~/dotfilesoldwachinmachine && ~/dotfilesoldwachinmachine/install.sh
```

Alternativa si ya tenés configurada tu clave SSH en GitHub:

```bash
git clone git@github.com:JulianLAGG/dotfilesoldwachinmachine.git ~/dotfilesoldwachinmachine && ~/dotfilesoldwachinmachine/install.sh
```

---

## Opciones del instalador

| Flag | Descripción |
| :--- | :--- |
| *(sin flags)* | Instala paquetes nativos, AUR, Flatpak, `csharp-ls`, dotfiles, plugins de Noctalia, extensiones de VS Code, Noctalia Greeter y servicios. |
| `--only-dotfiles` | Solo despliega los archivos de configuración (con backup automático en `~/.dotfiles-backup/`). |
| `--only-packages` | Solo instala los paquetes nativos, AUR y Flatpak. |
| `--no-aur` | Omite los paquetes de AUR. |
| `--no-flatpak` | Omite los paquetes Flatpak. |
| `--no-greeter` | No reemplaza `/etc/greetd/config.toml` ni habilita `greetd`. |
| `--no-vscode-ext` | Omite la instalación de las extensiones de VS Code. |

---

## Qué incluye

### Entorno y Dotfiles
- **Noctalia Shell 5.x** (`~/.config/noctalia/`, `~/.local/state/noctalia/{settings,state}.toml`, datos de `keybind-cheatsheet`, overlay de animaciones de **Hyprland Visual Editor**).
- **Noctalia Greeter** (`/etc/greetd/config.toml`).
- **Hyprland (Lua)** (`~/.config/hypr/` completo con tus atajos personalizados, layout `latam`, cursor software y carga de Noctalia + HVE).
- **Shell y Terminales:** Fish (`config.fish` sanitizado sin API keys + función `update`), Starship (`mythos`), Kitty, Alacritty, Fastfetch, Btop, Satty, Swash, Micro.
- **Apariencia:** GTK 3/4, Qt5ct/Qt6ct, XSettingsd, NWG-Look, UWSM env, KDE globals, Dolphin, MIME apps.
- **Editores y Git:** `.gitconfig`, VS Code (`settings.json` + 44 extensiones), Zed (`settings.json`, `keymap.json`, `tasks.json` + `csharp-ls`), Sonora (`settings.json`).

### Plugins de Noctalia (12 activos)
- Oficiales: `noctalia/bongocat`, `noctalia/wallhaven`
- Comunidad: `yugaaank/better-clock`, `jinliu/imagemagick-clock`, `tphilippot/git_companion`, `kenn/keybind-cheatsheet`, `oldirtty/color_picker`, `fel/quill`, `thepunkoff/pomodoro`, `aristides/udiskie`, `linux-fertxo/hyprland-visual-editor`, `yuki/lunar-workspaces`

Si querés volver a sincronizar o habilitar los plugins con Noctalia ya abierto:

```bash
~/dotfilesoldwachinmachine/scripts/install-noctalia-plugins.sh
```

### Paquetes incluidos
- `packages/native-desktop.txt`: CachyOS (`cachyos-hypr-noctalia`, `cachyos-fish-config`, `cachyos-settings`, etc.), Noctalia, Hyprland, utilidades CLI, dependencias de plugins y fuentes.
- `packages/native-dev.txt`: Zed, Helix, Micro, Vim, Emacs, Meld, Git/GH/GitHub Desktop, .NET SDK, Java 21/17/latest, Maven, Gradle, Python/uv/pipx, Node/npm, C/C++ (`clang`, `gcc`, `cmake`, `gdb`), Podman/Docker Compose, DBeaver, SQLiteBrowser, Obsidian, Brave, Firefox y **Steam**.
- `packages/aur.txt`: VS Code, JetBrains Rider, JetBrains CLion, OpenCode, DeepSeek CLI, Notion Enhanced y **Sonora**.
- `packages/flatpak.txt`: Bruno (`com.usebruno.Bruno`).

### Excluido intencionalmente
- Wallpapers (se crea `~/Pictures/Wallpapers` vacío; descargá los que quieras con `Super + W`).
- Juegos y launchers de gaming extra (`prismlauncher`, `ckan-bin`, `horizon-launcher-bin`, `mcpelauncher-ui-git`, etc.).
- Drivers específicos de hardware/kernel/bootloader (CachyOS instala los correspondientes a la PC nueva).
- Credenciales, tokens, API keys, historiales y cachés.
