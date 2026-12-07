---@type LazySpec
return {
  {
    -- AstroNvim v6 から nvim-treesitter は main ブランチ (書き直し版) になった。
    -- 旧 master は $CC を直接 make/gcc 相当のコンパイラに向けるだけで足りたが、
    -- main は tree-sitter CLI (mason 経由で導入。lua/plugins/mason.lua を参照)
    -- に `tree-sitter build` を呼ばせる方式に変わり、これが $CC に対して
    -- 2 つの問題を起こす。
    --
    -- (1) $CC がバッチファイル (.cmd) だと、
    --       tree-sitter.exe -> cmd.exe -> foo.cmd -> cmd.exe -> zig.exe
    --     と cmd.exe が二重に挟まり、Windows の匿名パイプ絡みでハングして
    --     孤児プロセスが残る (mise の shim が起こすのと同じ問題)。
    --     bin/cc_shim.exe は _spawnv で zig.exe を直接子プロセスに起動する
    --     ネイティブバイナリなので、cmd.exe を一切経由しない。
    --
    -- (2) tree-sitter CLI は Rust/LLVM 形式のターゲット triple
    --     (--target=x86_64-pc-windows-msvc) を渡してくるが、zig は vendor を
    --     持たない arch-os-abi 形式を要求する上、msvc ABI は未インストールの
    --     Windows SDK を要求する。cc_shim.exe 内で vendor を落として gnu ABI
    --     (zig 同梱の mingw-w64) に付け替え、シンボルが確実にエクスポートされる
    --     よう --export-all-symbols も足している。詳細は bin/cc_shim.c 参照。
    "nvim-treesitter/nvim-treesitter",
    init = function()
      -- mason の shim ディレクトリを PATH に通しておかないと `tree-sitter` が見つからない
      local mason_bin = vim.fs.normalize(vim.fn.stdpath "data" .. "/mason/bin")
      if vim.fn.isdirectory(mason_bin) == 1 and not vim.env.PATH:find(mason_bin, 1, true) then
        local sep = vim.fn.has "win32" == 1 and ";" or ":"
        vim.env.PATH = mason_bin .. sep .. vim.env.PATH
      end

      -- 以下は Windows 専用 (bin/ も .chezmoiignore で Windows にだけ配置する)。
      -- macOS は既定の cc でビルドできる。zig 0.15 は macOS で libc をリンクできず
      -- パーサーのビルドに失敗する (undefined symbol: _calloc 等) ので使わないこと。
      if vim.fn.has "win32" == 0 then return end
      local zig = vim.fn.glob(vim.fn.expand "~/AppData/Local/mise/installs/zig/*/zig.exe", false, true)[1]
      local shim = vim.fs.normalize(vim.fn.stdpath "config" .. "/bin/cc_shim.exe")
      if zig and vim.fn.executable(zig) == 1 and vim.fn.filereadable(shim) == 1 then
        vim.env.CC_SHIM_ZIG_EXE = zig
        vim.env.CC = shim
      end
    end,
  },
  {
    -- v6 ではパーサの指定がプラグインの opts から astrocore の `treesitter` へ移った。
    -- `opts_extend` が効くので、AstroNvim 既定 (bash c lua markdown markdown_inline
    -- python query vim vimdoc) には追記される。重複させないこと。
    "AstroNvim/astrocore",
    ---@type AstroCoreOpts
    opts = {
      treesitter = {
        ensure_installed = {
          "go",
          "c_sharp",
          "typescript",
          "javascript",
          "tsx",
          "rust",
        },
      },
    },
  },
}
