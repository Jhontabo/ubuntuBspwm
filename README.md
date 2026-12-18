# ubuntuBspwm

Pacman/arcade-themed BSPWM dotfiles for Ubuntu/Debian, with an automated installer and a full desktop setup (BSPWM, SXHKD, Polybar, Picom, Kitty, Rofi, Zsh + Starship, custom scripts, wallpapers, and fonts).

This setup is based on [ZLCube/KaliBspwm](https://github.com/ZLCube/KaliBspwm), adapted and extended for this repository.

## Desktop Preview

![Desktop Preview 1](./screenshots/desktop-01.png)
![Desktop Preview 2](./screenshots/desktop-02.png)
![Desktop Preview 3](./screenshots/desktop-03.png)
![Desktop Preview 4](./screenshots/desktop-04.png)

## Features

- BSPWM + SXHKD tiling setup
- Polybar and Picom preconfigured
- Picom auto-selects a VM-safe profile (`xrender`, no blur) when virtualized
- Kitty + Rofi themed configuration
- Zsh with Starship
- Included custom scripts (`screenshot`, `whichSystem.py`, `wall`, `file-manager-smart`, polybar helpers)
- Built-in wallpaper collection; Hack Nerd Font (v3) is downloaded during install
- One-command installer for Ubuntu/Desktop and Ubuntu/Server scenarios

## Requirements

- Debian/Ubuntu-based distro
- `sudo` access
- Internet connection for package installation
- An existing display manager or willingness to launch BSPWM with `startx`

## Installation

### Quick Install (`wget` / `curl`)

```bash
bash <(wget -qO- https://raw.githubusercontent.com/Jhontabo/ubuntuBspwm/main/bootstrap.sh)
```

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Jhontabo/ubuntuBspwm/main/bootstrap.sh)
```

### Standard Install (`git clone`)

```bash
git clone --depth 1 https://github.com/Jhontabo/ubuntuBspwm.git
cd ubuntuBspwm
chmod +x install.sh
./install.sh
```

## Uninstall

```bash
cd ubuntuBspwm
chmod +x uninstall.sh
./uninstall.sh
```

- Restores your configs from the **oldest** backup (`~/.config-backup-ubuntuBspwm-*`), which is the one taken before the first install. To use another one: `UBUNTUBSPWM_BACKUP=~/.config-backup-ubuntuBspwm-YYYYmmdd-HHMMSS ./uninstall.sh`
- Removes only the wallpapers this repo installed. Your own files in `~/Wallpaper` and `~/ScreenShots` are kept.

## What `install.sh` Does

- Installs required packages (BSPWM, SXHKD, Polybar, Picom, Kitty, Rofi, Zsh, etc.) plus optional extras when available (dunst, gammastep, nm-applet, flameshot...)
- Copies repo configs to `~/.config`
- Installs wallpapers to `~/Wallpaper`
- Downloads Hack Nerd Font to `~/.local/share/fonts/ubuntuBspwm`
- Installs helper scripts to `/usr/local/bin` and `~/.local/bin`
- Configures Zsh + Starship
- Installs Homebrew (if missing) to get a recent Neovim, and replaces `~/.config/nvim` with the LazyVim starter
- Sets BSPWM as the session in `~/.dmrc`, `~/.xsession` and `~/.xinitrc`
- Creates backups of everything it replaces in `~/.config-backup-ubuntuBspwm-<date>`

## Keybindings

| Keys | Action |
| --- | --- |
| `Alt + Enter` | Terminal (Kitty) |
| `Alt + D` | App launcher (Rofi) |
| `Alt + Q` | Close window |
| `Alt + H/J/K/L` | Focus window left/down/up/right |
| `Alt + Shift + H/J/K/L` | Resize window |
| `Alt + 1..0` / `Alt + Shift + 1..0` | Go to / send window to workspace |
| `Alt + F` | Toggle fullscreen |
| `Alt + S` / `Alt + Shift + Space` | Floating window |
| `Alt + E` | File manager |
| `Alt + W` | Web browser |
| `Alt + Shift + W` | Wallpaper picker |
| `Alt + A` / `Alt + Ctrl + A` | Audio output menu / quick switch |
| `Super + Space` | Toggle keyboard layout (us / latam) |
| `Super + Shift + S` / `Print` | Screenshot (area / full screen) |
| `Alt + Shift + R` | Reload SXHKD |
| `Alt + Shift + E` | Restart BSPWM |

All bindings live in [`Config/sxhkd/sxhkdrc`](./Config/sxhkd/sxhkdrc).

## Repository Structure

```text
ubuntuBspwm/
├── Config/          # bspwm, sxhkd, polybar, picom, kitty, and helper configs
├── .config/         # extra user config files copied by the installer (Starship)
├── rofi/            # rofi config and themes
├── scripts/         # utility scripts installed locally/system-wide
├── screenshots/     # desktop preview images used in README
├── Wallpaper/       # wallpaper collection
├── bootstrap.sh     # quick installer entrypoint for wget/curl
├── install.sh       # main installer
├── uninstall.sh     # uninstall helper (removes files + restores latest backup)
└── .zshrc
```

## Post-Install

1. Log out and select **BSPWM** from your current login manager, or run `startx` if you do not use one.
2. Verify core tools:
   `bspwm --version && sxhkd -v && polybar --version && picom --version`
3. If compositor issues appear, inspect:
   `tail -n 80 ~/.cache/picom.log`

## Credits

- Base repository: [ZLCube/KaliBspwm](https://github.com/ZLCube/KaliBspwm)
- Theme style inspired by Kali/arcade aesthetics
