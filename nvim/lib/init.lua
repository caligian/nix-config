if vim.g.loaded_nvim_config then
  return
else
  vim.g.loaded_nvim_config = true
end

require('lib.definitions')
require('lib.filetype')
require('lib.autocmd')
require('lib.keymap')
require('lib.nvim')
require('lib.project')
require('lib.repl')
require('lib.shell')
require('lib.terminal')
require('lib.timer')
require('lib.buffer')
require('lib.command')
require("lib.keymap")
require("lib.picker")
require("lib.autocmd")
require("lib.shell")
require("lib.repl")
require("lib.bookmarks")
require("lib.nvim")
require("lib.guifont")
require('lib.pandoc')

local function safe_require(s)
  local ok, msg = pcall(require, s)
  if not ok then
    print(msg)
  else
    return msg
  end
end

safe_require('config.globals')
safe_require('config.tabline')
safe_require('config.keymaps')
safe_require('config.autocmds')
safe_require('config.commands')

local lib = package.user.lib
local autocmd = lib.autocmd
local project = lib.project
local shell = lib.shell
local repl = lib.repl
local filetype = lib.filetype
local bookmark = lib.bookmark
local nvim = lib.nvim
local guifont = lib.guifont

project.setup()
shell.setup()
repl.setup()
filetype.setup()
bookmark.setup()
nvim.setup()
guifont.setup()

require("themery").setup({
  themes = lib.list.filter(vim.fn.getcompletion("", "color"), is.string),
})

autocmd("ColorScheme", function ()
  local groups = {
    "LineNr",
    "LineNrAbove",
    "LineNrBelow",
    "CursorLineNr",
    "SignColumn",
    "FoldColumn",
    "EndOfBuffer",
  }

  for _, name in ipairs(groups) do
    vim.o.background = "dark"
    local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
    hl.bg = nil
    hl.ctermbg = nil
    vim.api.nvim_set_hl(0, name, hl)
  end
end,
{
  desc = "Clear gutter color",
  pattern = "*",
})

local dir = vim.env.ADMIN_NVIM_DIR .. "/config/plugins"
local fs = lib.fs
local list = lib.list
local files = fs.glob(string.format("%s/*.lua", dir))

list.each(files, function(filename)
  local file = fs.basename(filename)
  file = string.gsub(file, "%.lua$", "")
  safe_require(string.format("config.plugins.%s", file))
end)
