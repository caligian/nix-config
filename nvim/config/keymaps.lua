local lib = package.user.lib
local list = lib.list
local nvim = lib.nvim
local buffer = lib.buffer
local fs = lib.fs
local project = lib.project
local feedkeys = vim.api.nvim_feedkeys
local replace_termcodes = vim.api.nvim_replace_termcodes
local map = lib.kbd.map
local T = require("telescope.builtin")
local buffers = T.buffers
local find_files = T.find_files
local file_browser = require("telescope").extensions.file_browser.file_browser
local Topts = package.user.config.plugins.telescope.defaults

local function make_opts(overrides)
	return lib.dict.merge(overrides, Topts)
end

local function insert_tab()
	local tab = replace_termcodes("<Tab>", true, false, true)
	feedkeys(tab, "n", false)
end

local function project_file_browser()
	local buf = buffer.current()
	local proj = project.find(buf)

	if proj then
		file_browser({ cwd = proj, depth = 2 })
	end
end

local function dir_file_browser()
	local buf = buffer.current()
	local dir = buffer.dirname(buf)
	if dir then
		file_browser({ cwd = dir, depth = 2 })
	end
end

local function project_find_files()
	local buf = buffer.current()
	local proj = project.find(buf)

	if proj then
		find_files({ cwd = proj, follow = true })
	end
end

local function dir_find_files()
	local buf = buffer.current()
	local dir = buffer.dirname(buf)
	if dir then
		find_files({ cwd = dir, follow = true })
	end
end

local project_buffers = function()
	local buf = buffer.current()
	if buffer.is_file(buf) then
		local dir = buffer.find_project_dir(buf)
		if dir then
			buffers(make_opts({ cwd = dir }))
		end
	end
end

local function dir_buffers()
	local buf = buffer.current()
	if buffer.is_file(buf) then
		local dir = buffer.dirname(buf)
		buffers(make_opts({ cwd = dir }))
	end
end

--- Diagnostics
package.user.lib.diagnostics = {}
local diagnostics = package.user.lib.diagnostics

---@param dtype? "d" | "p" | "b" (default: "b")
---@return function
function diagnostics.toggle(dtype)
	dtype = dtype or "b"
	return function()
		local f = require("telescope.builtin").diagnostics
		local bufnr = 0

		if not fs.is_file(buffer.get_name(bufnr)) then
			return
		elseif dtype == "b" then
			f({ bufnr = 0 })
		elseif dtype == "d" then
			f({ root_dir = buffer.dirname(bufnr) })
		else
			local proj = project.bfind(bufnr)
			if proj then
				f({ root_dir = proj })
			end
		end
	end
end

function diagnostics.disable(bufnr)
	vim.diagnostic.enable(false, { bufnr = bufnr or 0 })
end

function diagnostics.enable(bufnr)
	vim.diagnostic.enable(true, { bufnr = bufnr or 0 })
end

--- Inhibit <C-z>
map({ "n", "i", "v", "x", "s", "o", "c", "t" }, "<C-z>", "<Nop>", {
	desc = "Disable <C-z> suspend/hide",
	silent = true,
})

--- Emacs mappings
map("n", "<C-g>", ":noh<CR>", { desc = "Disable highlight" })
map("n", "<C-y>", '"+p', { desc = "Paste from clipboard" })
map("n", "<M-q>", "gqq", { desc = "Wrap lines" })
map("n", "<A-x>", ":Telescope commands<CR>", { desc = "Telescope commands" })
map("v", "<M-q>", "gq", { desc = "Wrap lines" })
map("v", "<M-w>", '"+y', { desc = "Copy to clipboard" })
map("v", "<A-x>", ":", { desc = "Telescope commands" })
map("i", "<A-x>", "<C-o>:'<,'>", { desc = "Run command on range" })
map("i", "<C-M-i>", insert_tab, { desc = "Insert indentation" })
map("i", "<C-v>", "<C-o>v", { desc = "Start visual mode" })
map("i", "<C-y>", '<C-o>"+p', { desc = "Paste from clipboard" })
map("i", "<M-q>", "<C-o>gqq", { desc = "Wrap lines" })
map("i", "<C-a>", "<Home>", { desc = "Start of line" })
map("i", "<C-e>", "<End>", { desc = "End of line" })
map("i", "<C-b>", "<Left>", { desc = "Goto character on left" })
map("i", "<C-f>", "<Right>", { desc = "Goto character on right" })
map("i", "<M-b>", "<C-o>B", { desc = "Goto previous word" })
map("i", "<M-f>", "<C-o>W", { desc = "Goto next word" })
map("i", "<C-p>", "<Up>", { desc = "Goto line above" })
map("i", "<C-n>", "<Down>", { desc = "Goto line below" })
map("i", "<C-d>", "<Del>", { desc = "Delete character backwards" })
map("i", "<M-d>", "<C-o>dW", { desc = "Delete word forwards" })
map("i", "<M-BS>", "<C-o>db", { desc = "Delete word backwards" })
map("i", "<M-k>", "<C-o>d$", { desc = "Delete everything from cursor to EOL" })

