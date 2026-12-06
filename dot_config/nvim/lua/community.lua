---@type LazySpec
return {
  "AstroNvim/astrocommunity",
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = {
      flavour = "mocha",
      transparent_background = true,
      integrations = {
        -- AstroNvim の alpha は Dashboard* ハイライトを使う。catppuccin の
        -- auto_integrations は alpha-nvim 用の Alpha* しか有効にしないため明示する。
        dashboard = true,
      },
    },
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd("colorscheme catppuccin")
    end,
  },
}
