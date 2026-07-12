local parsers = {
	'bash',
	'c',
	'cpp',
	'css',
	'dart',
	'go',
	'html',
	'javascript',
	'json',
	'lua',
	'markdown',
	'markdown_inline',
	'query',
	'rust',
	'tsx',
	'typescript',
	'vim',
	'vimdoc',
	'vue',
}

local filetypes = {
	'c',
	'cpp',
	'css',
	'dart',
	'go',
	'help',
	'html',
	'javascript',
	'javascriptreact',
	'json',
	'jsonc',
	'lua',
	'markdown',
	'query',
	'rust',
	'sh',
	'typescript',
	'typescriptreact',
	'vim',
	'vue',
}

return {
	{
		'nvim-treesitter/nvim-treesitter',
		branch = 'main',
		lazy = false,
		build = ':TSUpdate',
		init = function()
			if not vim.env.HOME then
				return
			end

			local cargo_bin = vim.fs.joinpath(vim.env.HOME, '.cargo', 'bin')
			local tree_sitter = vim.fs.joinpath(cargo_bin, 'tree-sitter')

			if vim.fn.executable(tree_sitter) == 1 then
				vim.env.PATH = cargo_bin .. ':' .. vim.env.PATH
			end
		end,
		config = function()
			require('nvim-treesitter').install(parsers)

			vim.api.nvim_create_autocmd('FileType', {
				pattern = filetypes,
				callback = function(args)
					pcall(vim.treesitter.start, args.buf)
				end,
			})
		end,
	},
	{
		'NvChad/nvim-colorizer.lua',
		opts = {},
	},
}
