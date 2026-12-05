-- Parsers installed up front. Anything else is installed the first time you
-- open that filetype (like the old `auto_install = true`).
local preinstall = {
	"astro",
	"bash",
	"c",
	"csv",
	"dart",
	"diff",
	"git_rebase",
	"gitcommit",
	"gitignore",
	"go",
	"groovy",
	"ini",
	"javascript",
	"json",
	"kotlin",
	"lua",
	"markdown",
	"markdown_inline",
	"python",
	"rust",
	"ssh_config",
	"toml",
	"tsx",
	"typescript",
	"vim",
	"vimdoc",
	"xml",
	"yaml",
}

return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main", -- needs Nvim 0.12+ and `tree-sitter-cli` (brew install tree-sitter-cli)
	lazy = false, -- the main branch does not support lazy-loading
	build = ":TSUpdate",
	config = function()
		local ts = require("nvim-treesitter")
		-- Passing install_dir explicitly puts it on the runtimepath, which lazy.nvim resets
		ts.setup({ install_dir = vim.fn.stdpath("data") .. "/site" })
		local can_install = vim.fn.executable("tree-sitter") == 1
		if can_install then
			ts.install(preinstall)
		else
			vim.schedule(function()
				vim.notify(
					"nvim-treesitter: `tree-sitter` CLI not found, so parsers can't be installed.\n"
						.. "Run: brew install tree-sitter-cli",
					vim.log.levels.WARN
				)
			end)
		end

		local function start(buf, lang)
			if vim.api.nvim_buf_is_valid(buf) and pcall(vim.treesitter.start, buf, lang) then
				vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end
		end

		local available -- filled on first use; listing parsers isn't free
		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
			callback = function(args)
				local lang = vim.treesitter.language.get_lang(args.match)
				if not lang then
					return
				end
				if vim.treesitter.language.add(lang) then
					start(args.buf, lang)
					return
				end
				if not can_install then
					return
				end
				available = available or ts.get_available()
				if vim.tbl_contains(available, lang) then
					ts.install(lang):await(function(err)
						if not err then
							vim.schedule(function()
								start(args.buf, lang)
							end)
						end
					end)
				end
			end,
		})
	end,
}
