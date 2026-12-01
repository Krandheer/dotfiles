return {
	{
		"akinsho/toggleterm.nvim",
		version = "*",
		cmd = "ToggleTerm",
		keys = {
			{ "<leader>3", "<cmd>ToggleTerm<cr>", desc = "Toggle terminal" },
			-- Works from insert and terminal mode too, since <C-\> is never typed as text
			{ [[<C-\>]], "<cmd>ToggleTerm<cr>", mode = { "n", "i", "t" }, desc = "Toggle terminal" },
		},
		opts = {
			direction = "horizontal",
			size = 40,
			shade_filetypes = {},
			hide_numbers = true,
			start_in_insert = true,
			close_on_exit = true,
		},
	},
}
