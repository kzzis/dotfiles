-- AstroNvim v6 以降の補完は nvim-cmp ではなく blink.cmp。
-- <Tab>: 補完メニューが出ていれば確定（未選択なら先頭）、無ければ閉じ括弧/引用符を飛び越す。
local closers = { ["'"] = true, ['"'] = true, [")"] = true, ["]"] = true, ["}"] = true, [">"] = true }

---@type LazySpec
return {
  "saghen/blink.cmp",
  opts = {
    keymap = {
      ["<Tab>"] = {
        "select_and_accept",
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
      },
      ["<S-Tab>"] = { "select_prev", "fallback" },
    },
  },
}
