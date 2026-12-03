-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Recarrega o tema quando o wallpaper (e a paleta do matugen) muda.
local palette_file = vim.fn.stdpath("config") .. "/lua/config/palette.lua"
local palette_mtime = vim.fn.getftime(palette_file)

vim.api.nvim_create_autocmd("FocusGained", {
  group = vim.api.nvim_create_augroup("wallpaper_theme", { clear = true }),
  callback = function()
    local mtime = vim.fn.getftime(palette_file)
    if mtime == palette_mtime then
      return
    end
    palette_mtime = mtime
    if mtime == -1 then
      return
    end
    package.loaded["config.palette"] = nil
    require("config.theme").apply()
  end,
})
