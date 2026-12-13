---@type LazySpec
return {
  {
    "ray-x/lsp_signature.nvim",
    event = "BufRead",
    config = function() require("lsp_signature").setup({ hint_prefix = "💡 " }) end,
  },

  {
    "rcarriga/nvim-notify",
    opts = { background_colour = "#1e1e2e" },
  },

  {
    -- AstroNvim v6 以降のダッシュボードは alpha-nvim ではなく snacks.nvim
    "folke/snacks.nvim",
    dependencies = { "MaximilianLloyd/ascii.nvim", "MunifTanjim/nui.nvim" },
    keys = {
      -- 大きい図はインラインだと画面外になるので、カーソル位置の図をフロートで全体表示する
      { "<Leader>mp", function() Snacks.image.doc.hover() end, desc = "Mermaid/image preview (float)" },
      { "<Leader>m=", function() require("mermaid_hide").zoom(1.25) end, desc = "Mermaid/image bigger" },
      { "<Leader>m-", function() require("mermaid_hide").zoom(0.8) end, desc = "Mermaid/image smaller" },
    },
    init = function()
      -- ImageMagick 無しで snacks.image の identify 工程を通すための代替スクリプト置き場
      vim.env.PATH = vim.fn.stdpath("config") .. "/bin:" .. vim.env.PATH
      require("mermaid_hide").setup()
      -- shortcut: ioctl がピクセル寸法 0 を返す環境向けの固定セル 9x18。正しい値が取れるなら削除
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = function()
          local term = Snacks.image.terminal
          local orig = term.size
          term.size = function()
            local s = orig()
            if s.cell_width == 0 or s.cell_height == 0 then
              s = vim.tbl_extend("force", s, {
                cell_width = 9,
                cell_height = 18,
                width = s.columns * 9,
                height = s.rows * 18,
                scale = 1.125,
              })
            end
            return s
          end
        end,
      })
    end,
    opts = function(_, opts)
      local preset = opts.dashboard.preset
      preset.header = table.concat(require("ascii").art.text.neovim.default1, "\n")

      local get_icon = require("astroui").get_icon
      table.insert(preset.keys, { key = "e", action = "<Leader>e", icon = get_icon("FolderOpen", 0, true), desc = "Files (oil)  " })
      table.insert(preset.keys, { key = "E", action = "<Leader>E", icon = get_icon("FolderClosed", 0, true), desc = "Explorer (neo-tree)  " })
      -- Ghostty (kitty graphics protocol) で mermaid/画像をインライン表示。mermaid は mmdc が必要
      opts.image = vim.tbl_deep_extend("force", opts.image or {}, { enabled = true, convert = { notify = true }, doc = {
          enabled = true,
          inline = true,
          float = true,
          -- chart のソース非表示は mermaid_hide.lua が担当（snacks の conceal は切り替わるので使わない）
          conceal = function(_, type) return type == "math" end,
        },
      })
      -- 既定の -s {scale} だと粗いので固定で上げる（表示サイズは変わらず鮮明になる）
      opts.image.convert.mermaid = function()
        local theme = vim.o.background == "light" and "neutral" or "dark"
        return { "-i", "{src}", "-o", "{file}", "-b", "transparent", "-t", theme, "-s", "3" }
      end
      return opts
    end,
  },

  {
    "L3MON4D3/LuaSnip",
    config = function(plugin, opts)
      require "astronvim.plugins.configs.luasnip"(plugin, opts)
      require("luasnip").filetype_extend("javascript", { "javascriptreact" })
    end,
  },

  {
    "numToStr/Comment.nvim",
    config = function() require("Comment").setup() end,
  },

  {
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
    keys = {
      -- <leader>gd は gitsigns の diffthis が buffer-local で押さえているので避ける
      { "<leader>gD", "<cmd>CodeDiff<cr>", desc = "CodeDiff explorer (git status)" },
      { "<leader>gf", "<cmd>CodeDiff file HEAD<cr>", desc = "CodeDiff current file vs HEAD" },
      { "<leader>gv", "<cmd>CodeDiff history HEAD~20 %<cr>", desc = "CodeDiff history (current file)" },
      { "<leader>gv", ":CodeDiff history<cr>", mode = "v", desc = "CodeDiff history (selected lines)" },
      { "<leader>gV", "<cmd>CodeDiff history<cr>", desc = "CodeDiff history (repo)" },
      { "<leader>gvv", "<cmd>CodeDiff<cr>", desc = "CodeDiff working tree changes" },
    },
    config = function() require("codediff").setup() end,
  },

  {
    "echasnovski/mini.diff",
    version = false,
    event = "User AstroFile",
    keys = {
      {
        "<leader>go",
        function()
          local diff = require "mini.diff"
          -- git 管理外のファイルでは mini.diff がバッファを disable するため、
          -- toggle_overlay がエラーを投げる。素通しせずに理由を出す。
          if not diff.get_buf_data(0) then
            diff.enable(0)
            if not diff.get_buf_data(0) then
              vim.notify("mini.diff: このバッファには差分ソースがありません（git 管理外？）", vim.log.levels.WARN)
              return
            end
          end
          diff.toggle_overlay(0)
        end,
        desc = "Toggle mini.diff overlay",
      },
    },
    opts = {
      -- gitsigns が signcolumn を使うので、こちらは行番号側に着色して衝突を避ける
      view = { style = "number", priority = 10 },
      mappings = {
        apply = "", -- gitsigns の <leader>h* と競合させない
        reset = "",
        textobject = "gh",
        goto_first = "[H",
        goto_prev = "[h",
        goto_next = "]h",
        goto_last = "]H",
      },
    },
    config = function(_, opts) require("mini.diff").setup(opts) end,
  },

  {
    "kdheepak/lazygit.nvim",
    cmd = {
      "LazyGit",
      "LazyGitConfig",
      "LazyGitCurrentFile",
      "LazyGitFilter",
      "LazyGitFilterCurrentFile",
    },
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>gg", "<cmd>LazyGit<cr>", desc = "LazyGit" },
    },
  },

  {
    "onsails/lspkind.nvim",
    opts = {
      mode = "symbol_text",
      preset = "codicons",
      symbol_map = {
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
      },
    },
  },
}
