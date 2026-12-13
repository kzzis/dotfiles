-- if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- AstroCore provides a central place to modify mappings, vim options, autocommands, and more!
-- Configuration documentation can be found with `:h astrocore`
-- NOTE: We highly recommend setting up the Lua Language Server (`:LspInstall lua_ls`)
--       as this provides autocomplete and documentation while editing

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    -- Configure core features of AstroNvim
    features = {
      -- v6 で large_buf は line_length が増え、`enabled` に関数を取れるようになった
      large_buf = { size = 1024 * 256, lines = 10000, line_length = 1000, notify = false },
      autopairs = true, -- enable autopairs at start
      cmp = true, -- enable completion at start
      diagnostics = true, -- v6 で `diagnostics_mode` (0-3) から真偽値へ変わった
      highlighturl = true, -- highlight URLs at start
      notifications = true, -- enable notifications at start
    },
    -- Diagnostics configuration (for vim.diagnostics.config({...})) when diagnostics are on
    diagnostics = {
      virtual_text = true,
      underline = true,
    },
    -- vim options can be configured here
    options = {
      opt = { -- vim.opt.<key>
        relativenumber = false, -- sets vim.opt.relativenumber
        number = true, -- sets vim.opt.number
        spell = false, -- sets vim.opt.spell
        signcolumn = "yes", -- sets vim.opt.signcolumn to yes
        wrap = false, -- sets vim.opt.wrap
      },
      g = { -- vim.g.<key>
        -- configure global vim variables (vim.g)
        -- NOTE: `mapleader` and `maplocalleader` must be set in the AstroNvim opts or before `lazy.setup`
        -- This can be found in the `lua/lazy_setup.lua` file
      },
    },
    -- Mappings can be configured through AstroCore as well.
    -- NOTE: keycodes follow the casing in the vimdocs. For example, `<Leader>` must be capitalized
    mappings = {
      n = {
        ["<Leader>e"] = { function() require("oil").open() end, desc = "Open oil" },
        ["<Leader>E"] = { "<Cmd>Neotree toggle<CR>", desc = "Toggle Explorer" },
        ["]b"] = { function() require("astrocore.buffer").nav(vim.v.count1) end, desc = "Next buffer" },
        ["[b"] = { function() require("astrocore.buffer").nav(-vim.v.count1) end, desc = "Previous buffer" },
        ["<Leader>bd"] = {
          function()
            require("astroui.status.heirline").buffer_picker(
              function(bufnr) require("astrocore.buffer").close(bufnr) end
            )
          end,
          desc = "Close buffer from tabline",
        },
        ["<D-/>"] = { "gcc", desc = "Toggle comment", remap = true },
        -- Cmd 系: Ghostty が kitty keyboard protocol で <D-...> を渡してくれる前提
        ["<D-c>"] = { '"+yy', desc = "Copy line to system clipboard" },
        ["<D-z>"] = { "u", desc = "Undo" },
        ["<D-V>"] = { '"+p', desc = "Paste from system clipboard" }, -- <D-S-v> は nvim 内で <D-V> に正規化される
        ["dd"] = { '"_dd', desc = "Delete line (no yank)" },
        ["x"] = { '"_x', desc = "Delete char (no yank)" },
        ["<Leader>D"] = { "<Cmd>%d _<CR>", desc = "Delete all lines (no yank)" },
        ["<A-Up>"] = { ":m-2<CR>==", desc = "Move line up" },
        ["<A-Down>"] = { ":m+1<CR>==", desc = "Move line down" },
        ["<S-A-Down>"] = { "yyp", desc = "Duplicate line down" },
        -- 未設定の <C-z> はターミナル版 Neovim では suspend (バックグラウンドへ) に
        -- 割り当てられている。Windows のエディタ的な undo/redo に寄せる。
        -- <C-y> は本来「1行上にスクロール」だが、redo の対として上書きする。
        ["<C-z>"] = { "u", desc = "Undo" },
        ["<C-y>"] = { "<C-r>", desc = "Redo" },
      },
      i = {
        -- <C-o> で1コマンドだけノーマルモードに入って undo/redo し、そのまま
        -- インサートモードへ戻る (カーソル位置も維持される)
        ["<C-z>"] = { "<C-o>u", desc = "Undo (stay in insert mode)" },
        ["<C-y>"] = { "<C-o><C-r>", desc = "Redo (stay in insert mode)" },
        ["<D-z>"] = { "<C-o>u", desc = "Undo" },
        ["<D-V>"] = { "<C-r>+", desc = "Paste from system clipboard" },
      },
      v = {
        ["<D-/>"] = { "gc", desc = "Toggle comment", remap = true },
        ["<D-c>"] = { '"+y', desc = "Copy selection to system clipboard" },
        ["<D-V>"] = { '"+p', desc = "Paste from system clipboard" },
        ["<A-Up>"] = { ":m '<-2<CR>gv=gv", desc = "Move selection up" },
        ["<A-Down>"] = { ":m '>+1<CR>gv=gv", desc = "Move selection down" },
        ["<S-A-Down>"] = { "ygv<Esc>p", desc = "Duplicate selection down" },
        -- Visual モードの素の `u`/`<C-r>` は undo/redo ではなく「選択範囲を
        -- 小文字化/大文字化」なので、先に選択解除 (<Esc>) してから undo/redo する
        ["<C-z>"] = { "<Esc>u", desc = "Undo" },
        ["<C-y>"] = { "<Esc><C-r>", desc = "Redo" },
      },
      t = {
        ["<Esc><Esc>"] = {
          function()
            -- only close if the current terminal window is floating, so a normal
            -- Esc still reaches interactive programs (fzf, nested nvim, etc.)
            if vim.api.nvim_win_get_config(0).zindex then vim.cmd.close() end
          end,
          desc = "Close floating terminal",
        },
      },
    },
  },
}
