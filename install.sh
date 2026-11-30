#!/usr/bin/env bash
# Instala o rice num Arch Linux recém-instalado (archinstall, perfil minimal).
# Uso: git clone <repo> ~/dotfiles && ~/dotfiles/install.sh
# Pode ser rodado de novo sem problemas (é idempotente).
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*"; }

# ---------------------------------------------------------------- checagens
[ "$(id -u)" -ne 0 ] || { echo "Rode como seu usuário (sem sudo); o script pede a senha quando precisar."; exit 1; }
command -v pacman >/dev/null || { echo "Este script é para Arch Linux."; exit 1; }

# ---------------------------------------------------------------- pacotes
info "Instalando pacotes (packages.txt)"
grep -vE '^\s*(#|$)' "$DOTFILES/packages.txt" | sudo pacman -Syu --needed --noconfirm -

# ---------------------------------------------------------------- links
backup_and_link() {
  local src="$1" dst="$2"
  if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
    return 0                                   # já aponta para o repo
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mkdir -p "$BACKUP"
    mv "$dst" "$BACKUP/"
    warn "Backup: $dst -> $BACKUP/"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "  $dst -> $src"
}

info "Ligando configs em $CONFIG"
for dir in "$DOTFILES"/config/*/; do
  name="$(basename "$dir")"
  backup_and_link "$DOTFILES/config/$name" "$CONFIG/$name"
done

info "Ligando scripts em ~/.local/bin"
mkdir -p "$HOME/.local/bin"
for script in "$DOTFILES"/bin/*; do
  chmod +x "$script"
  backup_and_link "$script" "$HOME/.local/bin/$(basename "$script")"
done

# ---------------------------------------------------------------- fontes da waybar
info "Instalando fontes do gatinho/caveira da waybar"
mkdir -p "$HOME/.local/share/fonts"
cp -u "$DOTFILES"/config/waybar/scripts/fonts/*.ttf "$HOME/.local/share/fonts/"
chmod +x "$DOTFILES"/config/waybar/scripts/*.sh
fc-cache -f >/dev/null

# ---------------------------------------------------------------- cores do wallpaper
# Gera as cores de todos os apps (matugen). Na reinstalação, mantém o wallpaper atual.
info "Gerando as cores a partir do wallpaper"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/wallpaper"
WALL="$DOTFILES/config/wallpaper/starwars.png"
MODE=dark
if [ -s "$STATE/current" ] && [ -f "$(cat "$STATE/current")" ]; then WALL="$(cat "$STATE/current")"; fi
if [ -s "$STATE/mode" ]; then MODE="$(cat "$STATE/mode")"; fi
if [ "$MODE" = light ]; then
  "$DOTFILES/bin/wallpaper" --light "$WALL"
else
  "$DOTFILES/bin/wallpaper" "$WALL"
fi

# ---------------------------------------------------------------- login sem tela de login
info "Configurando login pelo TTY (Hyprland abre sozinho no tty1)"
touch "$HOME/.bash_profile"
if ! grep -q '>>> dotfiles: iniciar Hyprland' "$HOME/.bash_profile"; then
  printf '\n' >> "$HOME/.bash_profile"
  cat "$DOTFILES/shell/login-hyprland.sh" >> "$HOME/.bash_profile"
fi

for dm in gdm sddm lightdm lxdm ly greetd; do
  if systemctl is-enabled "$dm.service" >/dev/null 2>&1; then
    warn "Desativando gerenciador de login $dm"
    sudo systemctl disable "$dm.service"
  fi
done

# ---------------------------------------------------------------- serviços
info "Ativando rede, bluetooth, perfis de energia, áudio e pop-ups"
for svc in NetworkManager bluetooth power-profiles-daemon; do
  sudo systemctl enable --now "$svc.service" >/dev/null 2>&1 || warn "Não consegui ativar o $svc"
done
# Pop-up de Caps Lock/Num Lock: o swayosd precisa deste serviço para ler o teclado.
sudo systemctl enable --now swayosd-libinput-backend.service >/dev/null 2>&1 || warn "Não consegui ativar o swayosd-libinput-backend"
systemctl --user enable pipewire.socket pipewire-pulse.socket wireplumber.service >/dev/null 2>&1 || true

info "Pronto! Reinicie, entre com usuário e senha no TTY e o Hyprland abre."
if [ -d "$BACKUP" ]; then warn "Configs antigas guardadas em $BACKUP"; fi
echo "Monitor principal: rode 'monitor-principal hdmi' ou 'monitor-principal notebook' depois de conectar os dois monitores uma vez."
