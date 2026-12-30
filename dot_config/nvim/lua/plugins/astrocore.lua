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
      large_buf = { size = 1024 * 256, lines = 10000, notify = false }, -- set global limits for large files for disabling features like treesitter
      autopairs = true, -- enable autopairs at start
      cmp = true, -- enable completion at start
      diagnostics_mode = 3, -- diagnostic mode on start (0 = off, 1 = no signs/virtual text, 2 = no virtual text, 3 = on)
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
        -- マウスの戻る/進むボタンでジャンプリストを移動 (VSCode の Go Back / Go Forward)
        ["<X1Mouse>"] = { "<C-o>", desc = "Jump back" },
        ["<X2Mouse>"] = { "<C-i>", desc = "Jump forward" },
      },
      v = {
        ["<D-/>"] = { "gc", desc = "Toggle comment", remap = true },
        ["<D-c>"] = { '"+y', desc = "Copy selection to system clipboard" },
        ["<D-V>"] = { '"+p', desc = "Paste from system clipboard" },
        ["<A-Up>"] = { ":m '<-2<CR>gv=gv", desc = "Move selection up" },
        ["<A-Down>"] = { ":m '>+1<CR>gv=gv", desc = "Move selection down" },
        ["<S-A-Down>"] = { "ygv<Esc>p", desc = "Duplicate selection down" },
      },
      i = {
        ["<D-z>"] = { "<C-o>u", desc = "Undo" },
        ["<D-V>"] = { "<C-r>+", desc = "Paste from system clipboard" },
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
