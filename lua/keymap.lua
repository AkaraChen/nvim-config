vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

local map = vim.keymap.set

-- leader+space=telescope
map('n', '<leader>t', '<cmd>Telescope<cr>', { desc = 'Open Telescope' })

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
map('n', '<D-LeftMouse>', '<LeftMouse><cmd>lua vim.lsp.buf.definition()<cr>', {
	desc = 'Go to definition under mouse',
})

-- leader+k=lspsaga-hover-doc
map('n', '<leader>k', vim.lsp.buf.hover, { desc = 'Show hover documentation' })

-- leader+/=use Neovim's built-in commenting
map('n', '<leader>/', 'gcc', { desc = 'Toggle comment', remap = true })
map('x', '<leader>/', 'gc', { desc = 'Toggle comment', remap = true })
