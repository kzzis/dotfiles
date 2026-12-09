-- AstroNvim v6 以降の補完は nvim-cmp ではなく blink.cmp。
-- 旧 cmp.lua にあった <Tab> の挙動と lspkind の絵文字アイコンをここへ移植している。
-- <Tab>: 補完メニューが出ていれば確定（未選択なら先頭）、スニペット中なら次の位置へ、
--        どちらでもなければ閉じ括弧/引用符を飛び越す。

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
local closers = { ["'"] = true, ['"'] = true, [")"] = true, ["]"] = true, ["}"] = true, [">"] = true }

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

    -- blink はリストを順に試し、true を返した時点で止まる。
    opts.keymap["<Tab>"] = {
      "select_and_accept",
      "snippet_forward",
      function()
        local row, col = unpack(vim.api.nvim_win_get_cursor(0))
        local next_char = vim.api.nvim_get_current_line():sub(col + 1, col + 1)
        if closers[next_char] then
          -- キーマップ実行中はカーソルを直接動かせないため、次のループで動かす
          vim.schedule(function() vim.api.nvim_win_set_cursor(0, { row, col + 1 }) end)
          return true
        end
      end,
      "fallback",
    }

    opts.keymap["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" }

    return opts
  end,
}
