local capabilities = require('cmp_nvim_lsp').default_capabilities()

vim.lsp.config.gopls = {
    cmd = { 'gopls' },
    filetypes = { 'go', 'gomod', 'gowork', 'gotmpl' },
    root_markers = { 'go.work', 'go.mod', '.git' },
    capabilities = capabilities,
    settings = {
        gopls = {
            gofumpt = true,
            staticcheck = true,
        }
    }
}

vim.lsp.enable('gopls')
