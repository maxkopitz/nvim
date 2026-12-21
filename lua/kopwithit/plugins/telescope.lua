local function builtin(name, opts)
    return function() require("telescope.builtin")[name](opts) end
end

return {
    "nvim-telescope/telescope.nvim",
    dependencies = {
        "nvim-lua/plenary.nvim",
        { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    },
    cmd = "Telescope",
    config = function()
        require("telescope").setup({
            pickers = { find_files = { theme = "ivy" } },
            extensions = { fzf = {} },
        })
        require("telescope").load_extension("fzf")
    end,
    keys = {
        { "<leader>pf", builtin("find_files"), desc = "Find files" },
        { "<leader>fg", function() require("kopwithit.telescope.multi-ripgrep")() end, desc = "Multi ripgrep" },
        { "<leader>fl", builtin("live_grep"), desc = "Live grep" },
        { "<leader>fb", builtin("buffers"), desc = "Buffers" },
        { "<leader>fr", builtin("resume"), desc = "Resume last picker" },
        { "<leader>fo", builtin("oldfiles"), desc = "Recent files" },
        { "<leader>fd", builtin("diagnostics"), desc = "Diagnostics" },
        { "<leader>fh", builtin("help_tags"), desc = "Help tags" },
        { "<C-p>", builtin("git_files"), desc = "Git files" },
        { "<leader>en", function() require("telescope.builtin").find_files({ cwd = vim.fn.stdpath("config") }) end, desc = "Edit nvim config" },
        { "<leader>ep", function() require("telescope.builtin").find_files({ cwd = vim.fs.joinpath(vim.fn.stdpath("data"), "lazy") }) end, desc = "Browse plugins" },
    },
}
