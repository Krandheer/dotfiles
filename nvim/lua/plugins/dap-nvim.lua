local function dap()
	return require("dap")
end

return {
	{
		"mfussenegger/nvim-dap",
		dependencies = {
			"leoluz/nvim-dap-go",
			"rcarriga/nvim-dap-ui",
			"nvim-neotest/nvim-nio",
			"williamboman/mason.nvim",
			"nvim-telescope/telescope-dap.nvim",
		},
		keys = {
			{
				"<leader>b",
				function()
					dap().toggle_breakpoint()
				end,
				desc = "set breakpoint or toggle breakpoint",
			},
			{
				"<leader>db",
				function()
					dap().run_to_cursor()
				end,
				desc = "run to cursor",
			},
			{
				"<leader>ds",
				function()
					dap().step_over()
				end,
				desc = "step over",
			},
			{
				"<leader>di",
				function()
					dap().step_into()
				end,
				desc = "step into",
			},
			{
				"<leader>do",
				function()
					dap().step_out()
				end,
				desc = "step out",
			},
			{
				"<leader>dr",
				function()
					dap().repl.open()
				end,
				desc = "Open Debug Console (REPL)",
			},
			{
				"<leader>dl",
				function()
					dap().run_last()
				end,
				desc = "Run Last Debug Session",
			},
			{
				"<leader>du",
				function()
					require("dapui").toggle()
				end,
				desc = "Toggle Debug UI",
			},
			{
				"<leader>dc",
				function()
					dap().continue()
				end,
				desc = "continue",
			},
			{
				"<leader>df",
				function()
					require("telescope").extensions.dap.frames()
				end,
				desc = "Show Debug Frames",
			},
			{
				"<leader>dv",
				function()
					require("telescope").extensions.dap.variables()
				end,
				desc = "Show Debug Variables",
			},
		},
		config = function()
			local dap = require("dap")
			local dapui = require("dapui")
			local mason_packages = vim.fn.stdpath("data") .. "/mason/packages"

			dapui.setup()

			dap.listeners.after.event_initialized["dapui_config"] = dapui.open
			dap.listeners.before.event_terminated["dapui_config"] = dapui.close
			dap.listeners.before.event_exited["dapui_config"] = dapui.close

			dap.adapters.python = {
				type = "executable",
				command = mason_packages .. "/debugpy/venv/bin/python",
				args = { "-m", "debugpy.adapter" },
			}

			dap.configurations.python = {
				{
					type = "python",
					request = "launch",
					name = "Launch file",
					program = "${file}",
					pythonPath = function()
						local handle = io.popen("python3 -c 'import sys; print(sys.executable)'")
						local result = handle:read("*a")
						handle:close()
						return result:gsub("\n", "")
					end,
				},
			}

			-- js-debug's dapDebugServer.js is a TCP server, so this is a "server" adapter
			dap.adapters["pwa-node"] = {
				type = "server",
				host = "localhost",
				port = "${port}",
				executable = {
					command = "node",
					args = {
						mason_packages .. "/js-debug-adapter/js-debug/src/dapDebugServer.js",
						"${port}",
					},
				},
			}

			dap.configurations.javascript = {
				{
					type = "pwa-node",
					request = "launch",
					name = "Launch file",
					program = "${file}",
					cwd = "${workspaceFolder}",
					sourceMaps = true,
					console = "integratedTerminal",
				},
			}

			dap.configurations.typescript = dap.configurations.javascript

			require("dap-go").setup()
			dap.configurations.go = {
				{
					type = "go",
					name = "Debug Go File",
					request = "launch",
					program = "${file}",
				},
				{
					type = "go",
					name = "Debug Package",
					request = "launch",
					program = "./${relativeFileDirname}",
				},
			}

			require("telescope").load_extension("dap")
		end,
	},
}
