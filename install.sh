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

# Links de configs que saíram do repo (kitty, fuzzel) ficam quebrados: remove.
for old in kitty fuzzel notificacoes; do
  if [ -L "$CONFIG/$old" ] && [ ! -e "$CONFIG/$old" ]; then rm "$CONFIG/$old"; fi
done

info "Ligando scripts em ~/.local/bin"
mkdir -p "$HOME/.local/bin"
for script in "$DOTFILES"/bin/*; do
  chmod +x "$script"
  backup_and_link "$script" "$HOME/.local/bin/$(basename "$script")"
done

info "Ativando o prompt starship e os extras do fish"
backup_and_link "$DOTFILES/shell/starship.fish" "$CONFIG/fish/conf.d/starship.fish"
backup_and_link "$DOTFILES/shell/fish.fish" "$CONFIG/fish/conf.d/dotfiles.fish"

# ---------------------------------------------------------------- fontes da waybar
info "Instalando fontes do gatinho/caveira da waybar"
mkdir -p "$HOME/.local/share/fonts"
cp -u "$DOTFILES"/config/waybar/scripts/fonts/*.ttf "$HOME/.local/share/fonts/"
chmod +x "$DOTFILES"/config/waybar/scripts/*.sh
fc-cache -f >/dev/null

# ---------------------------------------------------------------- ícones (Colloid)
# Todas as cores do Colloid no sistema (a tela de login também usa); o script `wallpaper`
# escolhe a cor mais próxima do tema. Versão fixa: troque COLLOID_TAG para atualizar.
COLLOID_TAG=2026-08-10
if [ "$(cat /usr/share/icons/Colloid/.dotfiles-versao 2>/dev/null)" != "$COLLOID_TAG" ]; then
  info "Instalando os ícones Colloid ($COLLOID_TAG, todas as cores)"
  tmp="$(mktemp -d)"
  git clone --quiet --depth 1 --branch "$COLLOID_TAG" \
    https://github.com/vinceliuice/Colloid-icon-theme.git "$tmp/colloid"
  (cd "$tmp/colloid" && sudo ./install.sh -t all >/dev/null)
  echo "$COLLOID_TAG" | sudo tee /usr/share/icons/Colloid/.dotfiles-versao >/dev/null
  rm -rf "$tmp"
fi

# ---------------------------------------------------------------- tela de login (greetd + ReGreet)
# Fundo e cores da tela de login ficam numa pasta do usuário que o `greeter` só lê;
# o script `wallpaper` atualiza a cada troca, sem pedir senha.
info "Configurando a tela de login (greetd + ReGreet)"
sudo install -d -o "$USER" -m755 /var/lib/greeter-tema
sudo install -d -m755 /etc/greetd
if [ -f /etc/greetd/config.toml ] && ! cmp -s /etc/greetd/config.toml "$DOTFILES/system/greetd/config.toml"; then
  mkdir -p "$BACKUP"
  sudo cp /etc/greetd/config.toml "$BACKUP/greetd-config.toml"
  warn "Backup: /etc/greetd/config.toml -> $BACKUP/greetd-config.toml"
fi
sudo install -m644 "$DOTFILES"/system/greetd/{config.toml,regreet.toml,regreet.css} /etc/greetd/

# ---------------------------------------------------------------- VPN (openfortivpn)
# Ajudante root (copiado, não linkado: o usuário não pode editá-lo) e sudo sem senha só para ele,
# assim a waybar conecta/desconecta pedindo apenas a senha da VPN. O perfil fica em
# /etc/openfortivpn/config (sem a senha) e não é tocado aqui.
info "Configurando a VPN Fortinet na waybar"
sudo install -D -o root -g root -m755 "$DOTFILES/system/vpn/vpn-fortinet" /usr/local/lib/dotfiles/vpn-fortinet
sudoers_tmp="$(mktemp)"
sed "s/@USUARIO@/$USER/" "$DOTFILES/system/vpn/sudoers" > "$sudoers_tmp"
if sudo visudo -cf "$sudoers_tmp" >/dev/null; then
  sudo install -o root -g root -m440 "$sudoers_tmp" /etc/sudoers.d/dotfiles-vpn
else
  warn "Regra de sudo da VPN inválida; não instalada"
fi
rm -f "$sudoers_tmp"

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

# ---------------------------------------------------------------- apps padrão
# Textos no GNOME Text Editor e imagens no Loupe (só acrescenta ao ~/.config/mimeapps.list).
info "Definindo apps padrão (textos: gnome-text-editor, imagens: loupe)"
xdg-mime default org.gnome.TextEditor.desktop \
  text/plain text/markdown text/x-log text/csv text/x-csrc text/x-chdr text/x-c++src \
  text/x-python text/x-script.python text/x-shellscript application/x-shellscript \
  text/x-lua application/json application/xml text/xml application/toml text/x-toml \
  application/x-yaml text/x-yaml text/x-ini application/x-desktop
xdg-mime default org.gnome.Loupe.desktop \
  image/png image/jpeg image/gif image/webp image/bmp image/tiff image/svg+xml \
  image/avif image/heif image/heic image/jxl image/x-icon image/vnd.microsoft.icon

# ---------------------------------------------------------------- login pela tela do greetd
# Antes o Hyprland abria pelo ~/.bash_profile no tty1; agora quem abre é a tela de login.
if grep -qs '>>> dotfiles: iniciar Hyprland' "$HOME/.bash_profile"; then
  info "Removendo o login pelo TTY do ~/.bash_profile"
  sed -i '/>>> dotfiles: iniciar Hyprland/,/<<< dotfiles <<</d' "$HOME/.bash_profile"
fi

for dm in gdm sddm lightdm lxdm ly; do
  if systemctl is-enabled "$dm.service" >/dev/null 2>&1; then
    warn "Desativando gerenciador de login $dm"
    sudo systemctl disable "$dm.service"
  fi
done
# Sem --now: não derruba a sessão atual; a tela aparece no próximo boot.
sudo systemctl enable greetd.service >/dev/null 2>&1 || warn "Não consegui ativar o greetd"

# ---------------------------------------------------------------- serviços
# O impala (Wi-Fi, SUPER+CTRL+N) fala com o iwd: o NetworkManager precisa usá-lo por baixo.
NM_IWD=/etc/NetworkManager/conf.d/wifi_backend.conf
if ! grep -qs '^wifi.backend=iwd' "$NM_IWD"; then
  info "NetworkManager passa a usar o iwd para o Wi-Fi"
  printf '[device]\nwifi.backend=iwd\n' | sudo tee "$NM_IWD" >/dev/null
  sudo systemctl disable --now wpa_supplicant.service >/dev/null 2>&1 || true
fi

info "Ativando rede, bluetooth, perfis de energia, áudio e pop-ups"
for svc in NetworkManager bluetooth power-profiles-daemon; do
  sudo systemctl enable --now "$svc.service" >/dev/null 2>&1 || warn "Não consegui ativar o $svc"
done
# Pop-up de Caps Lock/Num Lock: o swayosd precisa deste serviço para ler o teclado.
sudo systemctl enable --now swayosd-libinput-backend.service >/dev/null 2>&1 || warn "Não consegui ativar o swayosd-libinput-backend"
systemctl --user enable pipewire.socket pipewire-pulse.socket wireplumber.service >/dev/null 2>&1 || true

info "Pronto! Reinicie: a tela de login abre (escolha a sessão Hyprland na primeira vez)."
if [ -d "$BACKUP" ]; then warn "Configs antigas guardadas em $BACKUP"; fi
echo "Monitor principal: rode 'monitor-principal hdmi' ou 'monitor-principal notebook' depois de conectar os dois monitores uma vez."
