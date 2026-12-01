local prettier = { "prettier" }

return {
	{
		"stevearc/conform.nvim",
		cmd = "ConformInfo",
		keys = {
			{
				"<leader>cf",
				function()
					require("conform").format({ async = true, lsp_format = "fallback" })
				end,
				mode = { "n", "v" },
				desc = "format file",
			},
		},
		opts = {
			-- Filetypes not listed here (Go, Rust, C) fall back to their language server
			formatters_by_ft = {
				lua = { "stylua" },
				python = { "black" },
				javascript = prettier,
				javascriptreact = prettier,
				typescript = prettier,
				typescriptreact = prettier,
				vue = prettier,
				css = prettier,
				scss = prettier,
				less = prettier,
				html = prettier,
				json = prettier,
				jsonc = prettier,
				yaml = prettier,
				markdown = prettier,
				graphql = prettier,
			},
		},
	},
	{
		"mfussenegger/nvim-lint",
		event = { "BufReadPost", "BufNewFile" },
		config = function()
			local lint = require("lint")
			lint.linters_by_ft = {
				python = { "pylint" },
			}
			vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
				group = vim.api.nvim_create_augroup("user_lint", { clear = true }),
				callback = function()
					lint.try_lint()
				end,
			})
			-- Lint the buffer that triggered loading this plugin
			lint.try_lint()
		end,
	},
}
