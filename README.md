# dotfiles

Rice para **Arch Linux + Hyprland**, com o visual do
[most-racist-rice-V2](https://github.com/Zeibytes/most-racist-rice-V2) (kitty, waybar com o gatinho,
rofi, hyprlock, nvim, fastfetch, cava, wallpapers) e com os **atalhos e workspaces por monitor
do Omarchy**, sem depender do Omarchy.

## Instalar do zero

1. Boot pelo pendrive do Arch → `archinstall`:
   - **Profile:** `Minimal` (não escolha GNOME/KDE nem gerenciador de login)
   - **Audio:** `Pipewire` · **Network:** `NetworkManager`
   - Crie seu usuário com permissão de sudo
2. Reinicie, entre no TTY e rode:
   ```sh
   sudo pacman -S --needed git
   git clone https://github.com/vinicius-dsr/dotfiles-v2.git ~/dotfiles
   ~/dotfiles/install.sh
   sudo reboot
   ```
   O `hyprlogin` (tela de login) é compilado do PKGBUILD local (`system/hyprlogin/`) com um patch
   de compatibilidade para o `hyprgraphics` atual. Se a compilação falhar, o install mantém o
   ReGreet (reserva) para não deixar você sem login.
3. Depois do reboot aparece a tela de login (greetd + hyprlogin, fork do Hyprlock). O usuário já
   vem preenchido; digite a senha e a sessão **Hyprland** inicia.
4. Com o HDMI conectado: `monitor-principal hdmi` (ou `notebook`).

O `install.sh` instala os pacotes de `packages.txt`, faz backup das configs existentes em
`~/.config-backup-<data>/`, cria symlinks de `config/*` para `~/.config/` e de `bin/*` para
`~/.local/bin/`, instala as fontes da waybar e configura a tela de login (greetd + hyprlogin, com
ReGreet de reserva). Pode rodar de novo quando quiser. Como são symlinks, editar `~/.config/...` já
edita o repo: é só `git commit`.

### Instalações separadas (flags)

Rode `~/dotfiles/install.sh` sem flags (ou `--all`) para a instalação completa. Para aplicar só uma
parte — por exemplo, instalar o cursor sem rodar `pacman -Syu` nem recompilar o login — use flags:

```sh
~/dotfiles/install.sh --cursor                 # só o cursor (tamanho padrão: 24 px)
~/dotfiles/install.sh --cursor 32              # cursor em 32 px (também aceita --cursor=32)
~/dotfiles/install.sh --notificacoes --cursor  # combinar etapas
~/dotfiles/install.sh --help                   # lista completa
```

