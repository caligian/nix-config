return function(ft)
	require("lib.buffer")
	local lib = require("lib.R")
	local R = lib.R

	---@cast ft filetype
	ft:set_opts({ shiftwidth = 2, tabstop = 2, expandtab = true })
	ft:set_vars({ r_indent_align_args = 1 })

	ft:map("n", "<Space>rr", function()
		require("r.run").start_R("R")
		R.find()
	end, "R.nvim: Start R console")

	ft:map("n", "<Space>rs", function()
		require("r.run").start_R("R")
	end, "R.nvim: Start / Show R console")

	ft:map("n", "<Space>rs", R.split, "R.nvim: Start / Show R console")

	ft:map("n", "<Space>rv", R.vsplit, "R.nvim: Start / Show R console")

	ft:map("n", "<Space>rk", R.hide, "R.nvim: Hide R console window")

	ft:map("n", "<Space>rq", function()
		require("r.run").quit_R("nosave")
	end, "R.nvim: Quit R console")

	ft:map("n", "<Space>re", function()
		require("r.send").line(false)
	end, "R.nvim: Send line")

	ft:map("v", "<Space>re", function()
		require("r.send").selection(false)
	end, "R.nvim: Send region")

	ft:map("n", "<Space>ra", R.run_shiny_app, { desc = "Run shiny app at project R/app.R" })

	ft:map("n", "<Space>r!", ":! Rscript %", { desc = "Run current file with Rscript" })

	ft:map("n", "<Space>rb", function()
		require("r.send").source_file("echo")
	end, "R.nvim: Send buffer")

	ft:map({ "n", "i" }, "<C-l>", function()
		require("r.send").cmd("devtools::load_all()\ndevtools::document()")
	end, { desc = "devtools::load_all() && devtools::document()" })

	ft:map({ "n", "i" }, "<C-M-l>", function()
		require("r.send").cmd("devtools::load_all()\ndevtools::document()\nmain()")
	end, { desc = "devtools::load_all() && devtools::document() && main()" })

	ft:map({ "n", "i" }, "<C-c><C-c>", function()
		require("r.send").cmd("")
	end, { desc = "<C-c>" })

	ft:map("n", "<Space>r.", function()
		require("r.send").cmd('setwd("' .. vim.fn.getcwd():gsub("\\", "/") .. '")')
	end, "R.nvim: Set working directory to current cwd")

	ft:map({ "n", "i" }, "<C-M-f>", R.goto_next_fn, { desc = "Goto next function definition" })
	ft:map({ "n", "i" }, "<C-M-b>", R.goto_prev_fn, { desc = "Goto previous function definition" })
	ft:map({ "n", "i" }, "<M-f>", R.goto_next_var, { desc = "Goto previous definition" })
	ft:map({ "n", "i" }, "<M-b>", R.goto_prev_var, { desc = "Goto next definition" })
	ft:on(function(buf, _)
		pcall(function()
			vim.keymap.del("i", "\\", { buffer = buf })
		end)
	end)
end
