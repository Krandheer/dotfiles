-- Everything Mason should install: language servers, formatters, linters, debuggers
local mason_packages = {
	-- language servers
	"lua-language-server",
	"gopls",
	"eslint-lsp",
	"typescript-language-server",
	"pyright",
	"clangd",
	"rust-analyzer",
	-- formatters and linters (see formatting.lua)
	"stylua",
	"black",
	"pylint",
	"prettier",
	-- debug adapters (see dap-nvim.lua)
	"debugpy",
	"js-debug-adapter",
}

return {
	{
		"williamboman/mason.nvim",
		version = "*",
		-- Not lazy: Mason puts its bin dir on PATH, which servers and formatters need
		lazy = false,
		config = function()
			require("mason").setup()

			local registry = require("mason-registry")
			local missing = vim.tbl_filter(function(name)
				return not registry.is_installed(name)
			end, mason_packages)
			if #missing > 0 then
				registry.refresh(function()
					for _, name in ipairs(missing) do
						registry.get_package(name):install()
					end
				end)
			end
		end,
	},
	{
		"neovim/nvim-lspconfig",
		version = "*",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = { "williamboman/mason.nvim", "hrsh7th/cmp-nvim-lsp" },
		config = function()
			vim.lsp.config("*", {
				capabilities = require("cmp_nvim_lsp").default_capabilities(),
			})
			vim.lsp.config("ts_ls", {
				init_options = { preferences = { disableSuggestions = true } },
			})
			vim.lsp.config("gopls", {
				settings = {
					gopls = {
						analyses = { unusedparams = true },
						staticcheck = true,
					},
				},
			})

			vim.lsp.enable({
				"lua_ls",
				"pyright",
				"ts_ls",
				"eslint",
				"rust_analyzer",
				"gopls",
				"clangd",
			})

			-- Neovim 0.11 already maps these when a server attaches:
			--   K hover · grn rename · gra code action · grr references
			--   gri implementation · gO document symbols · [d / ]d diagnostics
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("user_lsp_keymaps", { clear = true }),
				callback = function(args)
					local buf = args.buf
					vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = buf, desc = "go to definition" })
					vim.keymap.set(
						{ "n", "v" },
						"<leader>ca",
						vim.lsp.buf.code_action,
						{ buffer = buf, desc = "code action" }
					)
				end,
			})
		end,
	},
	{
		-- Teaches lua_ls about the Neovim API and your plugins (replaces .luarc.json)
		"folke/lazydev.nvim",
		ft = "lua",
		opts = {
			library = {
				{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
			},
		},
	},
}
