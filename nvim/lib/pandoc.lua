require("lib.keymap")
require("lib.picker")

local lib = package.user.lib
local map = lib.kbd.map

---@class PandocConverter
local pandoc = {
  filetype = {
    markdown = {"pdf", "latex", "docx", "html"},
  }
}

-- Map of display name -> { ext, args }
-- ext is the output extension passed to `-t`
local formats = {
	{ "Markdown (.md)", ext = "markdown", args = {} },
	{ "CommonMark (.md)", ext = "commonmark", args = {} },
	{ "GFM (.md)", ext = "gfm", args = {} },
	{ "HTML (.html)", ext = "html", args = {} },
	{ "HTML5 (.html)", ext = "html5", args = {} },
	{ "LaTeX (.tex)", ext = "latex", args = {} },
	{ "PDF via LaTeX (.pdf)", ext = "pdf", args = { "--pdf-engine=xelatex" } },
	{ "PDF via wkhtmltopdf", ext = "pdf", args = { "--pdf-engine=wkhtmltopdf" } },
	{ "Docx (.docx)", ext = "docx", args = {} },
	{ "ODT (.odt)", ext = "odt", args = {} },
	{ "reStructuredText (.rst)", ext = "rst", args = {} },
	{ "AsciiDoc (.adoc)", ext = "asciidoc", args = {} },
	{ "EPUB (.epub)", ext = "epub", args = {} },
	{ "RTF (.rtf)", ext = "rtf", args = {} },
	{ "Plain text (.txt)", ext = "plain", args = {} },
}

local function shell_quote(s)
	return "'" .. s:gsub("'", "'\\''") .. "'"
end

---@param opts? { input?: string, output_dir?: string, extra_args?: string[] }
function pandoc.convert(opts)
	opts = opts or {}

	local input = opts.input or vim.fn.expand("%:p")
	if input == "" or vim.fn.filereadable(input) == 0 then
		vim.notify("pandoc: current buffer is not a readable file", vim.log.levels.ERROR)
		return
	end

	local input_dir = vim.fn.fnamemodify(input, ":h")
	local input_stem = vim.fn.fnamemodify(input, ":t:r")
	local output_dir = opts.output_dir or input_dir
	local display_names = {}

	for i, f in ipairs(formats) do
		display_names[i] = f[1]
	end

	local function on_enter(entries)
		if not entries or #entries == 0 then
			return
		end

		local chosen_name = entries[1].value
		local chosen

		for _, f in ipairs(formats) do
			if f[1] == chosen_name then
				chosen = f
				break
			end
		end

		if not chosen then
			return
		end

		local out_path = string.format("%s/%s.%s", output_dir, input_stem, chosen.ext)
		local args = { "pandoc", shell_quote(input), "-o", shell_quote(out_path), "-t", chosen.ext }

		for _, a in ipairs(chosen.args) do
			table.insert(args, shell_quote(a))
		end

		for _, a in ipairs(opts.extra_args or {}) do
			table.insert(args, shell_quote(a))
		end

		local cmd = table.concat(args, " ")

		vim.notify("pandoc: " .. cmd, vim.log.levels.INFO)
		vim.system(args, { text = true }, function(res)
			vim.schedule(function()
				if res.code == 0 then
					vim.notify("pandoc: wrote " .. out_path, vim.log.levels.INFO)
				else
					vim.notify("pandoc failed (" .. res.code .. "):\n" .. (res.stderr or ""), vim.log.levels.ERROR)
				end
			end)
		end)
	end

	lib.select("Pandoc: convert to", display_names, on_enter, {
		entry_maker = function(name)
			return { display = name, ordinal = name, value = name }
		end,
	})
end

map("n", "<M-Space>cc", pandoc.convert, { desc = "Convert buffer using pandoc" })

return pandoc
