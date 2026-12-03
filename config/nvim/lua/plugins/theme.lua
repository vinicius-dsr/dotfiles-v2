-- Colorscheme do Neovim acompanhando as cores do wallpaper (matugen).
return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = function()
      return require("config.theme").opts()
    end,
  },
  {
    "LazyVim/LazyVim",
    opts = function(_, opts)
      -- Sem paleta gerada (clone novo), mantém o colorscheme padrão do LazyVim.
      if require("config.theme").has_palette() then
        opts.colorscheme = function()
          require("config.theme").apply()
        end
      end
    end,
  },
}
