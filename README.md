# dotfiles

Rice para **Arch Linux + Hyprland**, com o visual do
[most-racist-rice-V2](https://github.com/Zeibytes/most-racist-rice-V2) (kitty, waybar com o gatinho,
fuzzel/rofi, hyprlock, nvim, fastfetch, cava, wallpapers) e com os **atalhos e workspaces por monitor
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
3. Depois do reboot, digite usuário e senha no TTY: o Hyprland abre sozinho (tty1).
4. Com o HDMI conectado: `monitor-principal hdmi` (ou `notebook`).

O `install.sh` instala os pacotes de `packages.txt`, faz backup das configs existentes em
`~/.config-backup-<data>/`, cria symlinks de `config/*` para `~/.config/` e de `bin/*` para
`~/.local/bin/`, instala as fontes da waybar e configura o login pelo TTY. Pode rodar de novo
quando quiser. Como são symlinks, editar `~/.config/...` já edita o repo: é só `git commit`.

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
| `bin/monitor-principal` | `monitor-principal hdmi\|notebook`: decide quem fica com os workspaces 1-10 |
| `bin/menu-sistema` | Menu de energia (SUPER+ESC) |
| `reference/` | Cópia das configs do Omarchy, só para consulta |
| `config/hypr/local.lua` | (opcional, fora do git) ajustes só desta máquina |

## Workspaces por monitor

Cada monitor tem seus próprios workspaces 1-10: o principal usa os ids 1-10, o segundo 11-20, e assim
por diante. SUPER+3 vai para o "3" do monitor focado, e a waybar de cada monitor mostra 1-10.
Os monitores são reconhecidos pela descrição (marca/modelo/série), não pela porta.
O estado fica em `~/.local/state/hypr-ws/monitor-workspaces`. Ao ver o notebook pela primeira vez,
ele fica com o bloco 1-10; `monitor-principal hdmi` passa esse bloco para o Dell.

## Atalhos principais

| Atalho | Ação |
|---|---|
| SUPER+RETURN / SUPER+SHIFT+RETURN | kitty / LibreWolf |
| SUPER+SPACE ou ALT+SPACE | fuzzel |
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
| PRINT ou ALT+Z | Captura de região (satty) |
| SUPER+CTRL+L | Bloquear (hyprlock) |
| SUPER+ESC | Menu de energia |
| ALT+[ / ALT+] | Volume |

**Ficaram de fora**, porque dependem do shell e dos menus do Omarchy: menu do Omarchy, temas,
painéis da barra (SUPER+CTRL+1..9, Áudio/Bluetooth/Rede), Bitwarden do omarchy-shell, ditado,
webapps (SUPER+SHIFT+A/E/Y…), emojis, gravação de tela, OCR e lembretes. Para recriar algum,
adicione um `bind(...)` em `config/hypr/bindings.lua`.
