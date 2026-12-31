-- Visual do most-racist-rice-V2 (Zeibytes).
-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Cores das bordas: geradas do wallpaper pelo matugen em hypr/colors.lua
-- (rode `wallpaper`). Sem o arquivo, usa o azul original do rice.
local ok, c = pcall(require, "hypr.colors")
if not ok or type(c) ~= "table" then
  c = { active_border = "rgba(89b4faff)", active_border_2 = "rgba(89b4faff)", inactive_border = "rgba(595959aa)" }
end
-- Arquivo gerado por uma versão antiga do template pode não ter as cores das abas.
c.tab_active = c.tab_active or "rgba(00000040)"
c.tab_inactive = c.tab_inactive or "rgba(00000020)"
c.tab_text = c.tab_text or "rgb(ffffff)"
c.tab_text_inactive = c.tab_text_inactive or "rgba(ffffff90)"

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
  general = {
    gaps_in = 4,
    gaps_out = 6,

    border_size = 2,

    col = {
      active_border = { colors = { c.active_border, c.active_border_2 }, angle = 45 },
      inactive_border = c.inactive_border,
    },

    -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
    resize_on_border = false,

    -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
    allow_tearing = false,

    layout = "dwindle",
  },

  decoration = {
    rounding = 0,
    rounding_power = 2,

    -- Change transparency of focused and unfocused windows
    active_opacity = 1.0,
    inactive_opacity = 1.0,

    shadow = {
      enabled = true,
      range = 12,
      render_power = 3,
      color = 0xee1a1a1a,
    },

    blur = {
      enabled = true,
      size = 6,
      passes = 2,
      vibrancy = 0.1696,
    },
  },

  animations = {
    enabled = true,
  },
})

-- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("smooth", { type = "bezier", points = { { 0.22, 1 }, { 0.1, 1.1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0.85 }, { 0.25, 1.0 } } })
hl.curve("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.08 } } })
hl.curve("linearish", { type = "bezier", points = { { 0.3, 0.0 }, { 0.7, 1.0 } } })
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })

-- WINDOWS
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "smooth", style = "popin 95%" })
-- Abrir: a janela sobe vinda da borda de baixo. Fechar: sobe e sai pela borda de cima.
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, bezier = "smooth", style = "slide bottom" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "quick", style = "slide top" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3, bezier = "quick" })

-- WORKSPACES
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "smooth", style = "slidefade 20%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "smooth", style = "slidefadevert 5%" })

-- LAYERS
hl.animation({ leaf = "layers", enabled = true, speed = 3, bezier = "quick", style = "fade" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 3, bezier = "quick", style = "popin 95%" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 3, bezier = "quick", style = "popin 95%" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 3, bezier = "linearish" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 3, bezier = "linearish" })

-- FADE
hl.animation({ leaf = "fade", enabled = true, speed = 4, bezier = "smooth" })
-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
  dwindle = {
    preserve_split = true, -- You probably want this
  },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
  master = {
    new_status = "master",
  },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
hl.config({
  scrolling = {
    fullscreen_on_one_column = true,
  },
})

-- Wi-Fi / Bluetooth / Áudio / btop abertos pelo script `tui`: flutuantes e centralizados.
hl.window_rule({
  name = "tui-flutuante",
  match = { class = "^tui-.*$" },
  float = true,
  center = true,
  size = { 900, 600 },
})

-- Abas dos grupos (SUPER+G): visual do Omarchy, com as cores do wallpaper.
hl.config({
  group = {
    col = {
      border_active = { colors = { c.active_border, c.active_border_2 }, angle = 45 },
      border_inactive = c.inactive_border,
    },

    groupbar = {
      font_size = 12,
      font_family = "JetBrainsMono Nerd Font",
      font_weight_active = "ultraheavy",
      font_weight_inactive = "normal",
      indicator_height = 1,
      indicator_gap = 5,
      height = 22,
      gaps_in = 5,
      gaps_out = 0,
      text_color = c.tab_text,
      text_color_inactive = c.tab_text_inactive,
      col = {
        active = c.tab_active,
        inactive = c.tab_inactive,
      },
      gradients = true,
      gradient_rounding = 0,
      gradient_round_only_edges = false,
    },
  },
})

----------------
----  MISC  ----
----------------

hl.config({
  misc = {
    force_default_wallpaper = -1,  -- Set to 0 or 1 to disable the anime mascot wallpapers
    disable_hyprland_logo = false, -- If true disables the random hyprland logo / anime girl background. :(
  },
})


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
  -- Ignore maximize requests from all apps. You'll probably like this.
  name = "suppress-maximize-events",
  match = { class = ".*" },

  suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
  -- Fix some dragging issues with XWayland
  name = "fix-xwayland-drags",
  match = {
    class = "^$",
    title = "^$",
    xwayland = true,
    float = true,
    fullscreen = false,
    pin = false,
  },

  no_focus = true,
})

-- Waybar translúcida: desfoca o wallpaper atrás da barra.
hl.layer_rule({
  name = "waybar-blur",
  match = { namespace = "^waybar$" },
  blur = true,
  ignore_alpha = 0.1,
})

-- rofi (lançador e menus) translúcido, com o mesmo desfoque.
hl.layer_rule({
  name = "rofi-blur",
  match = { namespace = "^rofi$" },
  blur = true,
  ignore_alpha = 0.1,
})

-- Painel do swaync translúcido: desfoca o wallpaper atrás dele.
hl.layer_rule({
  name = "swaync-blur",
  match = { namespace = "^swaync-control-center$" },
  blur = true,
  ignore_alpha = 0.1,
})

-- slurp: sem fade-out, o overlay some na hora e não entra na captura do grim.
hl.layer_rule({
  name = "selecao-sem-animacao",
  match = { namespace = "^selection$" },
  no_anim = true,
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Hyprland-run windowrule
hl.window_rule({
  name = "move-hyprland-run",
  match = { class = "hyprland-run" },

  move = "20 monitor_h-120",
  float = true,
})
