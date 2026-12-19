return {
    {
        "alker0/chezmoi.vim",
        lazy = false,
        init = function()
            vim.g["chezmoi#use_tmp_buffer"] = 1
            vim.g["chezmoi#source_dir_path"] = vim.env.HOME .. "/dotfiles"
        end,
    },
    {
        'xvzc/chezmoi.nvim',
        dependencies = { 'nvim-lua/plenary.nvim' },
        config = function()
            require("chezmoi").setup {
                -- your configurations
            }
        end
    },
}
