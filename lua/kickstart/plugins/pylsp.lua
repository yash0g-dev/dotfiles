return {
	{
		"williamboman/mason.nvim",
		cmd = "Mason",
		opts = {},
	},

	{
		"williamboman/mason-lspconfig.nvim",
		opts = {
			ensure_installed = {
				"ruff",
				"jedi_language_server",
			},
			automatic_installation = true,
		},
	},

	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = {
			"williamboman/mason.nvim",
			"williamboman/mason-lspconfig.nvim",
		},

		config = function()
			vim.lsp.config("ruff", {
				init_options = {
					settings = {
						args = {},
					},
				},
			})

			vim.lsp.config("jedi_language_server", {
				init_options = {
					markupKindPreferred = "markdown",
					completion = {
						disableSnippets = true,
					},
					diagnostics = {
						enable = false,
					},
				},
			})

			vim.lsp.enable({
				"ruff",
				"jedi_language_server",
			})

			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),

				callback = function(ev)
					local opts = {
						buffer = ev.buf,
						silent = true,
					}

					vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
					vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
					vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
					vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts)
					vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
					vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)
					vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts)

					local client = vim.lsp.get_client_by_id(ev.data.client_id)

					if client and client.name == "ruff" then
						vim.api.nvim_create_autocmd("BufWritePre", {
							buffer = ev.buf,
							callback = function()
								vim.lsp.buf.format({
									async = false,
									filter = function(format_client)
										return format_client.name == "ruff"
									end,
								})
							end,
						})
					end
				end,
			})
		end,
	},
}
