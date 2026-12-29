-- Atalhos portados do Omarchy (default/hypr/bindings/*.lua), sem depender dele.
-- Comandos omarchy-* foram trocados por programas comuns.
local ws = require("hypr.workspaces")

local terminal = "foot"
local browser = "librewolf"
local launcher = "pkill -x rofi || rofi -show drun"   -- o mesmo atalho fecha
local files = "arke"   -- ~/.local/bin/arke (install.sh --arke)

local function bind(keys, description, action, options)
  local opts = options or {}
  if description then opts.description = description end
  if type(action) == "string" then action = hl.dsp.exec_cmd(action) end
  hl.bind(keys, action, opts)
end

---------------- Aplicativos ----------------
bind("SUPER + RETURN", "Terminal", terminal)
bind("SUPER + SHIFT + RETURN", "Navegador", browser)
bind("SUPER + SHIFT + B", "Navegador", browser)
bind("SUPER + SHIFT + ALT + B", "Navegador (privado)", browser .. " --private-window")
bind("SUPER + SHIFT + F", "Gerenciador de arquivos", files)
bind("SUPER + SHIFT + N", "Editor", terminal .. " nvim")
bind("SUPER + SHIFT + T", "Monitor de atividade", "tui atividade")

---------------- Dispositivos (janelas flutuantes; aperte de novo para fechar) ----------------
bind("SUPER + CTRL + N", "Wi-Fi", "tui wifi")
bind("SUPER + CTRL + B", "Bluetooth", "tui bluetooth")
bind("SUPER + CTRL + A", "Áudio", "tui audio")
bind("SUPER + CTRL + P", "Perfil de energia", "perfil-energia")
bind("SUPER + SPACE", "Lançador de apps", launcher)
bind("ALT + SPACE", "Lançador de apps", launcher)            -- do repo
bind("SUPER + ALT + SPACE", "Lançador de apps", launcher)
bind("SUPER + ESCAPE", "Menu do sistema", "menu-sistema")
bind("SUPER + K", "Ajuda de atalhos", "atalhos")
bind("SUPER + CTRL + L", "Bloquear sistema", "hyprlock")
bind("SUPER + SHIFT + SPACE", "Mostrar/ocultar barra", "pkill -SIGUSR1 waybar")
bind("SUPER + CTRL + SPACE", "Trocar wallpaper (e cores)", "wallpaper")
bind("SUPER + CTRL + W", "Trocar wallpaper (e cores)", "wallpaper")

---------------- Janelas ----------------
bind("SUPER + W", "Fechar janela", hl.dsp.window.close())
bind("SUPER + Q", "Fechar janela", hl.dsp.window.close())
bind("CTRL + ALT + DELETE", "Sair do Hyprland", [[hyprctl dispatch 'hl.dsp.exit()']])
bind("SUPER + J", "Alternar divisão", hl.dsp.layout("togglesplit"))
bind("SUPER + P", "Pseudo janela", hl.dsp.window.pseudo())
bind("SUPER + T", "Flutuante/mosaico", hl.dsp.window.float({ action = "toggle" }))
bind("SUPER + F", "Tela cheia", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind("SUPER + ALT + F", "Largura total", hl.dsp.window.fullscreen({ mode = "maximized" }))

bind("SUPER + LEFT", "Focar à esquerda", hl.dsp.focus({ direction = "l" }))
bind("SUPER + RIGHT", "Focar à direita", hl.dsp.focus({ direction = "r" }))
bind("SUPER + UP", "Focar acima", hl.dsp.focus({ direction = "u" }))
bind("SUPER + DOWN", "Focar abaixo", hl.dsp.focus({ direction = "d" }))

bind("SUPER + SHIFT + LEFT", "Trocar à esquerda", hl.dsp.window.swap({ direction = "l" }))
bind("SUPER + SHIFT + RIGHT", "Trocar à direita", hl.dsp.window.swap({ direction = "r" }))
bind("SUPER + SHIFT + UP", "Trocar para cima", hl.dsp.window.swap({ direction = "u" }))
bind("SUPER + SHIFT + DOWN", "Trocar para baixo", hl.dsp.window.swap({ direction = "d" }))

bind("ALT + TAB", "Próxima janela", hl.dsp.window.cycle_next())
bind("ALT + TAB", "Trazer janela para frente", hl.dsp.window.bring_to_top())
bind("ALT + SHIFT + TAB", "Janela anterior", hl.dsp.window.cycle_next({ next = false }))
bind("ALT + SHIFT + TAB", "Revelar janela", hl.dsp.window.alter_zorder({ mode = "bottom" }))
bind("CTRL + ALT + TAB", "Próximo monitor", hl.dsp.focus({ monitor = "+1" }))
bind("CTRL + ALT + SHIFT + TAB", "Monitor anterior", hl.dsp.focus({ monitor = "-1" }))

-- code:20 = tecla "-" e code:21 = tecla "=" (funciona no ABNT2).
for _, r in ipairs({ { "", 100 }, { "ALT + ", 25 }, { "CTRL + ", 300 } }) do
  local m, d = r[1], r[2]
  bind("SUPER + " .. m .. "code:20", "Expandir à esquerda", hl.dsp.window.resize({ x = -d, y = 0, relative = true }))
  bind("SUPER + " .. m .. "code:21", "Encolher à esquerda", hl.dsp.window.resize({ x = d, y = 0, relative = true }))
  bind("SUPER + SHIFT + " .. m .. "code:20", "Encolher para cima", hl.dsp.window.resize({ x = 0, y = -d, relative = true }))
  bind("SUPER + SHIFT + " .. m .. "code:21", "Expandir para baixo", hl.dsp.window.resize({ x = 0, y = d, relative = true }))
end

bind("SUPER + mouse:272", "Mover janela", hl.dsp.window.drag(), { mouse = true })
bind("SUPER + mouse:273", "Redimensionar janela", hl.dsp.window.resize(), { mouse = true })

-- Grupos
bind("SUPER + G", "Agrupar janelas", hl.dsp.group.toggle())
bind("SUPER + ALT + G", "Tirar do grupo", hl.dsp.window.move({ out_of_group = true }))
bind("SUPER + ALT + LEFT", "Mover para grupo à esquerda", hl.dsp.window.move({ into_group = "l" }))
bind("SUPER + ALT + RIGHT", "Mover para grupo à direita", hl.dsp.window.move({ into_group = "r" }))
bind("SUPER + ALT + UP", "Mover para grupo acima", hl.dsp.window.move({ into_group = "u" }))
bind("SUPER + ALT + DOWN", "Mover para grupo abaixo", hl.dsp.window.move({ into_group = "d" }))
bind("SUPER + ALT + TAB", "Próxima do grupo", hl.dsp.group.next())
bind("SUPER + ALT + SHIFT + TAB", "Anterior do grupo", hl.dsp.group.prev())
bind("SUPER + CTRL + LEFT", "Grupo: foco à esquerda", hl.dsp.group.prev())
bind("SUPER + CTRL + RIGHT", "Grupo: foco à direita", hl.dsp.group.next())
for index = 1, 5 do
  bind("SUPER + ALT + code:" .. tostring(index + 9), "Janela " .. index .. " do grupo", hl.dsp.group.active({ index = index }))
end

---------------- Workspaces (1-10 por monitor) ----------------
-- code:10..19 = teclas 1..0 pela posição física (funciona no ABNT2).
for n = 1, 10 do
  local key = "code:" .. tostring(n + 9)
  bind("SUPER + " .. key, "Ir para o workspace " .. n, ws.focus(n))
  bind("SUPER + SHIFT + " .. key, "Mover janela para o workspace " .. n, ws.move_window(n))
  bind("SUPER + SHIFT + ALT + " .. key, "Mover janela (sem seguir) para o workspace " .. n, ws.move_window(n, false))
end

bind("SUPER + TAB", "Próximo workspace", hl.dsp.focus({ workspace = "m+1" }))
bind("SUPER + SHIFT + TAB", "Workspace anterior", hl.dsp.focus({ workspace = "m-1" }))
bind("SUPER + CTRL + TAB", "Último workspace", hl.dsp.focus({ workspace = "previous_per_monitor" }))
bind("SUPER + mouse_down", "Próximo workspace", hl.dsp.focus({ workspace = "m+1" }))
bind("SUPER + mouse_up", "Workspace anterior", hl.dsp.focus({ workspace = "m-1" }))

for dir, name in pairs({ LEFT = "l", RIGHT = "r", UP = "u", DOWN = "d" }) do
  bind("SUPER + SHIFT + ALT + " .. dir, "Mover workspace para o monitor", ws.move_to_monitor(name))
  bind("SUPER + SHIFT + CTRL + " .. dir, "Mover janela para o monitor", ws.move_window_to_monitor(name))
end

bind("SUPER + S", "Scratchpad", hl.dsp.workspace.toggle_special("scratchpad"))
bind("SUPER + ALT + S", "Mover para o scratchpad", hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }))

---------------- Área de transferência ----------------
local function send_shortcut_once(mods, key)
  return function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
    hl.timer(function()
      hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
    end, { timeout = 50, type = "oneshot" })
  end
end

local function is_terminal()
  local w = hl.get_active_window()
  local class = w and (w.class or w.initial_class) or ""
  return class:match("kitty") or class:match("[Aa]lacritty") or class:match("foot") or class:match("ghostty")
end

local function universal(mods, key, tmods, tkey)
  return function()
    if is_terminal() then send_shortcut_once(tmods, tkey)() else send_shortcut_once(mods, key)() end
  end
end

bind("SUPER + A", "Selecionar tudo", send_shortcut_once("CTRL", "A"))
bind("SUPER + C", "Copiar", universal("CTRL", "C", "CTRL SHIFT", "C"))
bind("SUPER + V", "Colar", universal("CTRL", "V", "CTRL SHIFT", "V"))
bind("SUPER + X", "Recortar", send_shortcut_once("CTRL", "X"))
bind("SUPER + CTRL + V", "Histórico da área de transferência", "cliphist list | rofi -dmenu -display-columns 2 -p '󰅌 ' | cliphist decode | wl-copy")

---------------- Capturas ----------------
-- Salva em ~/Imagens/Capturas e copia; a notificação abre o editor (Gradia).
bind("PRINT", "Captura de área", "captura area")
bind("SUPER + CTRL + ALT + C", "Captura de área", "captura area")
bind("ALT + Z", "Captura de área", "captura area")             -- do repo
bind("SHIFT + PRINT", "Captura da tela", "captura tela")
bind("CTRL + PRINT", "Captura da janela", "captura janela")
bind("SUPER + SHIFT + PRINT", "Pasta de capturas", "captura pasta")
bind("SUPER + PRINT", "Seletor de cores", "pkill hyprpicker || hyprpicker -a")

---------------- Mídia, volume e brilho ----------------
local locked = { locked = true }
local rep = { locked = true, repeating = true }
-- swayosd-client muda o valor e mostra o pop-up (o servidor sobe no autostart).
local osd = "swayosd-client "
bind("XF86AudioRaiseVolume", "Volume +", osd .. "--output-volume raise", rep)
bind("XF86AudioLowerVolume", "Volume -", osd .. "--output-volume lower", rep)
bind("ALT + XF86AudioRaiseVolume", "Volume +1", osd .. "--output-volume +1", rep)
bind("ALT + XF86AudioLowerVolume", "Volume -1", osd .. "--output-volume -1", rep)
bind("ALT + bracketright", "Volume +", osd .. "--output-volume raise", { repeating = true })   -- do repo
bind("ALT + bracketleft", "Volume -", osd .. "--output-volume lower", { repeating = true })    -- do repo
bind("XF86AudioMute", "Mudo", osd .. "--output-volume mute-toggle", locked)
bind("XF86AudioMicMute", "Microfone mudo", osd .. "--input-volume mute-toggle", locked)
bind("XF86MonBrightnessUp", "Brilho +", osd .. "--brightness raise", rep)
bind("XF86MonBrightnessDown", "Brilho -", osd .. "--brightness lower", rep)
bind("ALT + XF86MonBrightnessUp", "Brilho +1", osd .. "--brightness +1", rep)
bind("ALT + XF86MonBrightnessDown", "Brilho -1", osd .. "--brightness -1", rep)
bind("XF86AudioNext", "Próxima faixa", osd .. "--playerctl next", locked)
bind("XF86AudioPrev", "Faixa anterior", osd .. "--playerctl prev", locked)
bind("XF86AudioPlay", "Play/pause", osd .. "--playerctl play-pause", locked)
bind("XF86AudioPause", "Play/pause", osd .. "--playerctl play-pause", locked)

---------------- Notificações (swaync) ----------------
bind("SUPER + comma", "Fechar última notificação", "swaync-client --close-latest -sw")
bind("SUPER + SHIFT + comma", "Fechar todas as notificações", "swaync-client -C -sw")
bind("SUPER + ALT + comma", "Fechar última notificação", "swaync-client --close-latest -sw")
bind("SUPER + CTRL + comma", "Primeira ação da última notificação (ex.: Editar)", "swaync-client -a 0 -sw")
bind("SUPER + SHIFT + ALT + comma", "Central de notificações (histórico)", "swaync-client -op -sw")
bind("SUPER + CTRL + ALT + comma", "Não perturbe", "swaync-client -d -sw")

---------------- Zoom ----------------
bind("SUPER + CTRL + Z", "Zoom +", function()
  local zoom = hl.get_config("cursor.zoom_factor") or 1
  hl.config({ cursor = { zoom_factor = zoom + 1 } })
end)
bind("SUPER + CTRL + ALT + Z", "Zoom normal", function()
  hl.config({ cursor = { zoom_factor = 1 } })
end)

