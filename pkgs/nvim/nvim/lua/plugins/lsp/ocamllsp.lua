local capabilities = require('cmp_nvim_lsp').default_capabilities()

vim.lsp.config.ocamllsp = {
    cmd = { 'ocamllsp' },
    filetypes = { 'ocaml', 'ocaml.menhir', 'ocaml.interface', 'ocaml.ocamllex', 'reason' },
    root_markers = { 'dune-project', 'dune-workspace', '.merlin', '.ocamlformat', '.git' },
    capabilities = capabilities,
}

vim.lsp.enable('ocamllsp')
