-- AstroLSP allows you to customize the features in AstroNvim's LSP configuration engine
-- Configuration documentation can be found with `:h astrolsp`
-- NOTE: We highly recommend setting up the Lua Language Server (`:LspInstall lua_ls`)
--       as this provides autocomplete and documentation while editing
---@type LazySpec
return {
    "AstroNvim/astrolsp",
    ---@type AstroLSPOpts
    opts = {
        -- Configuration table of features provided by AstroLSP
        features = {
            codelens = true, -- enable/disable codelens refresh on start
            inlay_hints = false, -- enable/disable inlay hints on start
            semantic_tokens = true -- enable/disable semantic token highlighting
        },
        -- customize lsp formatting options
        formatting = {
            format_on_save = { enabled = true },
            -- ts_ls (tsserver) は null-ls/prettierd と一緒に有効だと
            -- 保存のたびに両方が順番にフォーマットし、後から走る ts_ls が
            -- 自前のインデント規則で prettierd の結果を上書きしてしまう
            -- (.prettierrc の tabWidth が無視される)。ts_ls のフォーマット機能だけ
            -- 止めて prettierd (none-ls.lua) に一本化する。ts_ls 自体の補完/定義
            -- ジャンプ等の機能は disabled の対象外なのでそのまま使える。
            disabled = { "ts_ls" },
            timeout_ms = 1000,
        },
        -- enable servers that you already have installed without mason
        servers = { "gopls" },
        -- customize language server configuration options passed to `lspconfig`
        ---@diagnostic disable: missing-fields
        config = {
            emmet_language_server = {
                filetypes = { "html", "css", "scss", "javascript", "javascriptreact", "typescript", "typescriptreact" },
            },
            ts_ls = {
                init_options = {
                    preferences = {
                        -- JSX 属性のクォート。tsserver では auto-import 等と共通の設定
                        quotePreference = "double",
                        jsxAttributeCompletionStyle = "auto",
                        includeCompletionsWithSnippetText = true,
                        includeCompletionsForImportStatements = true,
                    },
                },
            },
            omnisharp = {
                -- OmniSharp は global.json を見ず、見える中で最新の .NET SDK を選ぶ
                -- (RollForward の既定が latestMajor)。mise に新しい SDK を入れると
                -- net8 プロジェクトで System.Object 等が解決できなくなるため、
                -- プロジェクトの global.json から Sdk:Version / Sdk:RollForward を渡して固定する。
                -- v6 (vim.lsp.config) では旧 lspconfig の on_new_config が呼ばれないので、
                -- cmd を関数にして起動時に root_dir から global.json を探す。
                -- 既定の引数は nvim-lspconfig の lsp/omnisharp.lua と同じ。
                cmd = function(dispatchers, config)
                    local cmd = {
                        vim.fn.executable "OmniSharp" == 1 and "OmniSharp" or "omnisharp",
                        "-z",
                        "--hostPID",
                        tostring(vim.fn.getpid()),
                        "DotNet:enablePackageRestore=false",
                        "--encoding",
                        "utf-8",
                        "--languageserver",
                    }
                    local root = config and config.root_dir
                    local gj = root and vim.fs.find("global.json", { path = root, upward = true, type = "file" })[1]
                    if gj then
                        local ok, data = pcall(vim.json.decode, table.concat(vim.fn.readfile(gj), "\n"))
                        local sdk = ok and type(data) == "table" and data.sdk or nil
                        if sdk and sdk.version then
                            table.insert(cmd, "Sdk:Version=" .. sdk.version)
                            table.insert(cmd, "Sdk:RollForward=" .. (sdk.rollForward or "latestPatch"))
                        end
                    end
                    return vim.lsp.rpc.start(cmd, dispatchers, {
                        cwd = config and config.cmd_cwd or root,
                        env = config and config.cmd_env,
                    })
                end,
                enable_roslyn_analyzers = true,
                organize_imports_on_format = true,
                enable_import_completion = true,
            },
            gopls = {
                gofumpt = true, -- gofumpt でフォーマット
                staticcheck = true, -- 静的解析を有効化
                usePlaceholders = true, -- スニペット補完
                completeUnimported = true, -- インポートされていないものも補完対象に
                analyses = {
                    unusedparams = true, -- 未使用の引数警告
                    unusedwrite = true -- 未使用の変数書き込み警告
                }
            },
            rust_analyzer = {
                settings = {
                    ["rust-analyzer"] = {
                        check = {
                            command = "clippy" -- cargo check の代わりに clippy を使う
                        }
                    }
                }
            }
        },

        -- customize how language servers are attached
        handlers = {
            -- a function without a key is simply the default handler, functions take two parameters, the server name and the configured options table for that server
            -- function(server, opts) require("lspconfig")[server].setup(opts) end

            -- the key is the server that is being setup with `lspconfig`
            -- rust_analyzer = false, -- setting a handler to false will disable the set up of that language server
            -- pyright = function(_, opts) require("lspconfig").pyright.setup(opts) end -- or a custom handler function can be passed
        },
        -- Configure buffer local auto commands to add when attaching a language server
        autocmds = {
            -- first key is the `augroup` to add the auto commands to (:h augroup)
            lsp_codelens_refresh = {
                -- Optional condition to create/delete auto command group
                -- can either be a string of a client capability or a function of `fun(client, bufnr): boolean`
                -- condition will be resolved for each client on each execution and if it ever fails for all clients,
                -- the auto commands will be deleted for that buffer
                cond = "textDocument/codeLens",
                -- cond = function(client, bufnr) return client.name == "lua_ls" end,
                -- list of auto commands to set
                {
                    -- events to trigger
                    event = {"InsertLeave", "BufEnter"},
                    -- the rest of the autocmd options (:h nvim_create_autocmd)
                    desc = "Refresh codelens (buffer)",
                    callback = function(args)
                        if require("astrolsp").config.features.codelens then
                            vim.lsp.codelens.refresh {
                                bufnr = args.buf
                            }
                        end
                    end
                }
            }
        },
        -- mappings to be set up on attaching of a language server
        mappings = {
            n = {
                -- a `cond` key can provided as the string of a server capability to be required to attach, or a function with `client` and `bufnr` parameters from the `on_attach` that returns a boolean
                gD = {
                    function()
                        vim.lsp.buf.declaration()
                    end,
                    desc = "Declaration of current symbol",
                    cond = "textDocument/declaration"
                },
                ["<Leader>uY"] = {
                    function()
                        require("astrolsp.toggles").buffer_semantic_tokens()
                    end,
                    desc = "Toggle LSP semantic highlight (buffer)",
                    cond = function(client)
                        return client.supports_method "textDocument/semanticTokens/full" and vim.lsp.semantic_tokens ~=
                                   nil
                    end
                }
            }
        },
        -- A custom `on_attach` function to be run after the default `on_attach` function
        -- takes two parameters `client` and `bufnr`  (`:h lspconfig-setup`)
        on_attach = function(client, bufnr)
            -- this would disable semanticTokensProvider for all clients
            -- client.server_capabilities.semanticTokensProvider = nil
        end
    }
}
