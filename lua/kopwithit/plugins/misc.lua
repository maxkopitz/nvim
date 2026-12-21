return {
    {
        "max397574/better-escape.nvim",
        event = "InsertEnter",
        opts = {},
    },
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        opts = {},
    },
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {},
    },
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        opts = {},
    },
    {
        "stevearc/oil.nvim",
        lazy = false,
        opts = { view_options = { show_hidden = true } },
        keys = { { "<leader>pv", "<cmd>Oil<CR>", desc = "Open parent directory" } },
    },
}
