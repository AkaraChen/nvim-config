vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

local map = vim.keymap.set
local global_modes = { 'n', 'i', 'x', 't' }

local function change_neovide_scale(multiplier)
	if not vim.g.neovide then
		return
	end

	local scale = (vim.g.neovide_scale_factor or 1) * multiplier
	vim.g.neovide_scale_factor = math.max(0.25, math.min(4, scale))
end

local function move_cursor_to_mouse()
	local mouse = vim.fn.getmousepos()
	if mouse.winid == 0 or mouse.line == 0 or mouse.column == 0 then
		return false
	end

	if not vim.api.nvim_win_is_valid(mouse.winid) then
		return false
	end

	local buffer = vim.api.nvim_win_get_buf(mouse.winid)
	local line = vim.api.nvim_buf_get_lines(buffer, mouse.line - 1, mouse.line, false)[1]
	if not line then
		return false
	end

	vim.api.nvim_set_current_win(mouse.winid)
	vim.api.nvim_win_set_cursor(mouse.winid, { mouse.line, math.min(mouse.column - 1, #line) })
	return true
end

local function at_mouse(callback)
	return function()
		if move_cursor_to_mouse() then
			callback()
		end
	end
end

local function open_context_menu_at_mouse()
	if not move_cursor_to_mouse() then
		return
	end

	local menu = vim.bo.filetype == 'neo-tree' and ']NeoTreeContext' or 'PopUp'
	local ok = pcall(vim.cmd, 'popup! ' .. menu)
	if not ok and menu ~= 'PopUp' then
		vim.cmd 'popup! PopUp'
	end
end

-- leader+space=telescope
map('n', '<leader>t', '<cmd>Telescope<cr>', { desc = 'Open Telescope' })

-- cmd+shift+p=command-palette
map(global_modes, '<D-P>', '<cmd>Telescope commands<cr>', { desc = 'Open command palette' })

-- leader+l=format
map('n', '<leader>l', function()
	vim.lsp.buf.format { async = true }
end, { desc = 'Format buffer' })

-- leader+shift+g=live-gref
map('n', '<leader><S-g>', function()
	require('telescope').extensions.live_grep_args.live_grep_args()
end, { desc = 'Live grep with arguments' })

-- leader+shift+ff=fuzzy-finder
map('n', '<leader><S-f>', '<cmd>Telescope find_files<cr>', { desc = 'Find files' })

-- leader+f=find-in-current-file
map('n', '<leader>f', '<cmd>SearchBoxIncSearch<cr>', { desc = 'Search current file' })

-- leader+r=recent-files
map('n', '<leader>r', '<cmd>Telescope oldfiles<cr>', { desc = 'Open recent files' })

-- leader+shift+r=replace-in-current-file
map('n', '<leader><S-r>', '<cmd>SearchBoxReplace<cr>', { desc = 'Replace in current file' })

-- leader+g=goto-definition
map('n', '<leader>g', vim.lsp.buf.definition, { desc = 'Go to definition' })

-- cmd+click=goto-definition-under-mouse
map('n', '<D-LeftMouse>', at_mouse(vim.lsp.buf.definition), {
	desc = 'Go to definition under mouse',
})

-- cmd+shift+click=find-references-under-mouse
map(
	'n',
	'<D-S-LeftMouse>',
	at_mouse(function()
		require('telescope.builtin').lsp_references()
	end),
	{ desc = 'Find references under mouse' }
)

-- cmd+option+click=open-definition-in-right-split
map(
	'n',
	'<D-M-LeftMouse>',
	at_mouse(function()
		local clients = vim.lsp.get_clients { bufnr = 0, method = 'textDocument/definition' }
		if #clients == 0 then
			vim.notify('No LSP definition provider for this buffer', vim.log.levels.INFO)
			return
		end

		vim.cmd 'rightbelow vsplit'
		require('telescope.builtin').lsp_definitions()
	end),
	{ desc = 'Open definition under mouse in right split' }
)

-- mouse-side-buttons=jump-list-navigation
map('n', '<X1Mouse>', '<C-o>', { desc = 'Go back' })
map('n', '<X2Mouse>', '<C-i>', { desc = 'Go forward' })
map('n', '<RightMouse>', open_context_menu_at_mouse, { desc = 'Open context menu' })

-- vscode-like-lsp-context-menu
vim.cmd [[
	silent! aunmenu PopUp.Show\ Diagnostics
	silent! aunmenu PopUp.Show\ All\ Diagnostics
	silent! aunmenu PopUp.Configure\ Diagnostics

	anoremenu <silent> 100.10 PopUp.LSP.Find\ References <Cmd>Telescope lsp_references<CR>
	anoremenu <silent> 100.20 PopUp.LSP.Go\ to\ Implementation <Cmd>Telescope lsp_implementations<CR>
	anoremenu <silent> 100.30 PopUp.LSP.Go\ to\ Type\ Definition <Cmd>Telescope lsp_type_definitions<CR>
	anoremenu <silent> 100.40 PopUp.LSP.Rename\ Symbol <Cmd>lua vim.lsp.buf.rename()<CR>
	anoremenu <silent> 100.50 PopUp.LSP.Code\ Action <Cmd>lua vim.lsp.buf.code_action()<CR>
]]

-- cmd+plus/minus-or-scroll=neovide-scale
local function zoom_in()
	change_neovide_scale(1.1)
end

local function zoom_out()
	change_neovide_scale(1 / 1.1)
end

map(global_modes, '<D-+>', zoom_in, { desc = 'Increase Neovide scale' })
map(global_modes, '<D-=>', zoom_in, { desc = 'Increase Neovide scale' })
map(global_modes, '<D-->', zoom_out, { desc = 'Decrease Neovide scale' })
map(global_modes, '<D-ScrollWheelUp>', zoom_in, { desc = 'Increase Neovide scale' })
map(global_modes, '<D-ScrollWheelDown>', zoom_out, { desc = 'Decrease Neovide scale' })

-- leader+k=lspsaga-hover-doc
map('n', '<leader>k', vim.lsp.buf.hover, { desc = 'Show hover documentation' })

-- leader+/=use Neovim's built-in commenting
map('n', '<leader>/', 'gcc', { desc = 'Toggle comment', remap = true })
map('x', '<leader>/', 'gc', { desc = 'Toggle comment', remap = true })
