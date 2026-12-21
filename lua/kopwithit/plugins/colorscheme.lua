return {
    "rose-pine/neovim",
    name = "rose-pine-main",
    priority = 1000,
    config = function()
        vim.cmd.colorscheme("rose-pine-main")
    end,
}
