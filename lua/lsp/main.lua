local capabilities = vim.lsp.protocol.make_client_capabilities()
local has_cmp, cmp_nvim_lsp = pcall(require, 'cmp_nvim_lsp')

if has_cmp then
	capabilities = cmp_nvim_lsp.default_capabilities(capabilities)
end

vim.lsp.config('*', {
	capabilities = capabilities,
})

vim.lsp.config('jsonls', {
	settings = {
		json = {
			schemas = require('schemastore').json.schemas(),
			validate = { enable = true },
		},
	},
})

vim.lsp.config('lua_ls', {
	settings = {
		Lua = {
			diagnostics = {
				globals = { 'vim' },
			},
			workspace = {
				checkThirdParty = false,
			},
		},
	},
})

vim.lsp.enable {
	'clangd',
	'cssls',
	'dartls',
	'gopls',
	'html',
	'jsonls',
	'lua_ls',
	'rust_analyzer',
	'tailwindcss',
	'ts_ls',
	'vue_ls',
}

local group = vim.api.nvim_create_augroup('LspAttach_inlayhints', { clear = true })
vim.api.nvim_create_autocmd('LspAttach', {
	group = group,
	callback = function(args)
		if not (args.data and args.data.client_id) then
			return
		end

		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if client and client:supports_method('textDocument/inlayHint', args.buf) then
			vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
		end
	end,
})
