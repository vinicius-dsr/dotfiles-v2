-- Tema do Neovim a partir das cores geradas pelo matugen (wallpaper).
-- O arquivo `config/palette.lua` é gerado pelo script `wallpaper`; se ele não existir
-- (clone novo que ainda não rodou o install.sh), o LazyVim segue com o colorscheme padrão.
local M = {}

function M.palette()
  local ok, palette = pcall(require, "config.palette")
  if ok and type(palette) == "table" then
    return palette
  end
end

function M.has_palette()
  return M.palette() ~= nil
end

-- Traduz os papéis do Material (matugen) para a paleta do Catppuccin.
function M.opts()
  local p = M.palette()
  if not p then
    return {}
  end

  local light = p.mode == "light"
  local colors = {
    -- Texto e tons de apoio
    text = p.on_surface,
    subtext1 = p.on_surface,
    subtext0 = p.on_surface_variant,
    overlay2 = p.on_surface_variant,
    overlay1 = p.outline,
    overlay0 = p.outline_variant,

    -- Destaques
    rosewater = p.primary_fixed,
    flamingo = p.primary_fixed_dim,
    pink = p.tertiary_fixed,
    mauve = p.primary,
    red = p.error,
    maroon = p.on_error_container,
    peach = p.tertiary_fixed_dim,
    yellow = p.secondary_fixed_dim,
    green = p.secondary,
    teal = p.secondary_fixed,
    sky = p.secondary_fixed_dim,
    sapphire = p.primary_fixed_dim,
    blue = p.primary,
    lavender = p.primary_fixed,
  }

  -- No escuro as superfícies clareiam conforme sobem; no claro, escurecem.
  colors.base = p.surface
  if light then
    colors.mantle = p.surface_container_high
    colors.crust = p.surface_container_highest
    colors.surface0 = p.surface_container_low
    colors.surface1 = p.surface_container
    colors.surface2 = p.surface_container_high
  else
    colors.mantle = p.background
    colors.crust = p.surface_container_lowest
    colors.surface0 = p.surface_container_low
    colors.surface1 = p.surface_container
    colors.surface2 = p.surface_container_high
  end

  return {
    flavour = light and "latte" or "mocha",
    color_overrides = { all = colors },
  }
end

-- Aplica a paleta atual (usado no startup e ao voltar o foco no Neovim).
function M.apply()
  if not M.has_palette() then
    return
  end
  local opts = M.opts()
  vim.o.background = opts.flavour == "latte" and "light" or "dark"
  require("catppuccin").setup(opts)
  vim.cmd.colorscheme("catppuccin")
end

return M
