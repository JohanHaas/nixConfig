local capabilities = require('cmp_nvim_lsp').default_capabilities()

vim.lsp.config.rust_analyzer = {
    cmd = { 'rust-analyzer' },
    filetypes = { 'rust' },
    root_markers = { 'Cargo.toml', '.git' },
    capabilities = capabilities,
    settings = {
        ['rust-analyzer'] = {
            check = {
                command = 'clippy',
            },
        }
    }
}

vim.lsp.enable('rust_analyzer')
