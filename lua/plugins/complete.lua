return {
	{
		'mason-org/mason.nvim',
		opts = {},
	},
	{
		'neovim/nvim-lspconfig',
		dependencies = {
			'hrsh7th/cmp-nvim-lsp',
			'b0o/SchemaStore.nvim',
		},
	},
	{
		'mason-org/mason-lspconfig.nvim',
		opts = {
			ensure_installed = {
				'cssls',
				'html',
				'jsonls',
				'lua_ls',
				'tailwindcss',
				'ts_ls',
				'vue_ls',
			},
			automatic_enable = false,
		},
		dependencies = {
			'mason-org/mason.nvim',
			'neovim/nvim-lspconfig',
		},
	},
	{
		'hrsh7th/nvim-cmp',
		event = { 'InsertEnter', 'CmdlineEnter' },
		dependencies = {
			'hrsh7th/cmp-buffer',
			'hrsh7th/cmp-cmdline',
			'hrsh7th/cmp-path',
			'onsails/lspkind.nvim',
			'windwp/nvim-autopairs',
		},
		config = function()
			local cmp = require 'cmp'
			local lspkind = require 'lspkind'

			cmp.setup {
				snippet = {
					expand = function(args)
						vim.snippet.expand(args.body)
					end,
				},
				mapping = cmp.mapping.preset.insert {
					['<C-d>'] = cmp.mapping.scroll_docs(-4),
					['<C-f>'] = cmp.mapping.scroll_docs(4),
					['<C-Space>'] = cmp.mapping.complete(),
					['<C-e>'] = cmp.mapping.abort(),
					['<CR>'] = cmp.mapping.confirm {
						behavior = cmp.ConfirmBehavior.Replace,
						select = true,
					},
				},
				sources = cmp.config.sources({
					{ name = 'nvim_lsp' },
				}, {
					{ name = 'buffer' },
					{ name = 'path' },
				}),
				formatting = {
					format = lspkind.cmp_format { mode = 'symbol', maxwidth = 50 },
				},
			}

			cmp.setup.cmdline({ '/', '?' }, {
				mapping = cmp.mapping.preset.cmdline(),
				sources = {
					{ name = 'buffer' },
				},
			})

			cmp.setup.cmdline(':', {
				mapping = cmp.mapping.preset.cmdline(),
				sources = cmp.config.sources({
					{ name = 'path' },
				}, {
					{ name = 'cmdline' },
				}),
			})

			vim.opt.completeopt = { 'menu', 'menuone', 'noselect' }

			require('nvim-autopairs').setup()
			local cmp_autopairs = require 'nvim-autopairs.completion.cmp'
			cmp.event:on('confirm_done', cmp_autopairs.on_confirm_done())
		end,
	},
	{
		'github/copilot.vim',
		enabled = false,
	},
	{
		'lewis6991/gitsigns.nvim',
		event = { 'BufReadPre', 'BufNewFile' },
		opts = {},
	},
	{
		'nvimdev/lspsaga.nvim',
		opts = {},
		dependencies = {
			'nvim-tree/nvim-web-devicons',
			'nvim-treesitter/nvim-treesitter',
		},
	},
}
