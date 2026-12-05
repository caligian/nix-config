local lib = require("lua-utils")

lib.call(function()
	local desktop = string.lower(os.getenv("XDG_CURRENT_DESKTOP") or "")
	local has_wayland = os.getenv("WAYLAND_DISPLAY") ~= nil or os.getenv("SWAYSOCK") ~= nil

	local backend
	if has_wayland and string.find(desktop, "sway", 1, true) then
		backend = "sway"
	elseif string.find(desktop, "gnome", 1, true) then
		backend = "gnome"
	else
		backend = "x11"
	end

	if backend == "sway" then
		vim.g.clipboard = {
			name = "wl-clipboard",
			copy = {
				["+"] = { "wl-copy", "--type", "text/plain" },
				["*"] = { "wl-copy", "--primary", "--type", "text/plain" },
			},
			paste = {
				["+"] = { "wl-paste", "--no-newline", "--type", "text/plain" },
				["*"] = { "wl-paste", "--primary", "--no-newline", "--type", "text/plain" },
			},
			cache_enabled = 1,
		}
	elseif backend == "gnome" then
		vim.g.clipboard = {
			name = "gpaste",
			copy = {
				["+"] = { "gpaste-client", "add" },
				["*"] = { "gpaste-client", "add" },
			},
			paste = {
				["+"] = { "gpaste-client", "--use-index", "get", "0" },
				["*"] = { "gpaste-client", "--use-index", "get", "0" },
			},
			cache_enabled = 1,
		}
	else
		vim.g.clipboard = {
			name = "xsel",
			copy = {
				["+"] = { "xsel", "-b", "-i" },
				["*"] = { "xsel", "-p", "-i" },
			},
			paste = {
				["+"] = { "xsel", "-b", "-o" },
				["*"] = { "xsel", "-p", "-o" },
			},
			cache_enabled = 1,
		}
	end

	vim.g.loaded_clipboard_provider = nil
	vim.cmd("runtime autoload/provider/clipboard.vim")
	vim.opt.clipboard = "unnamed,unnamedplus"
end)

lib.call(function()
	--- Set PATH
	local PATH = vim.env.PATH
	local ADMIN_BIN_DIR = vim.env.ADMIN_BIN_DIR
	local NVIM_BIN_DIR = vim.env.ADMIN_NVIM_DIR .. "/bin"

	for _, bin in ipairs({ ADMIN_BIN_DIR, NVIM_BIN_DIR }) do
		if not string.find(PATH, bin, 1, true) then
			vim.env.PATH = vim.env.PATH .. ":" .. bin
		end
	end
end)

lib.call(function()
	require("lib")
	vim.schedule(function()
		local bufs = vim.api.nvim_list_bufs()

		if #bufs == 1 then
			local buf = lib.buffer.current()
			if vim.bo[buf].filetype == "" then
				vim.cmd.edit(vim.fn.getcwd())
				local bufname = lib.buffer.get_name(buf)
				if bufname == "" then
					lib.buffer.set_name(buf, vim.fn.getcwd())
				end
			end
		end
	end)
end)
