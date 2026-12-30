#!/usr/bin/env bash
# Instala o rice num Arch Linux recém-instalado (archinstall, perfil minimal).
# Uso: git clone <repo> ~/dotfiles && ~/dotfiles/install.sh
#      ~/dotfiles/install.sh --cursor        # só uma etapa
#      ~/dotfiles/install.sh --cursor --vpn  # várias etapas
# Pode ser rodado de novo sem problemas (é idempotente). Rode --help para ver as flags.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
export PATH="$HOME/.local/bin:$PATH"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*"; }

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

# ---------------------------------------------------------------- pacotes
instalar_pacotes() {
  info "Instalando pacotes (packages.txt)"
  local pacotes
  pacotes="$(grep -vE '^\s*(#|$)' "$DOTFILES/packages.txt")"
  # O swaync-sanfona (em notificações) substitui o swaync: pedir o oficial daria conflito.
  if pacman -Q swaync-sanfona >/dev/null 2>&1; then pacotes="$(grep -vx swaync <<<"$pacotes")"; fi
  sudo pacman -Syu --needed --noconfirm - <<<"$pacotes"
}

# ---------------------------------------------------------------- notificações (swaync com patch)
instalar_notificacoes() {
  # Notificação longa fica com 2 linhas: o 1º clique expande, o 2º abre (system/swaync/).
  local sanfona tmp
  sanfona="$(. "$DOTFILES/system/swaync/PKGBUILD" && echo "$pkgname $pkgver-$pkgrel")"
  if [ "$(pacman -Q swaync-sanfona 2>/dev/null)" != "$sanfona" ]; then
    info "Compilando o swaync com notificações expansíveis"
    backup_and_link "$DOTFILES/config/swaync" "$CONFIG/swaync"
    tmp="$(mktemp -d)"
    cp "$DOTFILES"/system/swaync/{PKGBUILD,sanfona.patch} "$tmp/"
    # --ask 4: aceita remover o swaync oficial, que conflita com este.
    if (cd "$tmp" && PKGDEST="$tmp" makepkg -s --noconfirm) &&
       sudo pacman -U --noconfirm --ask 4 "$tmp"/swaync-sanfona-*.pkg.tar.*; then
      if [ -n "${WAYLAND_DISPLAY:-}" ] && pkill -x swaync; then setsid -f swaync >/dev/null 2>&1; fi
    else
      warn "Não consegui compilar o swaync-sanfona; o swaync atual continua"
    fi
    rm -rf "$tmp"
  fi
}

# ---------------------------------------------------------------- links
instalar_links() {
  local dir name old script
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
}

