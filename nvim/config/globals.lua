vim.opt.clipboard = "unnamed,unnamedplus"
vim.o.smartcase = true
vim.o.ignorecase = true
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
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

local PATH = vim.env.PATH
local ADMIN_BIN_DIR = vim.env.ADMIN_BIN_DIR
local NVIM_BIN_DIR = vim.env.ADMIN_NVIM_DIR .. "/bin"

for _, bin in ipairs({ ADMIN_BIN_DIR, NVIM_BIN_DIR }) do
  if not string.find(PATH, bin, 1, true) then
    vim.env.PATH = vim.env.PATH .. ":" .. bin
  end
end