| Flag | O que instala |
|---|---|
| `--pacotes` | pacotes de `packages.txt` (`pacman -Syu`) |
| `--notificacoes` (`--swaync`) | `swaync-sanfona`: notificações longas expansíveis |
| `--links` | symlinks de `config/*`, `bin/*` e extras do fish |
| `--fontes` | fontes do gatinho/caveira da waybar |
| `--icones` | ícones Colloid (todas as cores) |
| `--cursor [N]` | `win2xcur` + cursor Bibata Aurora 1.2 animado (dark/light) em `N` px (padrão 24; ex.: `32`, `48`) |
| `--login` (`--greeter`) | greetd + hyprlogin (compilado do PKGBUILD local) |
| `--vpn` | ajudante root e regra de sudo da VPN Fortinet |
| `--utilidades` (`--limpeza`) | ajudante root das utilidades de limpeza (pkexec) |
| `--calendario` (`--agenda`) | `lvsk-calendar` (AUR) + cores do tema no foot |
| `--wallpaper` (`--cores`) | cores matugen do wallpaper atual e tema ativo |
| `--arke` | [Arke](https://github.com/Koimsurai/Arke), gerenciador de arquivos (instalador oficial, sem root, em `~/.local`) |
| `--apps` | apps padrão (mimeapps): pastas no Arke, textos no GNOME Text Editor, imagens no Loupe |
| `--servicos` | NetworkManager/iwd, bluetooth, energia, swayosd |

Várias flags podem ser combinadas e sempre executam na ordem padrão, para não quebrar dependências.

### Tela de login

greetd + [hyprlogin](https://github.com/AuthenticSm1les/hyprlogin) no tty1. O hyprlogin é um fork do
Hyprlock, então a tela de login usa o mesmo fundo, blur, fontes, relógio, campo de senha e botões de
energia do `hyprlock.conf`. Configs em `system/hyprlogin/`: o `hyprlogin.conf` e a sessão Hyprland
vão para `/etc/hyprlogin/` e o `greetd-config.toml` para `/etc/greetd/config.toml` (pelo `install.sh`);
a sessão Hyprland do greeter reaproveita `monitors.lua` e `input.lua`. Depois de mudar esses dois
arquivos, rode o `install.sh` de novo para regenerar `/etc/hyprlogin/hyprland-greeter.lua`.

O pacote não está nos repositórios oficiais do Arch. O `install.sh` compila o `hyprlogin` pelo
`system/hyprlogin/PKGBUILD` local, aplicando `hyprlogin-hyprgraphics-0.8.patch` (o upstream 0.4.0
não compila contra `hyprgraphics >= 0.8`; isso também evita o binário quebrar após update de libs).
Se a compilação falhar, ele mantém o ReGreet, que continua instalado como reserva (`system/greetd/`,
`greetd-regreet` + `cage`).

O fundo e as cores acompanham o wallpaper: o script `wallpaper` gera `hyprlogin-colors.conf` e copia
a imagem + as cores para `/var/lib/greeter-tema/`, que o usuário `greeter` consegue ler.

- Se a tela não abrir: CTRL+ALT+F2 dá um login de texto; veja `journalctl -b -u greetd` e, se preciso,
  rode `start-hyprland`. Para o log detalhado do greeter, troque o `command` de
  `/etc/greetd/config.toml` por `env HYPRLOGIN_DEBUG=1 start-hyprland -- --config /etc/hyprlogin/hyprland-greeter.lua`
  e leia `/var/cache/hyprlogin/debug.log`.
- Voltar ao login pelo TTY: `sudo systemctl disable greetd` e acrescentar ao `~/.bash_profile`:
  `[ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" = 1 ] && exec start-hyprland`
- Voltar ao ReGreet: `sudo install -m644 ~/dotfiles/system/greetd/config.toml /etc/greetd/` e reinicie.

Capturas: são salvas em `~/Imagens/Capturas` e copiadas na hora; clique na notificação para
editar no Gradia (cortar, setas, texto, desfoque, fundo).

## Estrutura

| Caminho | O que é |
|---|---|
| `config/hypr/hyprland.lua` | Entrada; carrega os módulos abaixo |
| `config/hypr/bindings.lua` | Atalhos (portados do Omarchy) |
| `config/hypr/workspaces.lua` | Workspaces 1-10 por monitor (portado do Omarchy) |
| `config/hypr/monitors.lua` | Notebook (AU Optronics) + Dell P2419H |
| `config/hypr/input.lua` | Teclado `br`, repetição, touchpad |
| `config/hypr/looknfeel.lua` | Gaps, blur, animações e regras de janela do rice |
| `config/hypr/hyprlock.conf` / `hypridle.conf` | Tela de bloqueio; bloqueia aos 5 min, suspende aos 15 |
| `system/hyprlogin/` | Tela de login (hyprlogin): config do greeter/greetd + PKGBUILD/patch (compat. hyprgraphics 0.8) |
| `system/greetd/` | ReGreet de reserva, caso o hyprlogin não esteja instalado |
| `bin/monitor-principal` | `monitor-principal hdmi\|notebook`: decide quem fica com os workspaces 1-10 |
| `bin/menu-sistema` | Menu de energia (SUPER+ESC) |
| `bin/tui` | Abre/fecha Wi-Fi, Bluetooth, áudio e btop em janela flutuante |
| `bin/perfil-energia`, `bin/bateria-baixa` | Perfil de energia e aviso de bateria |
| `config/swaync/` | Notificações: popup com botão de fechar, ações e central de histórico |
| `system/swaync/` | Patch do swaync: mensagem longa expande no 1º clique e abre no 2º |
| `bin/notif-lock-icons` | Ícones dos apps com notificações pendentes no topo direito da tela de bloqueio |
| `bin/wallpaper` | Troca o wallpaper e gera as cores (matugen) |
| `bin/cursor`, `system/win2xcur/` | Cursor Bibata Aurora 1.2 animado (convertido de Windows para Xcursor; segue dark/light) |
| `config/matugen/` | Templates de cores de todos os apps |
| `bin/atalhos` | Lista os atalhos do Hyprland que têm descrição, no rofi (SUPER+K) |
| `bin/calendario` | Abre o `lvsk-calendar` no foot (flutuante), pelo clique direito no relógio da waybar |
| `bin/captura` | Capturas de tela (área, tela, janela, pasta) com cópia e notificação |
| `bin/rofi` | Wrapper que contorna falhas do rofi no Hyprland (abre em janela normal, limpa `rofi.pid` velho) |
| `bin/ssh-term` | SSH com `TERM=xterm-256color` quando o terminal local (foot, kitty...) não é conhecido pelo servidor |
| `bin/suspender-na-bateria` | Usado pelo hypridle: suspende só na bateria, nunca na tomada |
| `bin/vpn`, `system/vpn/` | VPN Fortinet na waybar (veja a seção abaixo) |
| `bin/utilidades`, `system/utilidades/` | Limpeza de caches, lixeira, logs, RAM e atividades (veja a seção abaixo) |
| `bin/temperatura` | Módulo `custom/temperatura` da waybar (CPU, com mín/média/máx desde o boot no tooltip) |
| `bin/bluetooth-status` | Módulo `custom/bluetooth` da waybar (ícone, fone e bateria) |
| `shell/` | Extras do fish e prompt starship (veja a seção Shell) |
| `extras/userChrome.css` | Visual do LibreWolf (veja a seção abaixo) |
| `config/{foot,fastfetch,nvim,starship,cava,swayosd,gtk-3.0,gtk-4.0}` | Terminal, fastfetch, Neovim (LazyVim), prompt, visualizador de áudio, OSD e GTK |
| `config/waybar/scripts/` | Gatinho animado da waybar (fontes Waycat/Skulltype e scripts) |
| `config/mango/` | Configuração do compositor mango, mantida no repo |
| `packages.txt` | Pacotes oficiais instalados pelo `install.sh` |
| `reference/` | Cópia das configs do Omarchy, só para consulta |
| `config/hypr/local.lua` | (opcional, fora do git) ajustes só desta máquina |

## Cores dinâmicas (matugen)

As cores **vêm do wallpaper**. O script `wallpaper` (ou **SUPER+CTRL+SPACE** / **SUPER+CTRL+W**)
abre a lista de `~/.config/wallpaper/` no rofi (com miniaturas), troca o fundo e gera uma paleta Material You com o
[matugen](https://github.com/InioX/matugen). A paleta é aplicada na hora em:

foot + starship · waybar · rofi · notificações (swaync) · bordas e abas (SUPER+G) do Hyprland · hyprlock e tela de login (cores e fundo) · cava · apps GTK (adw-gtk3) · cursor (Bibata Aurora 1.2 dark/light)

```sh
wallpaper                      # escolher pelo rofi
wallpaper ~/Imagens/foto.jpg   # qualquer imagem
wallpaper --light foto.jpg     # tema claro
```

- Templates: `config/matugen/templates/`. A config com os arquivos de saída fica em `config/matugen/config.toml`.
- Os arquivos gerados (`colors-matugen.*`, `hypr/colors.lua`, `cava/config`, `gtk-*/colors.css`) ficam
  fora do git. O `install.sh` gera tudo na primeira vez, e quem não tiver o arquivo cai no tema original.
- Os ícones (Colloid) mudam de cor junto: o `wallpaper` escolhe a cor do Colloid mais próxima da
  cor de destaque do tema (azul, roxo, rosa, vermelho, laranja, amarelo, verde, teal ou cinza).
- O wallpaper atual fica gravado em `~/.local/state/wallpaper/current` e volta no próximo login.
- O Neovim continua com o `tokyonight`.

## Cursor (Bibata Aurora 1.2)

O cursor é o [Bibata Aurora 1.2](https://github.com/aceburn24/Bibata-Aurora-v1.2) **animado**,
variante `Dark-Normal` / `Light-Normal` conforme o modo do wallpaper. O projeto original distribui
`*.ani`/`*.cur` do Windows, então o `install.sh --cursor` compila o `win2xcur`
(`system/win2xcur/PKGBUILD`) e o `bin/cursor` converte os arquivos para **Xcursor** (mantendo
hotspot e delay dos frames) em `/usr/share/icons/` — nenhum binário grande é guardado neste repo.

```sh
~/dotfiles/install.sh --cursor       # instala o conversor e as variantes em /usr/share/icons (24 px)
~/dotfiles/install.sh --cursor 32    # idem, mas com cursor de 32 px (ou 48, 64...)
cursor            # segue o modo salvo pelo wallpaper
cursor dark       # força a variante escura
cursor light      # força a variante clara
cursor --status   # mostra o tema e o tamanho ativos
```

O tamanho é gravado em `config/hypr/envs.lua` (`XCURSOR_SIZE`/`HYPRCURSOR_SIZE`) e nos `settings.ini`
do GTK, e aplicado na hora no Hyprland (`hyprctl setcursor`), sem precisar logoff. O `wallpaper` chama
`cursor "$mode"` automaticamente ao trocar o tema. O `default` também herda a
variante ativa (`/usr/share/icons/default/index.theme`), cobrindo a tela de login e apps X11.

## Wi-Fi, Bluetooth, áudio e bateria

Funcionam como os painéis do Omarchy: clique no ícone da waybar ou use o atalho. A janela abre
flutuante no centro, e o mesmo atalho fecha.

| Item | Waybar | Clique | Atalho | App |
|---|---|---|---|---|
| Wi-Fi | ícone + % do sinal (rede no tooltip) | abre | SUPER+CTRL+N | `impala` |
| VPN | 󰦝 verde conectada, cinza desconectada | conecta/desconecta (pede a senha no rofi); direito: log | — | `openfortivpn` |
| Utilidades | 󰃢 limpeza do sistema | clique: limpeza completa; direito: menu de ações | — | `pacman`, `flatpak`, `gio trash`, `journalctl`, `fstrim` |
| Bluetooth | ícone + nº conectados | abre | SUPER+CTRL+B | `bluetui` |
| Áudio | volume (rolar ajusta) | abre / botão direito = mudo | SUPER+CTRL+A | `wiremix` |
| Brilho | % (rolar ajusta) | — | teclas de brilho | `brightnessctl` |
| Bateria | %, cor por nível, tempo no tooltip | alterna o perfil de energia | SUPER+CTRL+P | `powerprofilesctl` |
| Atividade | — | — | SUPER+SHIFT+T | `btop` |
| CPU | `󰻠 12%`; passar o mouse: uso por thread, frequência (mín/média/máx) e carga; salmão a partir de 70%, vermelho forte a partir de 90% | — | — | — |
| Temperatura | `󰔏 63°C` (pacote da CPU); salmão a partir de 75 °C e vermelho forte a partir de 85 °C; passar o mouse: agora, mínima, média e máxima desde o boot, núcleos, NVMe e Wi-Fi | — | — | `bin/temperatura` (`coretemp`) |
| RAM | `󰍛 28%`; passar o mouse: em uso, disponível, total e swap; salmão a partir de 75%, vermelho forte a partir de 90% | — | — | — |
| Disco | `󰋊 39%`; passar o mouse: em uso, livre e total de `/`; salmão a partir de 80%, vermelho forte a partir de 90% | — | — | — |
| Relógio | `HH:MM`, tooltip `dd-mm-YYYY` | clique esquerdo: data `dd-mm-yy`; direito: calendário | — | `lvsk-calendar`, `foot` |

Quando a bateria chega a 10% descarregando, aparece um aviso (`bateria-baixa`).

## Notificações (swaync)

Ficam no canto superior direito, com as cores do wallpaper, e somem após 5s. As críticas ficam
até serem fechadas. Cada notificação tem um **X** visível no canto; clique esquerdo executa a ação
padrão (ex.: abrir a conversa) e as ações extras aparecem como botões (ex.: "Editar" e "Abrir pasta"
nas capturas). Botão direito/meio ou `Delete` fecha a notificação; `Shift+C` fecha todas.

Mensagem longa aparece com 2 linhas: o **1º clique expande** e o **2º abre**. Se ela já cabe, o 1º
clique abre. O swaync não faz isso sozinho, então o `install.sh` compila o `swaync-sanfona`
(`system/swaync/`: PKGBUILD + patch), que substitui o pacote oficial. Ele não é atualizado pelo
`pacman`: para subir de versão, ajuste `pkgver` e `sha256sums` no PKGBUILD, confira se o patch ainda
aplica e rode o `install.sh`. Para voltar ao original: `sudo pacman -S swaync` (aceite remover o
`swaync-sanfona`); o `install.sh` o compila de novo se for rodado depois.

| Atalho | Ação |
|---|---|
| SUPER+, (ou SUPER+ALT+,) | Fechar a última |
| SUPER+SHIFT+, | Fechar todas |
| SUPER+CTRL+, | Primeira ação da última (ex.: "Editar") |
| SUPER+SHIFT+ALT+, | Central de notificações (histórico) |
| SUPER+CTRL+ALT+, | Não perturbe (críticas continuam aparecendo) |

Na waybar, 󰂚 vira 󰂛 em vermelho com o não perturbe ligado. Clique abre a central, botão direito
liga/desliga o não perturbe e o do meio fecha todas.

Na tela de bloqueio, um glifo Nerd Font logo abaixo do campo de senha mostra de quais apps há
notificações pendentes: um ícone por app, do mais antigo para o mais recente (o mais novo fica mais
perto da borda). O ícone só some quando a notificação é fechada ou a central é limpa — esconder o
popup ou esperar os 5s não basta. Quem mantém isso é o `bin/notif-lock-icons`, que escuta o D-Bus de
notificações e grava só os glifos em `~/.cache/notif-lock-icons/glyphs`; conteúdo das notificações
não é gravado.

## Gerenciador de arquivos (Arke)

O padrão é o [Arke](https://github.com/Koimsurai/Arke) (Rust, renderizado na GPU; build Linux em
prévia). `install.sh --arke` roda o instalador oficial (`curl ... | sh`, sem root), que coloca o app em
`~/.local/arke.app` e o link `~/.local/bin/arke`; `--apps` registra o `io.github.koimsurai.Arke.desktop`
como padrão para `inode/directory`. **SUPER+SHIFT+F** abre o Arke e links de pasta de outros apps também.
O `nautilus` continua em `packages.txt` como reserva (portal de arquivos do GTK).

## Calendário

Clique direito no relógio da waybar abre o [lvsk-calendar](https://github.com/Gianluska/lvsk-calendar)
numa janela flutuante do `foot` (600×580, centralizada, sem acumular windowrules). O clique esquerdo
no relógio alterna a hora com a data `dd-mm-yy`.

| Tecla | Ação |
|---|---|
| `↑↓←→` ou `hjkl` | Navegar dias/semanas |
| `[` `]` / `{` `}` | Mês anterior/próximo / ano anterior/próximo |
| `t` | Voltar a hoje |
| `a` `e` `d` | Adicionar / editar / apagar evento no dia selecionado |
| `q` | Fechar (a janela do foot fecha junto) |

Feriados brasileiros vêm da API [Nager.Date](https://date.nager.at) (cache em `~/.cache/lvsk-calendar/`),
eventos ficam em `~/.local/share/lvsk-calendar/events.tsv`. As cores e opções em
`~/.config/lvsk-calendar/config` são geradas pelo matugen a partir do wallpaper
(`config/matugen/templates/lvsk-calendar-config`); para alterar algo permanente, edite esse template e
rode `wallpaper`. Instale com `~/dotfiles/install.sh --calendario`.

## Workspaces por monitor

Cada monitor tem seus próprios workspaces 1-10: o principal usa os ids 1-10, o segundo 11-20, e assim
por diante. SUPER+3 vai para o "3" do monitor focado, e a waybar de cada monitor mostra 1-10.
Os monitores são reconhecidos pela descrição (marca/modelo/série), não pela porta.
O estado fica em `~/.local/state/hypr-ws/monitor-workspaces`. Ao ver o notebook pela primeira vez,
ele fica com o bloco 1-10; `monitor-principal hdmi` passa esse bloco para o Dell.

## Atalhos principais

| Atalho | Ação |
|---|---|
| SUPER+RETURN / SUPER+SHIFT+RETURN | foot / LibreWolf |
| SUPER+SPACE ou ALT+SPACE | rofi (o mesmo atalho fecha) |
| SUPER+W ou SUPER+Q | Fechar janela |
| SUPER+1..0 / +SHIFT / +SHIFT+ALT | Ir / mover janela / mover sem seguir |
| SUPER+TAB, SUPER+SHIFT+TAB, SUPER+CTRL+TAB | Próximo / anterior / último workspace |
| SUPER+SHIFT+ALT+setas | Mover workspace para outro monitor |
| SUPER+SHIFT+CTRL+setas | Mover janela para outro monitor |
| CTRL+ALT+TAB | Focar próximo monitor |
| SUPER+T / F / ALT+F / J | Flutuar / tela cheia / largura total / alternar divisão |
| SUPER+S / SUPER+ALT+S | Scratchpad |
| SUPER+C / V / X / A | Copiar / colar / recortar / selecionar tudo (funciona também no terminal) |
| SUPER+CTRL+V | Histórico do clipboard (cliphist) |
| PRINT ou ALT+Z | Captura de área |
| SHIFT+PRINT / CTRL+PRINT | Captura da tela / da janela ativa |
| SUPER+SHIFT+PRINT | Pasta de capturas (`~/Imagens/Capturas`) |
| SUPER+CTRL+L | Bloquear (hyprlock) |
| SUPER+ESC | Menu de energia |
| SUPER+CTRL+SPACE ou SUPER+CTRL+W | Trocar wallpaper e cores |
| ALT+[ / ALT+] | Volume |

## Shell (fish + starship)

O `install.sh` liga `shell/fish.fish` e `shell/starship.fish` em `~/.config/fish/conf.d/`, sem mexer no
seu `config.fish`.

- `ls`, `ll`, `la`, `lt`: `eza` com ícones, pastas primeiro e status do git
- `cat`: `bat` sem paginação, com as cores do terminal (acompanham o wallpaper)
- `v` = `nvim` (também `EDITOR`), `g` = `git`
- `cd` aprende os diretórios que você usa (zoxide); `cdi` abre a busca
- fzf: CTRL+R histórico, CTRL+T arquivos, ALT+C entrar numa pasta
- Prompt: starship, com a config em `config/starship/starship.toml`

## VPN Fortinet

O módulo `custom/vpn` da waybar mostra o estado da VPN (verde conectada, cinza desconectada). Clique
conecta ou desconecta (pede a senha no rofi) e clique direito mostra o log do `openfortivpn`.

- O perfil (gateway, usuário, certificado) fica em `/etc/openfortivpn/config`, **sem a senha**.
- `system/vpn/vpn-fortinet` é um ajudante root, instalado pelo `install.sh` em
  `/usr/local/lib/dotfiles/vpn-fortinet`. A senha entra pela entrada padrão, nunca por argumento
  nem arquivo.
- `system/vpn/sudoers` libera sem senha só `vpn-fortinet conectar` e `vpn-fortinet desconectar`
  (`/etc/sudoers.d/dotfiles-vpn`, validado com `visudo -c` antes de instalar).

## Utilidades (limpeza do sistema)

O módulo `custom/utilidades` (󰃢) da waybar mantém o sistema limpo:
- **Clique esquerdo:** limpeza completa segura — caches conhecidos do usuário (`~/.cache`),
  lixeira (`gio trash --empty`), logs do usuário, cache de pacotes não instalados do `pacman`
  (`pacman -Sc`, nunca `-Scc`), Flatpaks não usados, logs do sistema (`journalctl --vacuum-size=200M`)
  e `fstrim` no SSD. As partes root pedem a senha uma vez via `pkexec` (agente polkit), sem regra
  de sudo sem senha. Ao final, uma notificação mostra o espaço liberado e o log fica em
  `~/.local/state/utilidades/ultimo.log`.
- **Clique direito:** menu rofi para executar só uma etapa (inclusive o cache de build do
  yay/paru e `drop_caches` para liberar a page cache da RAM, ambos sob demanda), ver o último
  relatório ou abrir o `btop` (`tui atividade`) para inspecionar processos e atividades em
  segundo plano.

Nada é apagado de pastas de documentos e não há `rm -rf` em caminhos arbitrários: só caches
conhecidos, lixeira e logs antigos. Não se mata processo em segundo plano automaticamente nem se
faz `swapoff` (o swap é zram). O ajudante root é `system/utilidades/limpeza-sistema`, instalado em
`/usr/local/lib/dotfiles/limpeza-sistema` pelo `~/dotfiles/install.sh --utilidades`.

```sh
~/dotfiles/install.sh --utilidades   # instala o ajudante root e o link de bin/utilidades
utilidades menu                      # abre o mesmo menu do clique direito
utilidades relatorio                 # mostra o tamanho de caches, lixeira, logs e RAM
```

## LibreWolf

`extras/userChrome.css` deixa a interface do LibreWolf com JetBrains Mono e cantos retos. O
`install.sh` **não** instala esse arquivo: copie para `chrome/userChrome.css` dentro do seu perfil
(veja `about:support`) e ative `toolkit.legacyUserProfileCustomizations.stylesheets` em `about:config`.

## Referência

`reference/omarchy/` guarda uma cópia das configs Lua do Omarchy e `reference/my-hypr/` as da
instalação anterior. Servem só para consulta ao portar atalhos e regras; nada daqui é carregado.

**Ficaram de fora**, porque dependem do shell e dos menus do Omarchy: menu do Omarchy, temas,
painéis numerados da barra (SUPER+CTRL+1..9), Bitwarden do omarchy-shell, ditado,
webapps (SUPER+SHIFT+A/E/Y…), emojis, gravação de tela, OCR e lembretes. Para recriar algum,
adicione um `bind(...)` em `config/hypr/bindings.lua`.
