-- Wallpaper atual: gravado pelo script `wallpaper` em ~/.local/state/wallpaper/current.
local home = os.getenv("HOME") or ""
local function current_wallpaper()
  local f = io.open(home .. "/.local/state/wallpaper/current")
  local path = f and f:read("l")
  if f then f:close() end
  if path and path ~= "" then return path end
  return home .. "/.config/wallpaper/starwars.png"
end

hl.on("hyprland.start", function()
  -- Secret Service (chaveiro) para apps que guardam credenciais, ex.: ZapFast.
  hl.exec_cmd("dbus-update-activation-environment --systemd --all")
  hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
  hl.exec_cmd("waybar")
  hl.exec_cmd("swaybg -m fill -i '" .. current_wallpaper():gsub("'", "'\\''") .. "'")
  hl.exec_cmd("hypridle")
  hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
  hl.exec_cmd("wl-paste --type text --watch cliphist store")
  hl.exec_cmd("wl-paste --type image --watch cliphist store")
  hl.exec_cmd("swaync")
  -- Ícones dos apps com notificações pendentes na tela de bloqueio.
  hl.exec_cmd("notif-lock-icons")
  hl.exec_cmd("swayosd-server")
  hl.exec_cmd("bateria-baixa 10")
end)
