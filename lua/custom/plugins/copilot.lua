return {
	{
		"zbirenbaum/copilot.lua",
		cmd = "Copilot",
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			require("copilot").setup({
				should_attach = function(bufnr)
					return vim.bo[bufnr].buftype == ""
				end,
				suggestion = {
					enabled = true,
					auto_trigger = true,
					hide_during_completion = false,
					debounce = 75,
					keymap = {
						accept = "<A-f>",
						accept_word = false,
						accept_line = false,
						next = "<A-w>",
						prev = "<A-e>",
						dismiss = "<A-c>",
					},
				},
				panel = {
					enabled = false,
				},
				filetypes = {
					yaml = false,
					markdown = false,
					help = false,
					gitcommit = false,
					gitrebase = false,
					["."] = false,
				},
			})
		end,
	},
}