--- Window management
map("n", "<Space>ws", "<C-w><C-s>", { desc = "Split window horizontally" })
map("n", "<Space>wv", "<C-w><C-v>", { desc = "Split window verticallyy" })
map("n", "<Space>wo", "<C-w><C-o>", { desc = "Hide other windows" })
map("n", "<Space>wj", "<C-w><C-j>", { desc = "Go to window below" })
map("n", "<Space>wk", "<C-w><C-k>", { desc = "Go to window above" })
map("n", "<Space>wh", "<C-w><C-h>", { desc = "Go to window on left" })
map("n", "<Space>wl", "<C-w><C-l>", { desc = "Go to window on right" })
map("n", "<Space>wt", "<C-w>T", { desc = "Break out window into new tab" })

--- Tab management
map("n", "<Space>tt", ":tabnew<CR>", { desc = "Open a new tab" })
map("n", "<Space>tn", ":tabnext<CR>", { desc = "Go to next tab" })
map("n", "<Space>tp", ":tabprev<CR>", { desc = "Go to previous tab" })
map("n", "<Space>tk", ":tabclose<CR>", { desc = "Close current tab" })
map("n", "<Space>1", "1gt", { desc = "Go to tab 1" })
map("n", "<Space>2", "2gt", { desc = "Go to tab 2" })
map("n", "<Space>3", "3gt", { desc = "Go to tab 3" })
map("n", "<Space>4", "4gt", { desc = "Go to tab 4" })
map("n", "<Space>5", "5gt", { desc = "Go to tab 5" })
map("n", "<Space>6", "6gt", { desc = "Go to tab 6" })
map("n", "<Space>7", "7gt", { desc = "Go to tab 7" })
map("n", "<Space>8", "8gt", { desc = "Go to tab 8" })
map("n", "<Space>9", "9gt", { desc = "Go to tab 9" })

-- Buffer management
map("n", "<Space>bs", ":w! ")
map("n", "<Space>bS", "SudaWrite %<CR>", { desc = "sudo write buffer" })
map("n", "<Space>br", ":set nomodifiable<CR>", { desc = "RO" })
map("n", "<Space>bR", ":set modifiable<CR>", { desc = "RW" })
map("n", "<Space>by", ":! cat % <bar> wl-copy<CR>", { desc = "Copy buffer" })
map("n", "<Space>bp", ":bprev<CR>", { desc = "Previous buffer" })
map("n", "<Space>bn", ":bnext<CR>", { desc = "Next buffer" })
map("n", "<Space>bk", ":call HideWindowIfPossible()<CR>", { desc = "Hide buffer" })
map("n", "<Space>bq", ":call DeleteBufferWindowIfPossible()<CR>", { desc = "Delete buffer window" })
map("n", "<Space>bb", ":Telescope buffers<CR>", { desc = "Pick buffers" })
map("n", "<Space>bo", "<cmd>Outline<CR>", { desc = "Toggle Outline" })
map("n", "<Space>b/", function()
	require("telescope.builtin").live_grep({ grep_open_files = true, use_regex = true })
end, {
	desc = "Grep string in open buffers",
})

-- Lsp operations
map("n", "<Space>lr", ":Telescope lsp_references<CR>", { desc = "LSP references" })
map("n", "<Space>lR", ":lsp restart<CR>", { desc = "(re)Start LSP" })
map("n", "<Space>lq", ":lsp disable<CR>", { desc = "Stop LSP" })
map("n", "<Space>ll", ":lsp enable<CR>", { desc = "Start LSP" })
map("n", "<Space>ls", ":Telescope lsp_document_symbols<CR>", { desc = "Buffer symbols" })
map("n", "<Space>lS", ":Telescope lsp_dynamic_workspace_symbols<CR>", { desc = "Workspace symbols" })

