-- Customize None-ls sources
--
-- 優先順位:
--   1. プロジェクトに biome.json/biome.jsonc/rome.json があれば Biome
--   2. 無ければ、prettier の設定ファイル (.prettierrc 等) がある場合だけ prettierd
--   3. どちらも無いプロジェクトでは整形しない
-- JSX 属性はダブル・JS 文字列はシングルにしたいので、クォートの正規化は
-- prettier に任せる（プロジェクト側の .prettierrc の singleQuote /
-- jsxSingleQuote が効く）。
--
-- mason-null-ls.nvim は handlers = {} (truthy) だと、インストール済みの mason
-- パッケージ名から null-ls ソース名を機械的に引いて *無条件で* 登録してしまう
-- (lua/mason-null-ls/automatic_setup.lua)。prettierd は mason 経由で
-- 入れているので、自動登録に任せると条件を無視して常に動いてしまう。
-- 既定ハンドラを no-op にして、ここでの条件付き登録だけを有効にする。

local prettier_configs = {
  ".prettierrc",
  ".prettierrc.json",
  ".prettierrc.yml",
  ".prettierrc.yaml",
  ".prettierrc.js",
  ".prettierrc.cjs",
  ".prettierrc.mjs",
  ".prettierrc.toml",
  "prettier.config.js",
  "prettier.config.cjs",
  "prettier.config.mjs",
}

---@type LazySpec
return {
  {
    "nvimtools/none-ls.nvim",
    -- biome は mason 経由でのインストールが社内ネットワークの事情で失敗するため
    -- (理由は mason.lua の ensure_installed コメントを参照)、
    -- `npm install -g @biomejs/biome` で直接導入している。
    --
    -- Windows では名前 (command="biome") での PATH 解決に 2 つの罠があったため、
    -- `mise which biome` で得た絶対パスを直接 command に指定して回避する:
    --   1. mise の node ディレクトリには拡張子なしの POSIX シェルスクリプト版
    --      "biome" (shebang 付き) と Windows 用の "biome.cmd" が同居しており、
    --      Neovim の実行ファイル解決がシェルスクリプト版を優先することがある。
    --      Windows はシェバンを解釈できないため実質何も実行されず、しかも
    --      null-ls は既定で stderr を無視する (formatter_factory.lua の
    --      ignore_stderr=true) ので、エラーも出ないまま無整形で終わる。
    --   2. PATH 上に別の "biome.cmd" (mason の壊れた残骸など) があると
    --      そちらが先に解決されてしまうことがある。
    -- macOS / Linux では既定の "biome" のままでよい。
    opts = function(_, opts)
      local null_ls = require "null-ls"

      local function has_biome_config(utils)
        return utils.root_has_file { "biome.json", "biome.jsonc", "rome.json" }
      end

      local biome_cmd = nil
      if vim.fn.has "win32" == 1 then
        biome_cmd = "biome.cmd"
        if vim.fn.executable "mise" == 1 then
          local resolved = vim.trim(vim.fn.system { "mise", "which", "biome" })
          if vim.v.shell_error == 0 and resolved ~= "" then biome_cmd = resolved .. ".cmd" end
        end
      end

      opts.sources = require("astrocore").list_insert_unique(opts.sources, {
        null_ls.builtins.formatting.biome.with {
          condition = has_biome_config,
          command = biome_cmd,
        },
        -- biome.json がある場合は biome に任せ、prettierd は動かさない
        -- (同じファイルに両方かけると整形結果がぶつかる)
        null_ls.builtins.formatting.prettierd.with {
          condition = function(utils)
            return not has_biome_config(utils) and utils.root_has_file(prettier_configs)
          end,
        },
      })
    end,
  },
  {
    -- prettierd は mason 経由で入れているので、mason-null-ls の自動検出に
    -- 任せると無条件で登録されてしまう。既定ハンドラを no-op にして、
    -- 上の条件付き登録だけを有効にする。biome は mason 経由で入れていない
    -- (= mason-null-ls の自動検出に出てこない) ので、ここでの override は不要。
    "jay-babu/mason-null-ls.nvim",
    opts = { handlers = { prettierd = function() end } },
  },
}
