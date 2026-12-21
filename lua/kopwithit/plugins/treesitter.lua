return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            require("nvim-treesitter").install({
                -- existing
                "bash", "c", "cpp", "html", "javascript", "json", "lua",
                "markdown", "markdown_inline", "python", "query", "rust",
                "tsx", "typescript",
                -- new, for dotfiles
                "css",      -- waybar style.css, walker theme
                "ini",      -- mako config
                "toml",     -- .chezmoidata/colors.toml, alacritty
                "hyprlang", -- hyprlock / hypridle / hyprpaper .conf
                "gotmpl",   -- chezmoi {{ }} templates
            })

            vim.api.nvim_create_autocmd("FileType", {
                callback = function(ev)
                    if pcall(vim.treesitter.start, ev.buf) then
                        vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                    end
                end,
            })
        end,
    },
}
