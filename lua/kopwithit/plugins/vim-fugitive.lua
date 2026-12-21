return {
    "tpope/vim-fugitive",
    cmd = { "Git", "G", "Gdiffsplit", "Gvdiffsplit", "Gblame" },
    keys = {
        { "<leader>gs", "<cmd>Git<CR>", desc = "Git status" },
        { "gu", "<cmd>diffget //2<CR>", desc = "Diffget target" },
        { "gh", "<cmd>diffget //3<CR>", desc = "Diffget merge" },
    },
    config = function()
        vim.api.nvim_create_autocmd("BufWinEnter", {
            group = vim.api.nvim_create_augroup("Kopwithit_Fugitive", { clear = true }),
            pattern = "*",
            callback = function()
                if vim.bo.ft ~= "fugitive" then
                    return
                end

                local opts = { buffer = vim.api.nvim_get_current_buf(), remap = false }
                vim.keymap.set("n", "<leader>p", function() vim.cmd.Git("push") end, opts)
                vim.keymap.set("n", "<leader>P", function() vim.cmd.Git({ "pull" }) end, opts)
                -- Set the branch being pushed / tracking if it wasn't set up correctly
                vim.keymap.set("n", "<leader>t", ":Git push -u origin ", opts)
            end,
        })
    end,
}
