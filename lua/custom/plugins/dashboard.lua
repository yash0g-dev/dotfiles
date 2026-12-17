return {
	{
		"nvimdev/dashboard-nvim",
		event = "VimEnter",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			require("dashboard").setup({
				theme = "doom",
				config = {
					header = {
						"",
						" ███╗   ██╗██╗   ██╗██╗███╗   ███╗",
						" ████╗  ██║██║   ██║██║████╗ ████║",
						" ██╔██╗ ██║██║   ██║██║██╔████╔██║",
						" ██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║",
						" ██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║",
						" ╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝",
						"",
						"          [ CREATE SOMETHING ]",
						"",
					},
					center = {
						{ icon = "󰈞  ", desc = "Find File", key = "f", action = "Telescope find_files" },
						{ icon = "󰊄  ", desc = "Recent Files", key = "r", action = "Telescope oldfiles" },
						{ icon = "󰈭  ", desc = "Find Text", key = "g", action = "Telescope live_grep" },
						{ icon = "󰒲  ", desc = "Plugins", key = "p", action = "Lazy" },
						{ icon = "󰩈  ", desc = "Quit", key = "q", action = "qa" },
					},
					footer = { "", "Happy hacking!" },
				},
			})
		end,
	},
}
