-- Customize Mason plugins
--
-- AstroNvim v6 以降の変更点:
--   * mason / mason-lspconfig の GitHub org が williamboman → mason-org へ移動
--   * mason-tool-installer があると、AstroNvim は mason-lspconfig / mason-null-ls /
--     mason-nvim-dap の `ensure_installed` を nil にして無視する
--     (astronvim/plugins/configs/mason-*.lua)。そのため LSP・フォーマッタ・デバッガは
--     すべて mason-tool-installer の `ensure_installed` に Mason のパッケージ名で書く。
--
-- 実行環境（node / dotnet / cargo / python）がある場合だけ、対応するツールを自動インストールする。
-- 無い環境では起動時のインストール失敗を避けるためスキップする。

local function has(bin) return vim.fn.executable(bin) == 1 end

local function collect(items)
  local out = {}
  for _, item in ipairs(items) do
    if item.cond then table.insert(out, item.name) end
  end
  return out
end

---@type LazySpec
return {
  {
    "mason-org/mason.nvim",
    -- mason は Windows では npm を "npm.cmd" という名前で探す
    -- (mason-core/spawn.lua:14 で決め打ち) が、mise の shim は npm と
    -- npm.exe しか生成しないため "npm.cmd is not executable" で失敗する。
    -- mise が解決した node 本体のディレクトリ (npm.cmd / npx.cmd / node.exe が
    -- 揃っている) を PATH の先頭に足して解決する。shim も経由しなくなる。
    init = function()
      if vim.fn.has "win32" == 0 then return end
      if has "npm.cmd" then return end
      if not has "mise" then return end
      local npm = vim.trim(vim.fn.system { "mise", "which", "npm" })
      if vim.v.shell_error ~= 0 or npm == "" then return end
      vim.env.PATH = vim.fn.fnamemodify(npm, ":h") .. ";" .. vim.env.PATH
    end,
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    opts = {
      ensure_installed = collect {
        -- LSP
        { name = "lua-language-server", cond = true },
        { name = "omnisharp", cond = has "dotnet" },
        { name = "typescript-language-server", cond = has "node" },
        { name = "emmet-language-server", cond = has "node" },
        { name = "rust-analyzer", cond = has "cargo" },
        -- フォーマッタ
        { name = "stylua", cond = true },
        -- JS/TS/CSS/JSON/YAML/Markdown を保存時に整形する (none-ls.lua を参照)。
        -- biome は mason 経由だと入らない: パッケージ本体 (npm install) は
        -- 成功するが、付随する VSCode 向け LSP 設定スキーマを
        -- raw.githubusercontent.com から取得する任意のステップで毎回失敗し
        -- (社内ネットワークからその host に到達できない様子)、全体が
        -- インストール失敗扱いになる。フォーマットには不要なステップなので、
        -- `npm install -g @biomejs/biome` で直接入れ、none-ls.lua 側で
        -- そのパスを解決している。
        { name = "prettierd", cond = has "node" },
        -- デバッガ
        { name = "debugpy", cond = has "python3" or has "python" },
        -- nvim-treesitter main ブランチはパーサのビルドに tree-sitter CLI を使う
        { name = "tree-sitter-cli", cond = true },
      },
    },
  },
}
