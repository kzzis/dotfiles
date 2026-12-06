---@type LazySpec
return {
  "nvim-treesitter/nvim-treesitter",
  opts = function(_, opts)
    -- cc 系を優先し、zig は C コンパイラが無い環境向けのフォールバック。
    -- NOTE: macOS では zig 0.15 が libc をリンクできずパーサーのビルドに失敗する
    -- (undefined symbol: _calloc, __DefaultRuneLocale など)。zig を先頭にしないこと。
    require("nvim-treesitter.install").compilers = { "cc", "gcc", "clang", "zig" }

    opts.ensure_installed = require("astrocore").list_insert_unique(opts.ensure_installed, {
      "lua",
      "vim",
      "go",
      "c_sharp",
      "typescript",
      "javascript",
      "tsx",
      "markdown",
      "markdown_inline",
      "rust",
    })
  end,
}
