return {
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        lazy = false,
        opts = {
            ensure_installed = {
                "bash",
                "html",
                "json",
                "query",
                "javascript",
                "c",
                "cpp",
                "python",
                "lua",
                "rust",
                "lua",
                "markdown",
                "markdown_inline",
            },
        },
        -- init = function()
        --         auto_install = false,
        --         highlight = {
        --             enable = true,
        --             additional_vim_regex_highlighting = { "markdown" },
        --         },
        --         textobjects = {
        --             move = {
        --                 enable = true,
        --                 set_jumps = true,
        --
        --                 goto_next_start = {
        --                     ["]p"] = "@parameter.inner",
        --                     ["]m"] = "@function.outer",
        --                     ["]]"] = "@class.outer",
        --                 },
        --                 goto_next_end = {
        --                     ["]M"] = "@function.outer",
        --                     ["]["] = "@class.outer",
        --                 },
        --                 goto_previous_start = {
        --                     ["[p"] = "@parameter.inner",
        --                     ["[m"] = "@function.outer",
        --                     ["[["] = "@class.outer",
        --                 },
        --                 goto_previous_end = {
        --                     ["[M"] = "@function.outer",
        --                     ["[]"] = "@class.outer",
        --                 },
        --             },
        --
        --             select = {
        --                 enable = true,
        --                 lookahead = true,
        --
        --                 keymaps = {
        --                     ["af"] = "@function.outer",
        --                     ["if"] = "@function.inner",
        --
        --                     ["ac"] = "@conditional.outer",
        --                     ["ic"] = "@conditional.inner",
        --
        --                     ["aa"] = "@parameter.outer",
        --                     ["ia"] = "@parameter.inner",
        --
        --                     ["av"] = "@variable.outer",
        --                     ["iv"] = "@variable.inner",
        --                 },
        --             },
        --
        --             swap = {
        --                 enable = true,
        --                 swap_next = {
        --                     ["<leader>a"] = "@paramter.inner",
        --                 },
        --                 swap_previous = {
        --                     ["<leader>A"] = "@parameter.inner",
        --                 },
        --             },
        --         },
        --     }
        -- end,
    },
}
