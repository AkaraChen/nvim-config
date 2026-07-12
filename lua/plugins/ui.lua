local exclude_filetype = {
	'help',
	'startify',
	'dashboard',
	'packer',
	'neogitstatus',
	'Trouble',
	'alpha',
	'lir',
	'Outline',
	'spectre_panel',
	'toggleterm',
	'qf',
	'neo-tree',
}

local function get_neo_tree_selection()
	local state = require('neo-tree.sources.manager').get_state_for_window()
	if not (state and state.name == 'filesystem' and state.tree) then
		vim.notify('No filesystem node selected', vim.log.levels.WARN)
		return
	end

	local node = state.tree:get_node()
	if not (node and node.path) then
		vim.notify('No filesystem node selected', vim.log.levels.WARN)
		return
	end

	return state, node
end

local function copy_neo_tree_path(relative)
	local state, node = get_neo_tree_selection()
	if not node then
		return
	end

	local path = node.path
	if relative then
		path = vim.fs.relpath(state.path, path) or vim.fn.fnamemodify(path, ':.')
	end

	vim.fn.setreg('+', path)
	vim.notify('Copied path: ' .. path, vim.log.levels.INFO)
end

local function reveal_neo_tree_node_in_finder()
	local _, node = get_neo_tree_selection()
	if not node then
		return
	end

	vim.system({ 'open', '-R', node.path }, { text = true }, function(result)
		if result.code == 0 then
			return
		end

		vim.schedule(function()
			local message = vim.trim(result.stderr or '')
			vim.notify(message ~= '' and message or 'Failed to reveal path in Finder', vim.log.levels.ERROR)
		end)
	end)
end

local function setup_neo_tree_context_menu()
	vim.api.nvim_create_user_command('NeoTreeRevealInFinder', reveal_neo_tree_node_in_finder, {
		desc = 'Reveal selected Neo-tree node in Finder',
		force = true,
	})
	vim.api.nvim_create_user_command('NeoTreeCopyPath', function()
		copy_neo_tree_path(false)
	end, { desc = 'Copy selected Neo-tree node path', force = true })
	vim.api.nvim_create_user_command('NeoTreeCopyRelativePath', function()
		copy_neo_tree_path(true)
	end, { desc = 'Copy selected Neo-tree node relative path', force = true })

	pcall(vim.cmd, 'aunmenu ]NeoTreeContext')
	vim.cmd [[
		nnoremenu <silent> 10.10 ]NeoTreeContext.Reveal\ in\ Finder <Cmd>NeoTreeRevealInFinder<CR>
		nnoremenu <silent> 10.20 ]NeoTreeContext.-1- <Nop>
		nnoremenu <silent> 10.30 ]NeoTreeContext.Copy\ Path <Cmd>NeoTreeCopyPath<CR>
		nnoremenu <silent> 10.40 ]NeoTreeContext.Copy\ Relative\ Path <Cmd>NeoTreeCopyRelativePath<CR>
	]]
end

local logo = [[

      ___           ___           ___
     /\  \         /\__\         /\  \
    /::\  \       /:/  /        /::\  \
   /:/\:\  \     /:/__/        /:/\:\  \
  /::\~\:\  \   /::\__\____   /::\~\:\  \
 /:/\:\ \:\__\ /:/\:::::\__\ /:/\:\ \:\__\
 \/__\:\/:/  / \/_|:|~~|~    \/_|::\/:/  /
      \::/  /     |:|  |        |:|::/  /
      /:/  /      |:|  |        |:|\/__/
     /:/  /       |:|  |        |:|  |
     \/__/         \|__|         \|__|

]]

