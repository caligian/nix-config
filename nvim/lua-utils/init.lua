if vim.g.loaded_lua_utils then
  return package.user.lib
else
  vim.g.loaded_lua_utils = true
end

lib = require 'lua-utils.type'
lib = require 'lua-utils.list'
lib = require 'lua-utils.dict'
lib = require 'lua-utils.fs'
lib = require 'lua-utils.set'
lib = require 'lua-utils.string'
lib = require 'lua-utils.template'

return lib
