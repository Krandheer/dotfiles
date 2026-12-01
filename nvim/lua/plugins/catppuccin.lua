return {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
        require("catppuccin").setup({
            transparent_background = true, -- replaces transparent.nvim
        })
        vim.cmd.colorscheme("catppuccin")
    end,
}
