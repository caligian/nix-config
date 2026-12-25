require("lib.buffer")
require("lib.autocmd")

local lib = package.user.lib
local state = package.user.state
local map = lib.autocmd.new
local buffer = lib.buffer
local fs = lib.fs

map("VimLeave", function(_)
	for _, term in pairs(state.terminal.id or {}) do
		if term:is_running() then
			term:stop()
		end

		vim.schedule(function()
			if term.buffer and buffer.exists(term.buffer) then
				buffer.wipeout(term.buffer)
			end
		end)

		for i = 1, #state.tempfiles do
			if fs.is_file(state.tempfiles[i]) then
				fs.rm(state.tempfiles[i])
			end
		end
	end
end, {
	desc = "Exit cleanup",
	pattern = "*",
})

map("WinEnter", function(_, args)
	if args.match:match("^term://") then
		vim.wo.number = false
		vim.wo.relativenumber = false
	end
end, {
	desc = "Disable number column",
	pattern = "*",
})

map("BufEnter", function(_, args)
	local bufname = args.match
	if not fs.is_file(bufname) then
		return
	end

	local dir = fs.dirname(bufname)
	local dir_history = package.user.state.dir_history

	if not dir_history[dir] then
		dir_history[#dir_history + 1] = dir
		dir_history[dir] = true
	end
end, {
	desc = "Track current buffer directory",
	pattern = "*",
})

--- Fix disappearing cursor problem in insert mode
map("InsertEnter", function()
	require("blink.indent").enable(false)
end, {})

map("InsertLeave", function()
	require("blink.indent").enable(true)
end, {})

map("BufEnter", function(buf, _)
	if vim.bo.filetype ~= "netrw" then
		return
	end

	local bufname = buffer.get_name(buf)
	local curdir = vim.b[buf].netrw_curdir
	local ok = not bufname or not fs.is_dir(bufname) and curdir ~= "" and curdir

	if ok then
		buffer.set_name(buf, curdir)
	else
		curdir = vim.fn.getcwd()
		buffer.set_name(buf, curdir)
	end

	vim.cmd.lcd(curdir)
	vim.bo[buf].buflisted = true
end, {
	pattern = "*",
	desc = "Rename blank buffer to current directory",
})

map("BufEnter", function(buf, args)
	if not (args.match and fs.is_file(args.match)) then
		return
	else
		local dir = buffer.dirname(buf)
		if not (dir and fs.is_dir(dir)) then
			return
		end
	end

	local curbuf = buf
	local prevbuf = vim.g.last_visited_buffer

	if curbuf == prevbuf then
		return
	end

	if prevbuf == nil or not buffer.exists(prevbuf) then
		printf("No valid file-buffer has been visited yet")
		vim.g.last_visited_buffer = curbuf
		return
	end

	vim.keymap.set("n", "<M-o>", function()
		vim.api.nvim_set_current_buf(curbuf)
		vim.g.last_visited_buffer = curbuf
	end, { buf = prevbuf, desc = "Switch to buffer " .. buffer.get_name(curbuf) })
	vim.keymap.set("n", "<M-o>", function()
		vim.api.nvim_set_current_buf(prevbuf)
		vim.g.last_visited_buffer = prevbuf
	end, { buf = curbuf, desc = "Switch to buffer " .. buffer.get_name(prevbuf) })
end, {
	desc = "Set the recently visited buffer keybinding",
})
