-- Compile & run (Space r), input/output panes (Space l), timer (Space T)
vim.o.autoread = true
local used_dirs = {}

-- Remember which files didn't exist before this session
local function mark(dir)
	if used_dirs[dir] then
		return
	end
	used_dirs[dir] = {
		input = vim.uv.fs_stat(dir .. "/input.txt") == nil,
		output = vim.uv.fs_stat(dir .. "/output.txt") == nil,
	}
end

local function run_cpp()
	vim.cmd("write")
	local src = vim.fn.expand("%:p")
	local dir = vim.fn.expand("%:p:h")
	local exe = "/tmp/cp_bin"
	mark(dir)

	local c = vim.system({ "g++", "-std=c++17", "-O2", "-Wall", "-Wextra", src, "-o", exe }, { text = true }):wait()
	if c.code ~= 0 then
		vim.notify("Compile error:\n" .. c.stderr, vim.log.levels.ERROR)
		return
	end

	local f = io.open(dir .. "/input.txt", "r")
	local input = f and f:read("*a") or ""
	if f then
		f:close()
	end

	local t0 = vim.uv.hrtime()
	local r = vim.system({ exe }, { stdin = input, text = true, timeout = 2000 }):wait()
	local ms = math.floor((vim.uv.hrtime() - t0) / 1e6)

	local o = io.open(dir .. "/output.txt", "w")
	o:write(r.stdout or "")
	if r.stderr and r.stderr ~= "" then
		o:write("\n--- stderr ---\n" .. r.stderr)
	end
	o:close()
	vim.cmd("checktime")

	if r.code == 124 then
		vim.notify("TLE: still running after 2s (check your loops!)", vim.log.levels.ERROR)
	elseif r.code ~= 0 then
		vim.notify("Runtime error (exit " .. r.code .. "), " .. ms .. " ms", vim.log.levels.ERROR)
	else
		vim.notify("OK in " .. ms .. " ms", vim.log.levels.INFO)
	end
end

vim.keymap.set("n", "<leader>r", run_cpp, { desc = "Compile & run C++" })

vim.keymap.set("n", "<leader>l", function()
	mark(vim.fn.expand("%:p:h"))
	local dir = vim.fn.fnameescape(vim.fn.expand("%:p:h"))
	vim.cmd("botright vsplit " .. dir .. "/input.txt")
	vim.cmd("belowright split " .. dir .. "/output.txt")
	vim.cmd("wincmd h")
end, { desc = "Open input/output" })

-- Timer
vim.g.contest_timer = ""
local timer

vim.api.nvim_create_user_command("Timer", function(o)
	local mins = tonumber(o.args) or 20
	local deadline = vim.uv.hrtime() + mins * 60 * 1e9
	if timer and not timer:is_closing() then
		timer:stop()
		timer:close()
	end
	timer = vim.uv.new_timer()
	timer:start(
		0,
		1000,
		vim.schedule_wrap(function()
			local left = math.floor((deadline - vim.uv.hrtime()) / 1e9)
			if left <= 0 then
				timer:stop()
				vim.g.contest_timer = " TIME UP "
				vim.notify("Time's up!", vim.log.levels.WARN)
			else
				vim.g.contest_timer = string.format(" ⏱ %02d:%02d ", math.floor(left / 60), left % 60)
			end
			vim.cmd("redrawstatus")
		end)
	)
end, { nargs = "?" })

vim.api.nvim_create_user_command("TimerStop", function()
	if timer and not timer:is_closing() then
		timer:stop()
		timer:close()
	end
	vim.g.contest_timer = ""
	vim.cmd("redrawstatus")
end, {})

vim.keymap.set("n", "<leader>T", "<cmd>Timer 20<cr>", { desc = "Start 20 min timer" })

-- Mistake log
vim.keymap.set("n", "<leader>n", function()
	vim.cmd("edit " .. vim.fn.stdpath("config") .. "/mistakes.lua")
end, { desc = "Open mistake log" })

-- On exit, delete only the files that were created during this session
vim.api.nvim_create_autocmd("VimLeavePre", {
	callback = function()
		for dir, created in pairs(used_dirs) do
			if created.input then
				vim.fn.delete(dir .. "/input.txt")
			end
			if created.output then
				vim.fn.delete(dir .. "/output.txt")
			end
		end
	end,
})
