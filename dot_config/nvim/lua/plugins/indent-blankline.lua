---@type LazySpec
return {
  "lukas-reineke/indent-blankline.nvim",
  opts = {
    scope = {
      highlight = { "IblScopeCustom" },
      show_start = true,
    },
  },
  config = function(_, opts)
    vim.api.nvim_set_hl(0, "IblScopeCustom", { fg = "#fab387", bold = true })
    require("ibl").setup(opts)
  end,
}