# ---------------------------------------------------------------- fontes da waybar
instalar_fontes() {
  info "Instalando fontes do gatinho/caveira da waybar"
  mkdir -p "$HOME/.local/share/fonts"
  cp -u "$DOTFILES"/config/waybar/scripts/fonts/*.ttf "$HOME/.local/share/fonts/"
  chmod +x "$DOTFILES"/config/waybar/scripts/*.sh
  fc-cache -f >/dev/null
}

# ---------------------------------------------------------------- ícones (Colloid)
instalar_icones() {
  # Todas as cores do Colloid no sistema (a tela de login também usa); o script `wallpaper`
  # escolhe a cor mais próxima do tema. Versão fixa: troque COLLOID_TAG para atualizar.
  local COLLOID_TAG=2026-08-10 tmp
  if [ "$(cat /usr/share/icons/Colloid/.dotfiles-versao 2>/dev/null)" != "$COLLOID_TAG" ]; then
    info "Instalando os ícones Colloid ($COLLOID_TAG, todas as cores)"
    tmp="$(mktemp -d)"
    git clone --quiet --depth 1 --branch "$COLLOID_TAG" \
      https://github.com/vinceliuice/Colloid-icon-theme.git "$tmp/colloid"
    (cd "$tmp/colloid" && sudo ./install.sh -t all >/dev/null)
    echo "$COLLOID_TAG" | sudo tee /usr/share/icons/Colloid/.dotfiles-versao >/dev/null
    rm -rf "$tmp"
  fi
}

# ---------------------------------------------------------------- cursor (Bibata Aurora 1.2)
instalar_cursor() {
  # Uso interno: instalar_cursor [tamanho_em_px]; sem argumento mantém o tamanho configurado.
  # O repo do Bibata Aurora 1.2 traz .ani/.cur do Windows; o win2xcur converte para Xcursor
  # mantendo hotspot e animação. O bin/cursor instala em /usr/share/icons e acompanha o
  # modo dark/light do wallpaper. Nenhum binário de cursor entra no repo.
  local tamanho="${1:-}" tmp real ini
  backup_and_link "$DOTFILES/bin/cursor" "$HOME/.local/bin/cursor"
  if [ -z "$tamanho" ]; then
    tamanho="$(sed -n 's/^hl.env("XCURSOR_SIZE", "\([0-9]*\)")/\1/p' "$DOTFILES/config/hypr/envs.lua" 2>/dev/null | head -1)"
    [ -n "$tamanho" ] || tamanho=24
  fi
  if ! command -v win2xcurtheme >/dev/null 2>&1; then
    info "Compilando o conversor de cursores (win2xcur)"
    tmp="$(mktemp -d)"
    cp "$DOTFILES/system/win2xcur/PKGBUILD" "$tmp/"
    if (cd "$tmp" && PKGDEST="$tmp" makepkg -s --noconfirm) &&
       sudo pacman -U --noconfirm "$tmp"/win2xcur-*.pkg.tar.*; then
      :
    else
      warn "Não consegui instalar o win2xcur; o cursor fica no padrão"
    fi
    rm -rf "$tmp"
  fi
  if command -v win2xcurtheme >/dev/null 2>&1; then
    info "Instalando o cursor Bibata Aurora 1.2 (animado, ${tamanho} px)"
    sudo -v 2>/dev/null || true         # renova o cache: compilações longas podem expirá-lo

    # Persiste o tamanho no Hyprland e no GTK (edita o arquivo real para não quebrar symlinks).
    real="$(readlink -f "$DOTFILES/config/hypr/envs.lua")"
    if [ -f "$real" ]; then
      sed -i -E "s/^(hl\.env\(\"(XCURSOR_SIZE|HYPRCURSOR_SIZE)\", \")[0-9]+(\"\))/\1$tamanho\3/" "$real"
    fi
    for ini in "$DOTFILES/config/gtk-3.0/settings.ini" "$DOTFILES/config/gtk-4.0/settings.ini"; do
      real="$(readlink -f "$ini")"
      [ -f "$real" ] || continue
      if grep -q '^gtk-cursor-theme-size=' "$real"; then
        sed -i "s/^gtk-cursor-theme-size=.*/gtk-cursor-theme-size=$tamanho/" "$real"
      else
        sed -i "/^\[Settings\]/a gtk-cursor-theme-size=$tamanho" "$real"
      fi
    done
    gsettings set org.gnome.desktop.interface cursor-size "$tamanho" 2>/dev/null || true

    # Converte as duas variantes (escura e clara) e aplica a do modo atual.
    "$DOTFILES/bin/cursor" light &&
      "$DOTFILES/bin/cursor" dark &&
      "$DOTFILES/bin/cursor" auto ||
      warn "Não consegui instalar/aplicar o cursor"
  fi
}

