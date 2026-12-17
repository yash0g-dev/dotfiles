-- Smart Enter key for Markdown: follows [text](link), file:///, and https://
vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	callback = function()
		vim.keymap.set("n", "<CR>", function()
			local line = vim.api.nvim_get_current_line()
			local col = vim.api.nvim_win_get_cursor(0)[2] + 1

			-- 1. Find markdown link [text](target) enclosing the cursor
			local target = nil
			for start_idx, _, url, end_idx in line:gmatch("()(%b[])(%b())()") do
				if col >= start_idx and col <= end_idx then
					target = url:sub(2, -2) -- Strip outer ( and )
					break
				end
			end

			-- Fallback to the word under cursor if not inside [text](...)
			if not target then
				target = vim.fn.expand("<cfile>")
			end

			if not target or target == "" then
				return
			end

			-- Case A: Web link -> Open in browser
			if target:match("^https?://") then
				vim.ui.open(target)
				return
			end

			-- Case B: file:/// URI (strip file:// and parse #L line number)
			if target:match("^file://") then
				local raw = target:gsub("^file://", "")
				local file, line_no = raw:match("^([^#]+)#L(%d+)")
				file = file or raw:match("^([^#]+)") or raw
				vim.cmd("edit " .. vim.fn.fnameescape(file))
				if line_no then
					vim.api.nvim_win_set_cursor(0, { tonumber(line_no), 0 })
				end
				return
			end

			-- Case C: Local / relative file path
			local file, line_no = target:match("^([^#]+)#L(%d+)")
			file = file or target:match("^([^#]+)") or target

			-- If path is relative, resolve relative to current file's folder
			if not file:match("^/") and not file:match("^~") then
				local dir = vim.fn.expand("%:p:h")
				file = dir .. "/" .. file
			end

			if vim.fn.filereadable(file) == 1 then
				vim.cmd("edit " .. vim.fn.fnameescape(file))
				if line_no then
					vim.api.nvim_win_set_cursor(0, { tonumber(line_no), 0 })
				end
			else
				-- If all else fails, let Neovim's default open handler try
				pcall(vim.ui.open, target)
			end
		end, { buffer = true, desc = "Follow Markdown link or file" })
	end,
})

return {
	-- 1. In-editor rendering (terminal)
	{
		"MeanderingProgrammer/render-markdown.nvim",
		dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
		ft = { "markdown" },
		opts = {},
	},

	-- 2. Browser preview (exact GitHub view)
	{
		"iamcco/markdown-preview.nvim",
		cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
		build = function()
			vim.fn["mkdp#util#install"]()
		end,
		init = function()
			vim.g.mkdp_filetypes = { "markdown" }
		end,
		ft = { "markdown" },
		keys = {
			{ "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", desc = "Toggle Markdown Preview" },
		},
	},
}
