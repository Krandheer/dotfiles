return {
	"nvim-lualine/lualine.nvim",
	lazy = false, -- load before the first redraw so the statusline doesn't flash
	dependencies = { "nvim-tree/nvim-web-devicons" },
	opts = {}, -- theme "auto" follows catppuccin
	config = function(_, opts)
		local lualine = require("lualine")
		lualine.setup(opts)
		-- lualine queues its first draw until startup work settles, leaving the
		-- statusline blank for ~100ms; draw it with the first screen instead
		vim.api.nvim_create_autocmd("VimEnter", {
			once = true,
			callback = function()
				lualine.refresh({ force = true, place = { "statusline" } })
			end,
		})
	end,
}
