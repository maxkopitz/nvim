require("kopwithit.remap")
require("kopwithit.lazy")
require("kopwithit.settings")

vim.api.nvim_create_autocmd("TextYankPost", {
    group = vim.api.nvim_create_augroup("YankHighlight", { clear = true }),
    callback = function() vim.hl.on_yank() end,
})
