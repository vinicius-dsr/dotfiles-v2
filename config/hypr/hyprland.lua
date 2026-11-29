-- Hyprland (Arch puro). Base visual: most-racist-rice-V2 (Zeibytes).
-- Atalhos e workspaces por monitor: portados do Omarchy.
-- https://wiki.hypr.land/Configuring/Start/

-- Permite require("hypr.xxx") a partir de ~/.config e recarrega os módulos
-- a cada `hyprctl reload` (o Lua do Hyprland mantém o estado entre reloads).
local home = os.getenv("HOME")
for module in pairs(package.loaded) do
  if module == "hypr" or module:sub(1, 5) == "hypr." then
    package.loaded[module] = nil
  end
end
if not package.path:find(home .. "/.config/?.lua", 1, true) then
  package.path = home .. "/.config/?.lua;" .. package.path
end

require("hypr.envs")
require("hypr.monitors")
require("hypr.workspaces")
require("hypr.input")
require("hypr.looknfeel")
require("hypr.bindings")
require("hypr.autostart")

-- Coloque ajustes pessoais extras em hypr/local.lua (não versionado).
local f = io.open(home .. "/.config/hypr/local.lua")
if f then
  f:close()
  require("hypr.local")
end
