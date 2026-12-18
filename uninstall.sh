#!/usr/bin/env bash

set -euo pipefail

if [[ "${EUID}" -eq 0 ]]; then
  echo "[!] Do not run this script as root. Use your normal user with sudo enabled."
  exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

log() { printf '[+] %s\n' "$*"; }
warn() { printf '[!] %s\n' "$*"; }

# Restore from the OLDEST backup by default: it holds the configs that existed
# before the first install. Later backups only contain this repo's own files
# (taken when re-running install.sh). Override with UBUNTUBSPWM_BACKUP=/path.
if [[ -n "${UBUNTUBSPWM_BACKUP:-}" ]]; then
  [[ -d "$UBUNTUBSPWM_BACKUP" ]] || { warn "UBUNTUBSPWM_BACKUP is not a directory: $UBUNTUBSPWM_BACKUP"; exit 1; }
  RESTORE_BACKUP="$UBUNTUBSPWM_BACKUP"
else
  # Backup names end in YYYYmmdd-HHMMSS, so the glob's sorted order is oldest first.
  backups=("$HOME"/.config-backup-ubuntuBspwm-*)
  RESTORE_BACKUP=""
  [[ -d "${backups[0]}" ]] && RESTORE_BACKUP="${backups[0]}"
fi

remove_path() {
  local target="$1"
  if [[ -e "$target" || -L "$target" ]]; then
    rm -rf "$target"
    log "Removed: $target"
  fi
}

restore_from_backup_if_exists() {
  local source_name="$1"
  local destination="$2"
  local source_path="$RESTORE_BACKUP/$source_name"

  if [[ -n "$RESTORE_BACKUP" && -e "$source_path" ]]; then
    rm -rf "$destination"
    mkdir -p "$(dirname "$destination")"
    cp -a "$source_path" "$destination"
    log "Restored from backup: $destination"
  fi
}

log "Removing ubuntuBspwm user files..."
remove_path "$HOME/.config/nvim"
remove_path "$HOME/.config/bspwm"
remove_path "$HOME/.config/sxhkd"
remove_path "$HOME/.config/picom"
remove_path "$HOME/.config/polybar"
remove_path "$HOME/.config/bin"
remove_path "$HOME/.config/kitty"
remove_path "$HOME/.config/rofi"
remove_path "$HOME/.config/starship.toml"
remove_path "$HOME/.local/bin/wall"
remove_path "$HOME/.local/bin/wallpaper-picker"
remove_path "$HOME/.local/bin/file-manager-smart"
remove_path "$HOME/.local/share/nvim"
remove_path "$HOME/.local/state/nvim"
remove_path "$HOME/.cache/nvim"
remove_path "$HOME/.dmrc"
remove_path "$HOME/.xsession"
remove_path "$HOME/.xinitrc"
remove_path "$HOME/.zshrc"

# Only remove the wallpapers this repo installed; keep the user's own files.
if [[ -d "$SCRIPT_DIR/Wallpaper" && -d "$HOME/Wallpaper" ]]; then
  for wallpaper in "$SCRIPT_DIR"/Wallpaper/*; do
    [[ -f "$wallpaper" ]] || continue
    remove_path "$HOME/Wallpaper/$(basename "$wallpaper")"
  done
elif [[ -d "$HOME/Wallpaper" ]]; then
  warn "Run uninstall.sh from the repo folder to remove the bundled wallpapers. ~/Wallpaper was left untouched."
fi

# Remove the folders only if they are now empty (screenshots are user data).
rmdir "$HOME/Wallpaper" 2>/dev/null || true
rmdir "$HOME/ScreenShots" 2>/dev/null || true

log "Removing installed fonts from ~/.local/share/fonts..."
remove_path "$HOME/.local/share/fonts/ubuntuBspwm"
if [[ -d "$HOME/.local/share/fonts" ]]; then
  # Fonts copied by older versions of install.sh (bundled Nerd Fonts v2).
  find "$HOME/.local/share/fonts" -maxdepth 1 -type f \
    \( -name 'Hack * Nerd Font Complete*' -o -name '3270*Nerd Font Complete*' -o -name 'Hurmit * Nerd Font Complete*' \) \
    -print -delete || true
  fc-cache -f >/dev/null || true
fi

log "Removing helper binaries from /usr/local/bin..."
if command -v sudo >/dev/null 2>&1; then
  sudo rm -f /usr/local/bin/whichSystem.py /usr/local/bin/screenshot
else
  warn "sudo not found. Could not remove /usr/local/bin/whichSystem.py and /usr/local/bin/screenshot."
fi

if [[ -n "$RESTORE_BACKUP" ]]; then
  log "Found backup: $RESTORE_BACKUP"
  restore_from_backup_if_exists "bspwm" "$HOME/.config/bspwm"
  restore_from_backup_if_exists "sxhkd" "$HOME/.config/sxhkd"
  restore_from_backup_if_exists "picom" "$HOME/.config/picom"
  restore_from_backup_if_exists "polybar" "$HOME/.config/polybar"
  restore_from_backup_if_exists "bin" "$HOME/.config/bin"
  restore_from_backup_if_exists "kitty" "$HOME/.config/kitty"
  restore_from_backup_if_exists "rofi" "$HOME/.config/rofi"
  restore_from_backup_if_exists "nvim-config" "$HOME/.config/nvim"
  restore_from_backup_if_exists "nvim-data" "$HOME/.local/share/nvim"
  restore_from_backup_if_exists "nvim-state" "$HOME/.local/state/nvim"
  restore_from_backup_if_exists "nvim-cache" "$HOME/.cache/nvim"
  restore_from_backup_if_exists "starship.toml" "$HOME/.config/starship.toml"
  restore_from_backup_if_exists "local-bin-wall" "$HOME/.local/bin/wall"
  restore_from_backup_if_exists "local-bin-wallpaper-picker" "$HOME/.local/bin/wallpaper-picker"
  restore_from_backup_if_exists "local-bin-file-manager-smart" "$HOME/.local/bin/file-manager-smart"
  restore_from_backup_if_exists ".dmrc" "$HOME/.dmrc"
  restore_from_backup_if_exists ".xsession" "$HOME/.xsession"
  restore_from_backup_if_exists ".xinitrc" "$HOME/.xinitrc"
  restore_from_backup_if_exists ".zshrc" "$HOME/.zshrc"
else
  warn "No backup found (.config-backup-ubuntuBspwm-*). Nothing to restore."
fi

cat <<'MSG'

Uninstall finished.

Notes:
- Installed APT packages are NOT removed automatically.
- Zsh shell default is NOT reverted automatically.

MSG
