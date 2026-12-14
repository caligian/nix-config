return function(ft)
	---@cast ft filetype
	local function set(vars)
		for var, value in pairs(vars) do
			vim.g["netrw_" .. var] = value
		end
	end

	set({
		sort_sequence = "[/]$,*",
		sort_by = "name",
		sort_direction = "normal",
		browse_split = "1",
		hide = 0,
		keepdir = 0,
		liststyle = 1,
		sizesetyle = "H",
		usetab = 1,
	})

	return ft
end