# ---------------------------------------------------------------- tela de login (greetd)
instalar_login() {
  # O hyprlogin é um fork do Hyprlock: a tela de login usa o mesmo blur, fontes e cores do
  # hyprlock. O ReGreet continua instalado como reserva; se o hyprlogin não estiver disponível,
  # o greetd segue com ele (config em system/greetd/).
  # Fundo e cores ficam numa pasta que o `greeter` só lê; o script `wallpaper` atualiza a cada
  # troca, sem pedir senha.
  local hlpkg tmp conf lua login_lang pair dst src dm
  info "Configurando a tela de login (greetd + hyprlogin)"
  sudo install -d -o "$USER" -m755 /var/lib/greeter-tema
  sudo install -d -m755 /etc/greetd
  sudo install -m644 "$DOTFILES"/system/greetd/{regreet.toml,regreet.css} /etc/greetd/

  # hyprlogin não está nos repositórios oficiais: compila do PKGBUILD local (patch de
  # compatibilidade com hyprgraphics >= 0.8). Como é compilado aqui, quebra quando as libs do
  # Hyprland mudam de versão; o hook do pacman + hyprlogin-rebuild.service recompilam sozinhos
  # (depois do update e, se ainda estiver quebrado, no boot antes do greetd).
  local d=/usr/local/lib/dotfiles
  sudo install -D -o root -g root -m755 "$DOTFILES/system/hyprlogin/hyprlogin-rebuild" "$d/hyprlogin-rebuild"
  sudo install -d -m755 "$d/hyprlogin"
  sudo install -m644 "$DOTFILES"/system/hyprlogin/{PKGBUILD,*.patch} "$d/hyprlogin/"
  tmp="$(mktemp)"
  sed "s/@USUARIO@/$USER/" "$DOTFILES/system/hyprlogin/hyprlogin-rebuild.service" > "$tmp"
  sudo install -m644 "$tmp" /etc/systemd/system/hyprlogin-rebuild.service
  rm -f "$tmp"
  sudo install -D -m644 "$DOTFILES/system/hyprlogin/hyprlogin-rebuild.hook" /etc/pacman.d/hooks/hyprlogin-rebuild.hook
  sudo systemctl daemon-reload
  sudo systemctl enable hyprlogin-rebuild.service >/dev/null 2>&1 || warn "Não consegui ativar o hyprlogin-rebuild"

  hlpkg="$(. "$DOTFILES/system/hyprlogin/PKGBUILD" && echo "$pkgname $pkgver-$pkgrel")"
  if [ "$(pacman -Q hyprlogin 2>/dev/null)" != "$hlpkg" ] || ! [ -x /usr/bin/hyprlogin ] ||
     ldd /usr/bin/hyprlogin 2>/dev/null | grep -q "not found"; then
    info "Compilando o hyprlogin"
    # Dependências de compilação (o rebuild automático roda sem -s).
    sudo pacman -S --needed --noconfirm --asdeps cmake hyprwayland-scanner libdrm pango pkgconf wayland-protocols \
      cairo greetd hyprgraphics hyprlang hyprutils libxkbcommon wayland ||
      warn "Não consegui instalar as dependências do hyprlogin"
    sudo "$d/hyprlogin-rebuild" "$USER" --forcar ||
      warn "Não consegui compilar o hyprlogin; mantendo a versão atual (se houver)"
  fi

  # Só aponta o greetd para o hyprlogin se o binário existir E carregar (sem .so faltando);
  # um binário quebrado aqui é exatamente o que deixa o boot com a tela preta.
  if [ -x /usr/bin/hyprlogin ] && ! ldd /usr/bin/hyprlogin 2>/dev/null | grep -q "not found"; then
    sudo install -d -m755 /etc/hyprlogin
    # Cache do "lembrar usuário/sessão" (tmpfiles do pacote; fallback caso não exista).
    sudo systemd-tmpfiles --create hyprlogin.conf >/dev/null 2>&1 ||
      sudo install -d -o greeter -g greeter -m750 /var/cache/hyprlogin

    # Tema mínimo para o primeiro boot; o `wallpaper` (cores) sobrescreve com as cores reais.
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
      # Se o hyprlogin não abrir (ex.: lib atualizada e ainda não recompilado), cai no ReGreet
      # em vez de deixar o Hyprland do greeter com a tela vazia.
      echo 'hl.on("hyprland.start", function() hl.exec_cmd("hyprlogin || regreet") end)'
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

  # Antes o Hyprland abria pelo ~/.bash_profile no tty1; agora quem abre é a tela de login.
  if grep -qs '>>> dotfiles: iniciar Hyprland' "$HOME/.bash_profile" 2>/dev/null; then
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
}

# ---------------------------------------------------------------- VPN (Fortinet)
instalar_vpn() {
  # Fortinet: ajudante root (copiado, não linkado) e sudo sem senha só para ele; a senha da VPN é
  # pedida no rofi. O perfil fica em /etc/openfortivpn/config (sem a senha) e não é tocado aqui.
  local sudoers_tmp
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
}

# ---------------------------------------------------------------- utilidades (limpeza do sistema)
instalar_utilidades() {
  # Ajudante root para limpeza de caches/logs/TRIM, chamado via pkexec (senha pelo polkit,
  # sem regra de sudo sem senha). O usuário limpa lixeira e ~/.cache direto, sem root.
  info "Instalando as utilidades de limpeza do sistema"
  backup_and_link "$DOTFILES/bin/utilidades" "$HOME/.local/bin/utilidades"
  sudo install -D -o root -g root -m755 "$DOTFILES/system/utilidades/limpeza-sistema" \
    /usr/local/lib/dotfiles/limpeza-sistema
}

