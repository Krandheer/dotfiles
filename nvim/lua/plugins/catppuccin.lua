return {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
        require("catppuccin").setup({
            -- Set to true to show the terminal's background instead of catppuccin's
            transparent_background = false,
        })
        vim.cmd.colorscheme("catppuccin")
    end,
}
