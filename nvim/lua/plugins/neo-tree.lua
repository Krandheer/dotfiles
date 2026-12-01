return {
	"nvim-neo-tree/neo-tree.nvim",
	branch = "v3.x",
	lazy = false, -- neo-tree lazy-loads itself, and must be ready to replace netrw for `nvim .`
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-tree/nvim-web-devicons",
		"MunifTanjim/nui.nvim",
	},
	keys = {
		{ "<leader>e", "<cmd>Neotree toggle<cr>", desc = "toggle file explorer" },
	},
	opts = {
		window = {
			width = 30,
		},
	},
}