# ---------------------------------------------------------------- calendário (lvsk-calendar)
instalar_calendario() {
  # Calendário TUI no foot, aberto pelo clique direito no relógio (bin/calendario).
  # As cores do calendário são geradas pelo matugen (templates/lvsk-calendar-config).
  info "Instalando o calendário (lvsk-calendar)"
  if ! command -v lvsk-calendar >/dev/null; then
    if command -v yay >/dev/null; then
      yay -S --needed --noconfirm lvsk-calendar
    else
      warn "yay não encontrado: instale lvsk-calendar do AUR manualmente"
      return 0
    fi
  fi
  backup_and_link "$DOTFILES/bin/calendario" "$HOME/.local/bin/calendario"
  # Gera ~/.config/lvsk-calendar/config com as cores do wallpaper atual.
  aplicar_wallpaper_atual
}

# ---------------------------------------------------------------- cores do wallpaper
aplicar_wallpaper_atual() {
  # Na reinstalação, mantém o wallpaper e o modo (dark/light) atuais.
  local STATE WALL MODE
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
}

instalar_wallpaper() {
  # Gera as cores de todos os apps (matugen) a partir do wallpaper atual.
  info "Gerando as cores a partir do wallpaper"
  aplicar_wallpaper_atual
}

# ---------------------------------------------------------------- Arke (gerenciador de arquivos)
instalar_arke() {
  # Instalador oficial do projeto (https://github.com/Koimsurai/Arke), sem root:
  # coloca o app em ~/.local/arke.app e o link em ~/.local/bin/arke.
  if [ -x "$HOME/.local/bin/arke" ]; then
    info "Arke já instalado"
    return 0
  fi
  info "Instalando o Arke (gerenciador de arquivos)"
  curl -fsSL https://github.com/Koimsurai/Arke/releases/latest/download/install.sh | sh \
    || warn "Não consegui instalar o Arke; o nautilus continua como reserva"
}

# ---------------------------------------------------------------- apps padrão
instalar_apps() {
  # Pastas no Arke, textos no GNOME Text Editor e imagens no Loupe
  # (só acrescenta ao ~/.config/mimeapps.list).
  info "Definindo apps padrão (pastas: arke, textos: gnome-text-editor, imagens: loupe)"
  if [ -f "$HOME/.local/share/applications/io.github.koimsurai.Arke.desktop" ]; then
    xdg-mime default io.github.koimsurai.Arke.desktop inode/directory
  else
    xdg-mime default org.gnome.Nautilus.desktop inode/directory
  fi
  xdg-mime default org.gnome.TextEditor.desktop \
    text/plain text/markdown text/x-log text/csv text/x-csrc text/x-chdr text/x-c++src \
    text/x-python text/x-script.python text/x-shellscript application/x-shellscript \
    text/x-lua application/json application/xml text/xml application/toml text/x-toml \
    application/x-yaml text/x-yaml text/x-ini application/x-desktop
  xdg-mime default org.gnome.Loupe.desktop \
    image/png image/jpeg image/gif image/webp image/bmp image/tiff image/svg+xml \
    image/avif image/heif image/heic image/jxl image/x-icon image/vnd.microsoft.icon
}

# ---------------------------------------------------------------- serviços
instalar_servicos() {
  # O impala (Wi-Fi, SUPER+CTRL+N) fala com o iwd: o NetworkManager precisa usá-lo por baixo.
  local NM_IWD=/etc/NetworkManager/conf.d/wifi_backend.conf svc
  if ! grep -qs '^wifi.backend=iwd' "$NM_IWD" 2>/dev/null; then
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
}

# ---------------------------------------------------------------- checagens e dispatcher
[ "$(id -u)" -ne 0 ] || { echo "Rode como seu usuário (sem sudo); o script pede a senha quando precisar."; exit 1; }
command -v pacman >/dev/null || { echo "Este script é para Arch Linux."; exit 1; }

ETAPAS=(pacotes notificacoes links fontes icones cursor login vpn utilidades calendario wallpaper arke apps servicos)