--- File operations
map("n", "<Space>fs", ":w! %<CR>", { desc = "Save file" })
map("n", "<Space>fS", ":SudaWrite %<CR>", { desc = "Sudo write file" })
map("n", "<Space>fR", ":SudaRead ", { desc = "Sudo read file" })
map("n", "<Space>fg", ":Telescope git_files<CR>", { desc = "git ls-files" })
map("n", "<Space>fr", ":Telescope oldfiles<CR>", { desc = "Recent files" })

-- File neo-tree ops
map("n", "<Space>ff", function()
	local dir = buffer.dirname(0)
	if fs.is_dir(dir) then
		vim.cmd(":Neotree " .. dir)
	end
end, {
	desc = "Neotree in buffer directory",
})
map("n", "<Space>f.", function()
	local proj = project.find(0)
	vim.cmd(":botright Neotree " .. proj)
end, { desc = "Neotree in buffer project" })

-- File directory actions
map("n", "<Space>fdd", dir_find_files, { desc = "Find files in directory" })
map("n", "<Space>fdr", function()
	local dir = buffer.dirname()
	if dir and fs.is_dir(dir) then
		require("telescope.builtin").oldfiles({
			cwd = dir,
		})
	end
end, { desc = "Telescope oldfiles visited in buffer directory" })
map("n", "<Space>fd.", dir_file_browser, { desc = "File browser in file directory" })
map("n", "<Space>fda", nvim.touch_in_dir, { desc = "New file in buffer directory" })
map("n", "<Space>fd/", buffer.live_grep_d, { desc = "Live grep in buffer directory" })
map("n", "<Space>fdb", dir_buffers, { desc = "Select buffers in buffer directory" })
map("n", "<Space>,", dir_find_files, { desc = "Find files in project" })
map("n", "<C-b>", dir_buffers, { desc = "Select buffers in buffer directory" })

-- File project actions
map("n", "<Space>fpp", project_find_files, { desc = "Find files in project" })
map("n", "<Space>fp.", project_file_browser, { desc = "File browser in file project" })
map("n", "<Space>fpa", nvim.touch_in_project, { desc = "New file in buffer project" })
map("n", "<Space>fp/", buffer.live_grep_p, { desc = "Live grep in buffer project directory" })
map("n", "<Space>fpb", project_buffers, { desc = "Select buffers in buffer project" })
map("n", "<Space>fpr", function()
	local dir = project.find(buffer.current())
	if dir and fs.is_dir(dir) then
		require("telescope.builtin").oldfiles({ cwd = dir })
	end
end, { desc = "Telescope oldfiles visited in buffer project" })
map("n", "<Space>.", project_find_files, { desc = "Find files in project" })
map("n", "<C-p>", project_buffers, { desc = "Select buffers in buffer project" })
map("n", "<C-z>", function()
	local wins = vim.api.nvim_tabpage_list_wins(0)
	local bufs = list.map(wins, vim.api.nvim_win_get_buf)

	for i = 1, #bufs do
		if vim.bo[bufs[i]].filetype == "neo-tree" then
			vim.api.nvim_set_current_win(wins[i])
			return
		end
	end
end, { desc = "Focus on neotree" })

--- Git operations
map("n", "<Space>gg", ":botright Git<CR>", { desc = "Git browser" })
map("n", "<Space>gb", ":botright Git branch <bar> resize -5<CR>", { desc = "Git branches" })
map("n", "<Space>gl", ":botright Git log <bar> resize -5<CR>", { desc = "Show git log" })
map("n", "<Space>g?", ":botright Git status<CR>", { desc = "Git status" })
map("n", "<Space>gs", ":Git stage %<CR>", { desc = "Stage current buffer" })
map("n", "<Space>gf", ":Telescope git_files<CR>", { desc = "List tracked files" })
map("n", "<Space>gp", ":Git push<CR>", { desc = "Push changes using ssh" })
map("n", "<Space>gx", ":GDelete<CR>", { desc = "Remove buffer if tracked" })
map("n", "<Space>gX", ":GDelete!<CR>", { desc = "Force remove buffer if tracked" })

