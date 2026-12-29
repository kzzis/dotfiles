-- Customize Mason plugins
-- 実行環境（node / dotnet / cargo / go / python）がある場合だけ、対応するツールを自動インストールする。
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
    "mason-org/mason-lspconfig.nvim",
    opts = {
      ensure_installed = collect {
        { name = "lua_ls", cond = true },
        { name = "omnisharp", cond = has "dotnet" },
        { name = "ts_ls", cond = has "node" },
        { name = "emmet_language_server", cond = has "node" },
        { name = "rust_analyzer", cond = has "cargo" },
      },
    },
  },
  {
    "jay-babu/mason-null-ls.nvim",
    opts = {
      ensure_installed = collect {
        { name = "stylua", cond = true },
        { name = "prettierd", cond = has "node" },
      },
    },
  },
  {
    "jay-babu/mason-nvim-dap.nvim",
    opts = {
      ensure_installed = collect {
        { name = "python", cond = has "python3" },
        { name = "coreclr", cond = has "dotnet" }, -- netcoredbg
        { name = "delve", cond = has "go" },
      },
    },
  },
}
