-- Keep only your personal keybinding overrides here. Add new bindings with
-- o.bind or replace defaults with o.rebind.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Change an existing binding. o.rebind takes the same arguments as o.bind.
-- This example replaces the default file manager with Flea.
-- o.rebind("SUPER + SHIFT + F", "File manager", { launch = "flea" })

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, { panel = "omarchy.emojis" })
-- >>> a-b.other-monitor-workspaces >>>
-- Other Monitor Workspaces plugin: settings are explained in its README.md; remove this block with its ./teardown.
do
	local path = os.getenv("HOME") .. "/.config/omarchy/plugins/a-b.other-monitor-workspaces/hypr/other-monitor-workspaces.lua"
	local file = io.open(path)
	if file then
		file:close()
		dofile(path).setup({
			selectors = { "+1" },
			keep_focus = true,
			mods = "SUPER + CTRL + SHIFT",
		})
	end
end

-- Option 1: Dedicated hotkey (e.g. SUPER + B)
o.bind("SUPER + B", "Omarchy Bitwarden", "omarchy-shell shell toggle icyleaf.bitwarden")

-- Option 2: Replace Omarchy default password shortcut (1Password)
-- hl.unbind("SUPER + SHIFT + SLASH")
-- o.bind("SUPER + SHIFT + SLASH", "Omarchy Bitwarden", "omarchy-shell shell toggle icyleaf.bitwarden")

o.window({ class = "org.quickshell", title = "^Bitwarden$" }, {
  float = true,
  center = true,
  size = { 1152, 768 }
})
-- <<< a-b.other-monitor-workspaces <<<
