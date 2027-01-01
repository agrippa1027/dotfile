return {
	{
		"alexpasmantier/hubbamax.nvim",
		lazy = true,
		opts = { transparent_background = true },
	},
	{ "LazyVim/LazyVim", opts = { colorscheme = "hubbamax" } },
	{
		"nvim-lualine/lualine.nvim",
		opts = {
			options = {
				section_separators = { left = "", right = "" },
				component_separators = { left = "│", right = "│" },
			},
		},
	},
	{ "folke/which-key.nvim", opts = { win = { border = "single" } } },
	{
		"folke/noice.nvim",
		opts = {
			views = {
				popup = { border = { style = "single" } },
				cmdline_popup = { border = { style = "single" } },
				cmdline_input = { border = { style = "single" } },
				cmdline_popupmenu = { border = { style = "single" } },
				confirm = { border = { style = "single" } },
				hover = { border = { style = "single" } },
			},
		},
	},
}
