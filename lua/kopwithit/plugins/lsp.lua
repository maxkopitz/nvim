return {
    {
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {},
    },
    {
        "stevearc/conform.nvim",
        event = "BufWritePre",
        cmd = "ConformInfo",
        keys = {
            {
                "<leader>f",
                function() require("conform").format({ async = true, lsp_format = "fallback" }) end,
                mode = { "n", "x" },
                desc = "Format buffer",
            },
        },
        opts = {
            formatters_by_ft = {
                lua = { "stylua" },
                javascript = { "prettier" },
                javascriptreact = { "prettier" },
                typescript = { "prettier" },
                typescriptreact = { "prettier" },
                json = { "prettier" },
                css = { "prettier" },
                html = { "prettier" },
                markdown = { "prettier" },
                python = { "ruff_format" },
            },
            default_format_opts = { lsp_format = "fallback" },
        },
    },
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "mason-org/mason.nvim",
            "mason-org/mason-lspconfig.nvim",
            "WhoIsSethDaniel/mason-tool-installer.nvim",
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
            "hrsh7th/nvim-cmp",
            "L3MON4D3/LuaSnip",
            "saadparwaiz1/cmp_luasnip",
            "j-hui/fidget.nvim",
        },
        config = function()
            local cmp = require("cmp")

            require("fidget").setup({})
            require("mason").setup()
            require("mason-tool-installer").setup({
                ensure_installed = { "stylua", "prettier", "ruff", "tree-sitter-cli" },
            })

            vim.lsp.config("*", {
                capabilities = require("cmp_nvim_lsp").default_capabilities(),
            })
            vim.lsp.config("lua_ls", {
                settings = {
                    Lua = {
                        runtime = { version = "LuaJIT" },
                        workspace = { checkThirdParty = false },
                    },
                },
            })
            vim.lsp.config("tailwindcss", {
                filetypes = {
                    "html", "css", "scss", "javascript", "javascriptreact",
                    "typescript", "typescriptreact", "vue", "svelte", "heex",
                },
            })
            vim.lsp.config("zls", {
                settings = { zls = { enable_inlay_hints = true, enable_snippets = true, warn_style = true } },
            })
            vim.g.zig_fmt_parse_errors = 0
            vim.g.zig_fmt_autosave = 0

            -- mason-lspconfig enables installed servers automatically
            require("mason-lspconfig").setup({
                ensure_installed = { "lua_ls", "rust_analyzer", "vtsls", "tailwindcss", "pyright" },
            })
            if vim.fn.executable("zls") == 1 then
                vim.lsp.enable("zls")
            end

            local cmp_select = { behavior = cmp.SelectBehavior.Select }
            cmp.setup({
                snippet = {
                    expand = function(args) require("luasnip").lsp_expand(args.body) end,
                },
                mapping = cmp.mapping.preset.insert({
                    ["<C-p>"] = cmp.mapping.select_prev_item(cmp_select),
                    ["<C-n>"] = cmp.mapping.select_next_item(cmp_select),
                    ["<C-y>"] = cmp.mapping.confirm({ select = true }),
                    ["<C-Space>"] = cmp.mapping.complete(),
                }),
                sources = cmp.config.sources({
                    { name = "nvim_lsp" },
                    { name = "luasnip" },
                }, {
                    { name = "buffer" },
                    { name = "path" },
                }),
            })

            vim.diagnostic.config({
                severity_sort = true,
                virtual_text = true,
                float = {
                    focusable = false,
                    style = "minimal",
                    border = "rounded",
                    source = true,
                    header = "",
                    prefix = "",
                },
            })

            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("KopwithitLsp", { clear = true }),
                callback = function(e)
                    local function map(mode, lhs, rhs, desc)
                        vim.keymap.set(mode, lhs, rhs, { buffer = e.buf, desc = desc })
                    end
                    map("n", "gd", vim.lsp.buf.definition, "Go to definition")
                    map("n", "<leader>vws", vim.lsp.buf.workspace_symbol, "Workspace symbol")
                    map("n", "<leader>vd", vim.diagnostic.open_float, "Line diagnostics")
                    map("n", "<leader>vca", vim.lsp.buf.code_action, "Code action")
                    map("n", "<leader>vrr", vim.lsp.buf.references, "References")
                    map("n", "<leader>vrn", vim.lsp.buf.rename, "Rename")
                    map("i", "<C-h>", vim.lsp.buf.signature_help, "Signature help")
                    if vim.lsp.get_client_by_id(e.data.client_id):supports_method("textDocument/inlayHint") then
                        vim.lsp.inlay_hint.enable(true, { bufnr = e.buf })
                    end
                end,
            })
        end,
    },
}
