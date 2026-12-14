return function(ft)
	vim.g.python_indent = {
		closed_paren_align_last_line = false,
		continue = "shiftwidth() * 2",
		disable_parentheses_indenting = false,
		nested_paren = "shiftwidth()",
		open_paren = "shiftwidth() * 2",
		searchpair_timeout = 150,
	}

	---@cast ft filetype
	ft:set_lsp_config("ruff", {
		init_options = {
			settings = {
				configuration = os.getenv("HOME") .. "/ruff.toml",
			},
		},
	})

	ft:set_lsp_config("jedi_language_server", {
		init_options = {
			workspace = {
				extraPaths = {
					os.getenv("HOME") .. "/Repos/common_utils/src",
				},
			},
		},
		settings = {
			workspace = {
				extraPaths = {
					os.getenv("HOME") .. "/Repos/common_utils/src",
				},
			},
		},
	})

	ft:set_repl_config("ipython3", {
		input = {
			file = {
				use = true,
				format = "%load -y %file\r\n",
			},
			cd = 'import os; os.chdir("%s")',
		},
	})
end