uso() {
  cat <<EOF
Uso: $0 [flag ...]

Sem flags (ou --all): instalação completa, na ordem padrão:
  ${ETAPAS[*]}

Etapas separadas:
  --pacotes       pacotes do packages.txt (pacman -Syu)
  --notificacoes  swaync-sanfona (notificações expansíveis)  [alias: --swaync]
  --links         symlinks de config/*, bin/* e fish
  --fontes        fontes da waybar
  --icones        ícones Colloid (todas as cores)
  --cursor [N]    win2xcur + cursor Bibata Aurora 1.2 animado (dark/light); N = tamanho em px
                  (24, 32, 48...; padrão 24 se omitido)        [ex.: --cursor 32]
  --login         greetd + hyprlogin + ativação do greetd     [alias: --greeter]
  --vpn           ajudante root e sudoers da VPN Fortinet
  --utilidades    ajudante root da limpeza do sistema (pkexec) [alias: --limpeza]
  --calendario    lvsk-calendar (AUR) + cores do tema no foot  [alias: --agenda]
  --wallpaper     cores do wallpaper (matugen) e tema atual   [alias: --cores]
  --arke          Arke, gerenciador de arquivos (instalador oficial, sem root)
  --apps          apps padrão (mimeapps; pastas abrem no Arke)
  --servicos      NetworkManager/iwd, bluetooth, energia, swayosd
  --help, -h      mostra esta ajuda

Várias flags podem ser combinadas; executam sempre na ordem padrão.
EOF
}

selecionadas=()
cursor_tamanho=""
if [ "$#" -eq 0 ]; then
  selecionadas=("${ETAPAS[@]}")
else
  declare -A pedido=()
  completo=0
  while [ "$#" -gt 0 ]; do
    arg="$1"; shift
    case "$arg" in
      --help|-h) uso; exit 0 ;;
      --all) completo=1 ;;
      --pacotes)      pedido[pacotes]=1 ;;
      --notificacoes|--swaync) pedido[notificacoes]=1 ;;
      --links)        pedido[links]=1 ;;
      --fontes)       pedido[fontes]=1 ;;
      --icones)       pedido[icones]=1 ;;
      --cursor)
        pedido[cursor]=1
        # Tamanho opcional: --cursor 32. Sem número, volta ao padrão (24 px).
        if [[ "${1:-}" =~ ^[0-9]+$ ]]; then cursor_tamanho="$1"; shift
        else cursor_tamanho=24
        fi ;;
      --cursor=*)
        pedido[cursor]=1
        cursor_tamanho="${arg#--cursor=}" ;;
      --login|--greeter) pedido[login]=1 ;;
      --vpn)          pedido[vpn]=1 ;;
      --utilidades|--limpeza) pedido[utilidades]=1 ;;
      --calendario|--agenda) pedido[calendario]=1 ;;
      --wallpaper|--cores) pedido[wallpaper]=1 ;;
      --arke)         pedido[arke]=1 ;;
      --apps)         pedido[apps]=1 ;;
      --servicos)     pedido[servicos]=1 ;;
      *) echo "Flag desconhecida: $arg" >&2; uso >&2; exit 1 ;;
    esac
  done
  if [ -n "$cursor_tamanho" ]; then
    if ! [[ "$cursor_tamanho" =~ ^[0-9]+$ ]] || [ "$cursor_tamanho" -lt 16 ] || [ "$cursor_tamanho" -gt 96 ]; then
      echo "Tamanho de cursor inválido: $cursor_tamanho (use um número de 16 a 96, ex.: --cursor 32)" >&2
      exit 1
    fi
  fi
  if [ "$completo" -eq 1 ]; then
    selecionadas=("${ETAPAS[@]}")
  else
    for etapa in "${ETAPAS[@]}"; do
      [ -n "${pedido[$etapa]:-}" ] && selecionadas+=("$etapa")
    done
  fi
fi

for etapa in "${selecionadas[@]}"; do
  if [ "$etapa" = cursor ]; then
    instalar_cursor "$cursor_tamanho"
  else
    "instalar_$etapa"
  fi
done

if [ "${#selecionadas[@]}" -eq "${#ETAPAS[@]}" ]; then
  info "Pronto! Reinicie: a tela de login abre (escolha a sessão Hyprland na primeira vez)."
  echo "Monitor principal: rode 'monitor-principal hdmi' ou 'monitor-principal notebook' depois de conectar os dois monitores uma vez."
else
  info "Concluído: ${selecionadas[*]}"
fi
if [ -d "$BACKUP" ]; then warn "Configs antigas guardadas em $BACKUP"; fi
