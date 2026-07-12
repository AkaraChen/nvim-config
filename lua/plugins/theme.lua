return {
	{
		'zaldih/themery.nvim',
		config = function()
			require('themery').setup {
				themes = {
					'onedark',
					'catppuccin-latte',
					'catppuccin-frappe',
					'catppuccin-macchiato',
					'catppuccin-mocha',
				},
				livePreview = true,
			}

			if not vim.g.colors_name then
				vim.cmd 'colorscheme catppuccin-frappe'
			end
		end,
	},
	{
		'olimorris/onedarkpro.nvim',
		lazy = false,
		priority = 1000,
	},
	{
		'catppuccin/nvim',
		name = 'catppuccin',
		lazy = false,
		priority = 1000,
	},
}
