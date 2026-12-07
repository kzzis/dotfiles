-- AstroNvim v6 で nvim-cmp は blink.cmp に置き換わった。
-- 旧 cmp.lua にあった <Tab> の挙動と lspkind の絵文字アイコンをここへ移植している。

-- 補完メニューの kind アイコン。v6 の既定は mini.icons の Nerd Font アイコンなので、
-- draw コンポーネントごと差し替えないと上書きされる (下の kind_icon を参照)。
local kind_icons = {
  Text = "📝",
  Method = "🔧",
  Function = "⚡",
  Constructor = "🏗",
  Field = "🌱",
  Variable = "💡",
  Class = "🏛",
  Interface = "🔌",
  Module = "📦",
  Property = "🔑",
  Unit = "📏",
  Value = "🎯",
  Enum = "🎲",
  Keyword = "🔑",
  Snippet = "✂",
  Color = "🎨",
  File = "📄",
  Reference = "🔗",
  Folder = "📁",
  EnumMember = "🔢",
  Constant = "⚓",
  Struct = "🏗",
  Event = "🎉",
  Operator = "➕",
  TypeParameter = "📌",
}

-- <Tab> がカーソル直後に来たとき、これらの文字は「飛び越える」対象にする
local closers = { "'", '"', ")", "]", "}", ">" }

---@type LazySpec
return {
  "saghen/blink.cmp",
  opts = function(_, opts)
    opts.appearance = opts.appearance or {}
    opts.appearance.kind_icons = kind_icons

    opts.completion.menu.draw.components.kind_icon = {
      text = function(ctx) return (kind_icons[ctx.kind] or ctx.kind_icon) .. ctx.icon_gap end,
      highlight = function(ctx) return ctx.kind_hl end,
    }

    -- 旧 nvim-cmp では cmp.confirm { select = true } 相当。
    -- blink はリストを順に試し、true を返した時点で止まる。
    opts.keymap["<Tab>"] = {
      "select_and_accept",
      "snippet_forward",
      function()
        local row, col = unpack(vim.api.nvim_win_get_cursor(0))
        local next_char = vim.api.nvim_get_current_line():sub(col + 1, col + 1)
        if vim.tbl_contains(closers, next_char) then
          vim.api.nvim_win_set_cursor(0, { row, col + 1 })
          return true
        end
      end,
      "fallback",
    }

    opts.keymap["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" }

    return opts
  end,
}