--- Misc
map("n", '<Space>"', ":Telescope registers<CR>", { desc = "Telescope registers" })
map("n", "<Space>/", ":Telescope grep_string<CR>", { desc = "Grep current workspace" })
map("n", "<Space>?", ":Telescope live_grep<CR>", { desc = "Live grep workspace" })
map("n", "<Space>'", ":Telescope marks<CR>", { desc = "Telescope marks" })
map("n", "<Space><Space>", ":Telescope resume<CR>", { desc = "Resume picker" })
map("n", "<Space>j", ":Telescope jumplist<CR>", { desc = "Telescope jumplist" })
map("n", "<Space>u", ":UndotreeToggle<CR>", { desc = "Telescope jumplist" })

--- Inspect
map("n", "<Space>hc", ":Telescope colorscheme<CR>", { desc = "Telescope themes" })
map("n", "<Space>ho", ":Telescope vim_options<CR>", { desc = "Telescope vim options" })
map("n", "<Space>hk", ":Telescope keymaps<CR>", { desc = "Telescope keymaps" })
map("n", "<Space>ha", ":Telescope autocommands<CR>", { desc = "Telescope autocmds" })
map("n", "<Space>hp", ":Telescope pickers<CR>", { desc = "Telescope pickers" })
map("n", "<Space>hr", ":Telescope registers<CR>", { desc = "Telescope registers" })
map("n", "<Space>hj", ":Telescope jumplist<CR>", { desc = "Telescope jumplist" })
map("n", "<Space>h:", ":Telescope command_history<CR>", { desc = "Telescope command history" })

--- Session management
map("n", "<Space>qq", ":confirm qa<CR>", { desc = "Exit neovim if all changes are saved" })
map("n", "<Space>qx", ":confirm xa<CR>", { desc = "Exit neovim after saving all changes" })
map("n", "<Space>qa", ":qa!<CR>", { desc = "Exit neovim unconditionally" })
map("n", "<Space>qX", ":xa!<CR>")

--- Terminal keybindings
map("t", "<esc>", "<C-\\><C-n>", { desc = "Normal mode" })

--- Simple diagnostics stuff
map("n", "<Space>db", diagnostics.toggle("b"), { desc = "Show diagnostics for buffer" })
map("n", "<Space>dd", diagnostics.toggle("d"), { desc = "Show diagnostics for buffer directory" })
map("n", "<Space>dp", diagnostics.toggle("p"), { desc = "Show diagnostics for buffer project" })
map("n", "<Space>dk", diagnostics.disable, { desc = "Disable diagnostics for buffer" })
map("n", "<Space>de", diagnostics.enable, { desc = "Enable diagnostics for buffer" })
map("n", "<A-k>", vim.diagnostic.open_float, { desc = "Float diagnostics at cursor" })

--- Help
map("n", "<Space>hb", function()
	if vim.o.background == "light" then
		vim.cmd([[ set bg=dark ]])
	else
		vim.cmd([[ set bg=light ]])
	end
end, { desc = "Toggle light/dark background" })
map("n", "<Space>hC", ":Themery<CR>", {
	desc = "Check out themes",
})

map("n", "<Space>hno", ":Neotree ~/.user/nixos<CR>", { desc = "Open ~/.user/nixos" })
map("n", "<Space>hnu", ":Neotree ~/.user<CR>", { desc = "Open ~/.user" })
map("n", "<Space>hnn", ":Neotree ~/.user/nvim<CR>", { desc = "Open ~/.user/nvim" })
map("n", "<Space>hns", ":Neotree ~/.user/sway<CR>", { desc = "Open ~/.user/sway" })
map("n", "<Space>hnf", ":Neotree ~/.user/foot<CR>", { desc = "Open ~/.user/foot" })
map("n", "<Space>hnp", ":Neotree ~/.user/nixos/pkgs<CR>", { desc = "Open ~/.user/nixos/pkgs" })
map("n", "<Space>hnm", ":Neotree ~/.user/nixos/systemd.nix<CR>", { desc = "Open ~/.user/nixos/systemd.nix" })

--- Navigate directory history
map("n", "<Space><BS>", function()
	local dir_history = package.user.state.dir_history
	local len = #dir_history

	if len == 0 then
		return
	end

	local dirs = list.select(dir_history, list.seq_along(dir_history))
	lib.select("Directory history", dirs, function(entries)
		if not entries then
			return
		end

		local entry = entries[1]
		local dir = entry.value

		if fs.is_dir(dir) then
			vim.cmd.edit(dir)
		end
	end)
end, {
	desc = "Navigate directory history",
})

map("n", "<C-e>", "<Nop>", { silent = true })
map("n", "<C-a>", "<Nop>", { silent = true })
map("n", "<C-c>", "<Nop>", { silent = true })
