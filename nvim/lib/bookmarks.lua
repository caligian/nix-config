require("lib.keymap")
require("lib.picker")
require("lib.command")

local lib = package.user.lib
local fs = lib.fs
local dict = lib.dict
local list = lib.list
local buffer = lib.buffer

--- Bookmark stuff
lib.bookmark = { file = paste0(vim.env.HOME, "/bookmarks.json") }
local bookmark = lib.bookmark

function bookmark.exists(path)
  return package.user.state.bookmarks[path] ~= nil
end

function bookmark.load()
	if fs.is_file(bookmark.file) then
		package.user.state.bookmarks = vim.json.decode(fs.slurp(bookmark.file))
	end
end

---@param path str
---@return boolean
function bookmark.add(path)
	if not is.path(path) then
		printf("Nonexistent path: %s", path)
		return false
	else
		path = fs.abspath(path)
	end

	vim.cmd(string.format(':! bookmark --add "%s"', path))
	return true
end

---@param buf? int
---@return boolean
function bookmark.add_buffer(buf)
	buf = buf or buffer.current()
  buf = buf == 0 and buffer.current() or buf

	if not buffer.exists(buf) then
		printf("Nonexistent buffer: %d", buf)
		return false
	end

	return bookmark.add(buffer.get_name(buf))
end

---@param buf? int
---@return boolean
function bookmark.add_buffer_dir(buf)
	buf = buf or buffer.current()
  buf = buf == 0 and buffer.current() or buf

	if not buffer.exists(buf) then
		printf("Nonexistent buffer: %d", buf)
		return false
	end
	return bookmark.add(buffer.get_dirname(buf))
end

function bookmark.list()
	vim.cmd(":! bookmark --list")
end

function bookmark.get()
	bookmark.load()
	local paths = dict.keys(package.user.state.bookmarks)
	return list.filter(paths, function(p)
		return is.str(p) and is.path(p)
	end)
end

function bookmark.open()
	local bookmarks = bookmark.get()
	lib.select("Open bookmark", bookmarks, function(entry)
		entry = entry[1]
		if not entry then
			return
		end

		local target = entry.value
		if target:match("^https?://") then
			vim.ui.open(target)
			return
		end

		local path = vim.fn.expand(target)
		if vim.fn.isdirectory(path) == 1 then
			vim.cmd.edit(vim.fn.fnameescape(path))
			return
		end

		local ft = vim.filetype.match({ filename = path })
		if ft and ft ~= "" then
			vim.cmd.edit(vim.fn.fnameescape(path))
			return
		end

		local mime = vim.fn.system({ "file", "--mime-type", "-b", path }):gsub("%s+", "")
		if mime:match("^text/") or mime == "application/json" or mime == "application/xml" then
			vim.cmd.edit(vim.fn.fnameescape(path))
			return
		end

		vim.ui.open(path)
	end)
end

function bookmark.setup_commands()
	local map = lib.command

	map("BookmarkAddBuffer", function(path)
		if not is.int(path) then
			printf("Expected integer, got %s", path)
			return
		else
			bookmark.add_buffer(tonumber(path))
		end
	end, { desc = "Bookmark buffer", complete = "buffer", nargs = 1 })

	map("BookmarkAddBufferDir", function(path)
		if not is.int(path) then
			printf("Expected integer, got %s", path)
			return
		else
			bookmark.add_buffer_dir(tonumber(path))
		end
	end, { desc = "Bookmark buffer", complete = "buffer", nargs = 1 })

	map("BookmarkAddFile", function(path, _)
    bookmark.add(path)
	end, {
		desc = "Bookmark file",
		complete = "file",
		nargs = 1,
	})

	map("BookmarkAddDir", function(path, _)
    bookmark.add(path)
	end, {
		desc = "Bookmark directory",
		complete = "dir",
		nargs = 1,
	})
end

function bookmark.setup_keymaps()
	local map = lib.kbd.map
	map("n", "<C-x>bb", bookmark.open, { desc = "Explore bookmarks" })
	map("n", "<C-x>bl", bookmark.list, { desc = "List bookmarks" })
	map("n", "<C-x>ba", ":BookmarkAddBuffer 0<CR>", { desc = "Add buffer file to bookmarks" })
	map("n", "<C-x>bA", ":BookmarkAddBufferDir 0<CR>", { desc = "Add buffer directory to bookmarks" })
end

function bookmark.setup()
	bookmark.setup_commands()
	bookmark.setup_keymaps()
end

return lib
