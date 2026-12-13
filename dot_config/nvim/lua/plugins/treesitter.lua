-- nvim-treesitter は main ブランチ（書き直し版）になり、ensure_installed は
-- astrocore の treesitter.ensure_installed で指定する。C コンパイラ順の指定
-- (旧 install.compilers) は無くなったので、パーサーのビルドは tree-sitter CLI と cc に任せる。
---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    treesitter = {
      ensure_installed = { "go", "c_sharp", "typescript", "javascript", "tsx", "rust" },
    },
  },
}
