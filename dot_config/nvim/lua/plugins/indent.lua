-- AstroNvim v6 ではインデントガイドが indent-blankline から snacks.indent に
-- 置き換わった。indent-blankline を足すとガイドが二重に描かれるので、
-- 旧 indent-blankline.lua の scope 強調 (オレンジ太字 + 開始行の下線) を snacks 側で再現する。

---@type LazySpec
return {
  "folke/snacks.nvim",
  opts = function(_, opts)
    -- colorscheme 変更でハイライトが消えないよう ColorScheme でも定義し直す
    local function set_hl() vim.api.nvim_set_hl(0, "IndentScopeCustom", { fg = "#fab387", bold = true }) end
    set_hl()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("indent_scope_custom_hl", { clear = true }),
      callback = set_hl,
    })

    opts.indent = opts.indent or {}
    opts.indent.scope = vim.tbl_deep_extend("force", opts.indent.scope or {}, {
      hl = "IndentScopeCustom",
      underline = true, -- indent-blankline の show_start 相当
    })
    return opts
  end,
}
