local function list() return require("harpoon"):list() end

return {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
        require("harpoon"):setup({})
    end,
    keys = {
        { "<leader>h", function() list():add() end, desc = "Harpoon: add file" },
        { "<C-e>", function() local h = require("harpoon"); h.ui:toggle_quick_menu(h:list()) end, desc = "Harpoon: menu" },
        { "<C-h>", function() list():select(1) end, desc = "Harpoon: file 1" },
        { "<C-j>", function() list():select(2) end, desc = "Harpoon: file 2" },
        { "<C-k>", function() list():select(3) end, desc = "Harpoon: file 3" },
        { "<C-l>", function() list():select(4) end, desc = "Harpoon: file 4" },
        { "<C-S-P>", function() list():prev() end, desc = "Harpoon: prev" },
        { "<C-S-N>", function() list():next() end, desc = "Harpoon: next" },
    },
}
