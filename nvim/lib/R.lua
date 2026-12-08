vim.g.r_indent_align_args = 0

require("lib.definitions")
require("lib.buffer")
require("lib.project")
require("lib.nvim")

local lib = package.user.lib
lib.R = {}
local R = lib.R
local buffer = lib.buffer
local find_above = buffer.find_above_and_goto
local find_below = buffer.find_below_and_goto
local nvim = lib.nvim

local make_rhs = function(pattern, direction)
	if direction:match("%?") then
		return function()
			find_above(buffer.current(), pattern)
		end
	else
		return function()
			find_below(buffer.current(), pattern)
		end
	end
end

R.goto_prev_fn = make_rhs("function%(", "?")
R.goto_next_fn = make_rhs("function%(", "/")
R.goto_prev_var = make_rhs("<%- ", "?")
R.goto_next_var = make_rhs("<%- ", "/")

R.get = function()
	return vim.g.R_console_buffer
end

R.is_visible = function()
	local r_buf = R.get()
	if not r_buf or not vim.api.nvim_buf_is_valid(r_buf) then
		return nil
	end
	local winid = vim.fn.bufwinid(r_buf)
	return winid ~= -1 and winid or nil
end

R.hide = function()
	local winid = R.is_visible()
	if winid then
		vim.api.nvim_win_close(winid, true)
	end
end

R.is = function(buf)
	local name = vim.api.nvim_buf_get_name(buf)
	return name ~= "" and name:match("^term://") and name:match("%d+:R%s*$") ~= nil
end

R.exists = function()
	local existing = R.get()
	if existing and vim.api.nvim_buf_is_valid(existing) then
		return true
	end

	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if R.is(buf) then
			vim.keymap.set("n", "q", ":call HideWindowIfPossible()<CR>", { desc = "hide console buffer", buffer = buf })
			vim.keymap.set(
				"n",
				"<C-g>",
				":call HideWindowIfPossible()<CR>",
				{ desc = "hide console buffer", buffer = buf }
			)
			vim.keymap.set(
				"n",
				"Q",
				":call DeleteBufferWindowIfPossible()<CR>",
				{ desc = "Delete console buffer", buffer = buf }
			)
			vim.g.R_console_buffer = buf
			return true
		end
	end

	return false
end

R.find = function()
	local retries = 15
	local timeout = 100
	local timer = vim.uv.new_timer()

	local function stop()
		if timer and not timer:is_closing() then
			timer:stop()
			timer:close()
		end
		timer = nil
	end

	local function tick()
		if R.exists() then
			stop()
			return
		end

		retries = retries - 1
		if retries <= 0 then
			stop()
			return
		end

		timeout = math.floor(timeout * 1.5)
		timer:start(timeout, 0, vim.schedule_wrap(tick))
	end

	vim.schedule(tick)
end

R.split = function()
	local r_buf = R.get()
	if not r_buf or not vim.api.nvim_buf_is_valid(r_buf) then
		return
	end

	local winid = vim.fn.bufwinid(r_buf)
	if winid ~= -1 then
		vim.api.nvim_set_current_win(winid)
		return
	end

	vim.cmd("botright split | wincmd j | resize 15")
	vim.api.nvim_win_set_buf(0, r_buf)
end

R.vsplit = function()
	local r_buf = R.get()
	if not r_buf or not vim.api.nvim_buf_is_valid(r_buf) then
		return
	end

	local winid = vim.fn.bufwinid(r_buf)
	if winid ~= -1 then
		vim.api.nvim_set_current_win(winid)
		return
	end

	vim.cmd("botright vsplit | wincmd l")
	vim.api.nvim_win_set_buf(0, r_buf)
end

function R.run_shiny_app()
	local proj = lib.project.find(buffer.current(), {
		default = function()
			return "./"
		end,
	})
	local path

	if proj then
		path = paste0(proj, "/R/app.R")
		if is.file(path) then
			vim.cmd(paste0(":! Rscript ", path))
		else
			printf("%s does not exist yet", path)
		end
	end
end

R.snippets = {
  fu = [[
  function($1) {
    $2
  }
  ]],
  ["<-fu"] = [[
  $1 <- function($2) {
    $3
  }
  ]],
  ["=fu"] = [[
  $1 = function($2) {
    $3
  }
  ]],
  ["@export"] = "#' @export",
  ["@importFrom"] = "#' @importFrom ",
}

nvim.defsnippets({
	r = R.snippets,
})

return lib
