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

# ---------------------------------------------------------------- tela de login (greetd)
# O hyprlogin é um fork do Hyprlock: a tela de login usa o mesmo blur, fontes e cores do
# hyprlock. O ReGreet continua instalado como reserva; se o hyprlogin não estiver disponível,
# o greetd segue com ele (config em system/greetd/).
# Fundo e cores ficam numa pasta que o `greeter` só lê; o script `wallpaper` atualiza a cada
# troca, sem pedir senha.
info "Configurando a tela de login (greetd + hyprlogin)"
sudo install -d -o "$USER" -m755 /var/lib/greeter-tema
sudo install -d -m755 /etc/greetd
sudo install -m644 "$DOTFILES"/system/greetd/{regreet.toml,regreet.css} /etc/greetd/

# hyprlogin não está nos repositórios oficiais: compila do PKGBUILD local (patch
# de compatibilidade com hyprgraphics 0.8.0; o binário do AUR quebra após update).
hlpkg="$(. "$DOTFILES/system/hyprlogin/PKGBUILD" && echo "$pkgname $pkgver-$pkgrel")"
if [ "$(pacman -Q hyprlogin 2>/dev/null)" != "$hlpkg" ] || ldd /usr/bin/hyprlogin 2>/dev/null | grep -q "not found"; then
  if ldd /usr/bin/hyprlogin 2>/dev/null | grep -q "not found"; then
    warn "hyprlogin quebrado por atualização de biblioteca; recompilando"
  fi
  info "Compilando o hyprlogin (patch hyprgraphics 0.8.0)"
  tmp="$(mktemp -d)"
  cp "$DOTFILES"/system/hyprlogin/{PKGBUILD,hyprlogin-hyprgraphics-0.8.patch} "$tmp/"
  if (cd "$tmp" && PKGDEST="$tmp" makepkg -s --noconfirm) &&
     sudo pacman -U --noconfirm "$tmp"/hyprlogin-*.pkg.tar.*; then
    :
  else
    warn "Não consegui compilar o hyprlogin; mantendo a versão atual (se houver)"
  fi
  rm -rf "$tmp"
fi

if command -v hyprlogin >/dev/null; then
  sudo install -d -m755 /etc/hyprlogin
  # Cache do "lembrar usuário/sessão" (tmpfiles do pacote; fallback caso não exista).
  sudo systemd-tmpfiles --create hyprlogin.conf >/dev/null 2>&1 ||
    sudo install -d -o greeter -g greeter -m750 /var/cache/hyprlogin

  # Tema mínimo para o primeiro boot; o `wallpaper` no fim do script sobrescreve com as cores reais.
  if [ ! -f /var/lib/greeter-tema/hyprlogin-colors.conf ] || [ ! -f /var/lib/greeter-tema/wallpaper ]; then
    install -m644 "$DOTFILES/config/wallpaper/starwars.png" /var/lib/greeter-tema/wallpaper
    printf '$accent = rgb(7aa2f7)\n$text = rgba(e2e2e2cc)\n$box = rgba(13131366)\n$error = rgb(ffb4ab)\n$wallpaper = /var/lib/greeter-tema/wallpaper\n' \
      > /var/lib/greeter-tema/hyprlogin-colors.conf
  fi

  # O usuário padrão é preenchido aqui, sem deixar seu nome fixo no repositório público.
  conf="$(mktemp)"
  {
    cat "$DOTFILES/system/hyprlogin/hyprlogin.conf"
    printf '\nsessions:default_user = %s\nsessions:default_session = hyprland.desktop\n' "$USER"
  } > "$conf"

  # Sessão Hyprland do greeter: mesmos monitores/escala e teclado da sessão normal.
  lua="$(mktemp)"
  login_lang="${LANG:-$(sed -n 's/^LANG=//p' /etc/locale.conf 2>/dev/null)}"
  login_lang="${login_lang:-C.UTF-8}"
  {
    echo '-- Gerado pelo install.sh: sessão Hyprland do hyprlogin. Não edite.'
    printf 'hl.env("LANG", "%s")\n' "$login_lang"
    printf 'hl.env("LC_TIME", "%s")\n' "$login_lang"
    echo 'hl.config({ misc = { disable_hyprland_logo = true, disable_splash_rendering = true, force_default_wallpaper = 0 } })'
    echo
    echo '-- Mesmos monitores, escala e teclado da sessão normal.'
    cat "$DOTFILES/config/hypr/monitors.lua"
    echo
    cat "$DOTFILES/config/hypr/input.lua"
    echo
    echo 'hl.on("hyprland.start", function() hl.exec_cmd("hyprlogin") end)'
  } > "$lua"

  # Backup do que for diferente antes de sobrescrever.
  for pair in \
    "/etc/greetd/config.toml:$DOTFILES/system/hyprlogin/greetd-config.toml" \
    "/etc/hyprlogin/hyprlogin.conf:$conf" \
    "/etc/hyprlogin/hyprland-greeter.lua:$lua"; do
    dst="${pair%%:*}"; src="${pair#*:}"
    if [ -f "$dst" ] && ! cmp -s "$dst" "$src"; then
      mkdir -p "$BACKUP"
      sudo cp "$dst" "$BACKUP/$(basename "$dst")"
      warn "Backup: $dst -> $BACKUP/$(basename "$dst")"
    fi
  done

  sudo install -m644 "$DOTFILES/system/hyprlogin/greetd-config.toml" /etc/greetd/config.toml
  sudo install -m644 "$conf" /etc/hyprlogin/hyprlogin.conf
  sudo install -m644 "$lua" /etc/hyprlogin/hyprland-greeter.lua
  rm -f "$conf" "$lua"
  info "Tela de login: hyprlogin (usuário padrão: $USER)"
else
  if [ -f /etc/greetd/config.toml ] && ! cmp -s /etc/greetd/config.toml "$DOTFILES/system/greetd/config.toml"; then
    mkdir -p "$BACKUP"
    sudo cp /etc/greetd/config.toml "$BACKUP/greetd-config.toml"
    warn "Backup: /etc/greetd/config.toml -> $BACKUP/greetd-config.toml"
  fi
  sudo install -m644 "$DOTFILES/system/greetd/config.toml" /etc/greetd/config.toml
  warn "Tela de login: ReGreet (reserva)"
fi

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
