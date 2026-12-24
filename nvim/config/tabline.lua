local lib = package.user.lib
local tabline = {}
lib.tabline = tabline

function tabline.set_hl()
  local normal_hl = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  local normal_bg = normal_hl.bg

  vim.api.nvim_set_hl(0, "TabLineSel", {
    bg = normal_bg,
    bold = true,
  })

  vim.api.nvim_set_hl(0, "TabLineSelIndicator", {
    fg = "#89b4fa",
    bg = normal_bg,
    bold = true,
  })

  vim.api.nvim_set_hl(0, "TabLine", {
    bg = normal_bg,
    fg = "#6c7086",
  })

  vim.api.nvim_set_hl(0, "TabLineFill", {
    bg = normal_bg,
  })
end

function tabline.setup()
  local parts = {}
  local current = vim.fn.tabpagenr()
  local total = vim.fn.tabpagenr("$")

  for nr = 1, total do
    local is_sel = (nr == current)
    local base_hl = is_sel and "%#TabLineSel#" or "%#TabLine#"
    local indicator = is_sel and "%#TabLineSelIndicator#▎" or " "
    table.insert(parts, string.format("%%%dT%s %d %s%%T", nr, base_hl, nr, indicator))
  end

  table.insert(parts, "%#TabLineFill#")
  return table.concat(parts)
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("CustomTabLineHL", { clear = true }),
  callback = tabline.set_hl,
})

tabline.set_hl()
tabline.setup()

vim.o.tabline = "%!v:lua.package.user.lib.tabline.setup()"