return {
	{
		'folke/noice.nvim',
		event = 'VeryLazy',
		opts = {
			routes = {
				{
					filter = {
						event = 'notify',
						find = 'No information available',
					},
					opts = { skip = true },
				},
			},
		},
		dependencies = {
			-- if you lazy-load any plugin below, make sure to add proper `module="..."` entries
			'MunifTanjim/nui.nvim',
			-- OPTIONAL:
			--   `nvim-notify` is only needed, if you want to use the notification view.
			--   If not available, we use `mini` as the fallback
			'rcarriga/nvim-notify',
		},
	},
	{
		'nvim-neo-tree/neo-tree.nvim',
		branch = 'v3.x',
		dependencies = {
			'nvim-lua/plenary.nvim',
			'nvim-tree/nvim-web-devicons', -- not strictly required, but recommended
			'MunifTanjim/nui.nvim',
		},
		config = function()
			setup_neo_tree_context_menu()
			require('neo-tree').setup {
				filesystem = {
					use_libuv_file_watcher = true,
					filtered_items = {
						visible = true,
						hide_dotfiles = false,
					},
				},
			}
			vim.cmd 'Neotree'
		end,
	},
	{
		'nvim-lualine/lualine.nvim',
		config = function()
			require('lualine').setup {
				options = {
					globalstatus = true,
					component_separators = {},
					section_separators = {},
				},
				extensions = {
					'neo-tree',
					'lazy',
					'trouble',
				},
			}
		end,
	},
	{
		'stevearc/dressing.nvim',
		event = 'VeryLazy',
	},
	{
		'nvim-telescope/telescope.nvim',
		dependencies = {
			'nvim-lua/plenary.nvim',
			{
				'nvim-telescope/telescope-fzf-native.nvim',
				build = 'make',
				cond = function()
					return vim.fn.executable 'make' == 1
				end,
			},
			{
				'nvim-telescope/telescope-live-grep-args.nvim',
				version = '^1.0.0',
			},
		},
		config = function()
			local telescope = require 'telescope'
			telescope.load_extension 'live_grep_args'
			pcall(telescope.load_extension, 'fzf')
		end,
	},
	{
		'yamatsum/nvim-cursorline',
		config = function()
			require('nvim-cursorline').setup {
				cursorline = {
					enable = true,
					timeout = 1000,
					number = false,
				},
				cursorword = {
					enable = true,
					min_length = 3,
					hl = { underline = true },
				},
			}
		end,
	},
	{
		'dstein64/nvim-scrollview',
		config = function()
			require('scrollview').setup {}
		end,
	},
	-- Breadcrumbs
	{
		'fgheng/winbar.nvim',
		config = function()
			require('winbar').setup {
				enabled = true,

				show_file_path = true,
				show_symbols = true,

				colors = {
					path = '', -- You can customize colors like #c946fd
					file_name = '',
					symbols = '',
				},

				icons = {
					file_icon_default = '',
					seperator = '>',
					editor_state = '●',
					lock_icon = '',
				},

				exclude_filetype = exclude_filetype,
			}
		end,
	},
	-- Indent guide
	{
		'lukas-reineke/indent-blankline.nvim',
		main = 'ibl',
		opts = {},
	},
	-- dashboard
	{
		'goolord/alpha-nvim',
		event = 'VimEnter',
		dependencies = { 'nvim-tree/nvim-web-devicons' },
		config = function()
			local dashboard = require 'alpha.themes.dashboard'

			local function get_greeting()
				local hour = os.date('*t').hour -- Gets the current hour

				if hour >= 6 and hour < 12 then
					return '  Good morning'
				elseif hour >= 12 and hour < 18 then
					return '  Good afternoon'
				else
					return '  Good night'
				end
			end
			local datetime = os.date '  %Y-%m-%d'
			local version = vim.version()
			local greeting = '  ' .. get_greeting()
			local nvim_version_info = '   v' .. version.major .. '.' .. version.minor .. '.' .. version.patch .. ' '

			local header_info = datetime .. greeting .. nvim_version_info

			dashboard.section.header.val = vim.split(logo, '\n')
			table.insert(dashboard.section.header.val, header_info)

			dashboard.section.buttons.val = {
				dashboard.button('f', ' ' .. ' Find file', ':Telescope find_files <CR>'),
				dashboard.button('r', ' ' .. ' Recent files', ':Telescope oldfiles <CR>'),
				dashboard.button('g', ' ' .. ' Find text', ':Telescope live_grep <CR>'),
				dashboard.button('l', '󰒲 ' .. ' Lazy', ':Lazy<CR>'),
				dashboard.button('q', ' ' .. ' Quit', ':qa<CR>'),
			}

			vim.api.nvim_create_autocmd('User', {
				pattern = 'LazyVimStarted',
				callback = function()
					local stats = require('lazy').stats()
					local ms = math.floor(stats.startuptime * 100) / 100
					dashboard.section.footer.val = '󱐌 Loaded ' .. stats.loaded .. ' plugins in ' .. ms .. 'ms'
					pcall(vim.cmd.AlphaRedraw)
				end,
			})

			require('alpha').setup(dashboard.config)
		end,
	},
	{
		'folke/trouble.nvim',
		cmd = 'Trouble',
		opts = {},
	},
	{
		'folke/todo-comments.nvim',
		event = { 'BufReadPost', 'BufNewFile' },
		dependencies = { 'nvim-lua/plenary.nvim', 'folke/trouble.nvim' },
		config = function()
			require('todo-comments').setup {}
		end,
	},
	{
		'rebelot/terminal.nvim',
		config = function()
			require('terminal').setup {}
		end,
	},
	{
		'VonHeikemen/searchbox.nvim',
		dependencies = {
			'MunifTanjim/nui.nvim',
		},
	},
	{
		'romgrk/barbar.nvim',
		dependencies = {
			'lewis6991/gitsigns.nvim', -- OPTIONAL: for git status
			'nvim-tree/nvim-web-devicons', -- OPTIONAL: for file icons
		},
		init = function()
			vim.g.barbar_auto_setup = false
		end,
		opts = {
			sidebar_filetypes = {
				['neo-tree'] = { event = 'BufWipeout', text = '󰈔 File' },
			},
			animation = false,
			exclude_ft = exclude_filetype,
			no_name_title = 'Blank',
		},
		config = function(_, opts)
			require('barbar').setup {
				sidebar_filetypes = opts.sidebar_filetypes,
				animation = opts.animation,
				exclude_ft = opts.exclude_ft,
				no_name_title = opts.no_name_title,
			}
		end,
	},
}
