return {{
    "neovim/nvim-lspconfig",

    config = function()
        local lspconfig = require("lspconfig")
        lspconfig.jsonls.setup({})
        util = require("lspconfig/util")
        local configs = require("lspconfig.configs")

        if not configs.neocmake then
            configs.neocmake = {
                default_config = {
                    cmd = { "neocmakelsp", "--stdio" },
                    filetypes = { "cmake" },
                    root_dir = function(fname)
                        return util.find_git_ancestor(fname)
                    end,
                    single_file_support = true,
                    on_attach = on_attach,
                    init_options = {
                        format = {
                            enable = true
                        },
                        lint = {
                            enable = true
                        },
                        scan_cmake_in_package = false,
                        semantic_token = false,
                    }
                }
            }
            lspconfig.neocmake.setup({})
        end

        lspconfig.gopls.setup({
            cmd = { "gopls", "serve" },
            filetypes = { "go", "gomod" },
            root_dir = util.root_pattern("go.work", "go.mod", ".git"),
            settings = {
                gopls = {
                    analyses = {
                        unusedparams = true,
                        unreachable = true,
                        nilness = true,
                        shadow = true,
                    },
                    staticcheck = true,
                    gofumpt = true,
                    hints = {
                        assignVariableTypes = true,
                        compositeLiteralFields = true,
                        constantValues = true,
                        functionTypeParameters = true,
                    },
                },
            }
        })

        lspconfig.clangd.setup({
            cmd = {
                "clangd",
                "--query-driver=/usr/bin/g++",
                "--background-index",
                "--clang-tidy",
                "--std=c++20"
            },
        })

        lspconfig.pyright.setup({
         -- Optional: Add specific settings for Pyright
            settings = {
                python = {
                    analysis = {
                    typeCheckingMode = "basic",
                    -- Add other Pyright specific settings here
                    }
                }
            }
        })

        --Enable (broadcasting) snippet capability for completion
        local capabilities = vim.lsp.protocol.make_client_capabilities()
        capabilities.textDocument.completion.completionItem.snippetSupport = true

        -- Global mappings.
        -- See `:help vim.diagnostic.*` for documentation on any of the below functions
        vim.keymap.set("n", "<space>i", vim.diagnostic.open_float)
        vim.keymap.set("n", "[d", vim.diagnostic.goto_prev)
        vim.keymap.set("n", "]d", vim.diagnostic.goto_next)
        vim.keymap.set("n", "<space>q", vim.diagnostic.setloclist)

    -- Use LspAttach autocommand to only map the following keys
    -- after the language server attaches to the current buffer
    vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspConfig", {}),
        callback = function(ev)
            -- Enable completion triggered by <c-x><c-o>
            vim.bo[ev.buf].omnifunc = "v:lua.vim.lsp.omnifunc"

            -- Buffer local mappings.
            -- See `:help vim.lsp.*` for documentation on any of the below functions
            local opts = { buffer = ev.buf }
            vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
            vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
            vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
            vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
            vim.keymap.set("n", "<C-k>", vim.lsp.buf.signature_help, opts)
            vim.keymap.set("n", "<space>wa", vim.lsp.buf.add_workspace_folder, opts)
            vim.keymap.set("n", "<space>wr", vim.lsp.buf.remove_workspace_folder, opts)
            vim.keymap.set("n", "<space>wl", function()
                print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
            end, opts)
            vim.keymap.set("n", "<space>D", vim.lsp.buf.type_definition, opts)
            vim.keymap.set("n", "<space>rn", vim.lsp.buf.rename, opts)
            vim.keymap.set({ "n", "v" }, "<space>ca", vim.lsp.buf.code_action, opts)
            vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
            -- vim.keymap.set('n', '<space>f', function()
            --   vim.lsp.buf.format { async = true }
            -- end, opts)
        end,
    })

    vim.keymap.set('n', '<F4>', ':ClangdSwitchSourceHeader<CR>')
    vim.diagnostic.config({
        signs =  {
            text = {
                [vim.diagnostic.severity.ERROR] = " ",
                [vim.diagnostic.severity.WARN]  = " ",
                [vim.diagnostic.severity.INFO]  = " ",
                [vim.diagnostic.severity.HINT]  = "󰌵",
            },
        },
        virtual_text = false, virtual_improved = { current_line = "only" }, severity_sort = true })

    local _border = "double"

     vim.lsp.handlers["textDocument/hover"] = vim.lsp.with(vim.lsp.handlers.hover, {
        border = _border,
    })

    vim.lsp.handlers["textDocument/signatureHelp"] = vim.lsp.with(vim.lsp.handlers.signature_help, {
        border = _border,
    })

    vim.diagnostic.config({
        float = { border = _border },
    })

    end,
},
}
