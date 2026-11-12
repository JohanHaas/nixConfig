

local keymap = vim.keymap

keymap.set("n", "<Leader>n", function()
	if vim.bo.filetype == "neo-tree" then
		vim.cmd("wincmd l")
	else
		vim.cmd("wincmd h")
	end
end, { desc = "Toggle Focus Neo-tree / Code Window" })


vim.keymap.set({'n', 'v', 'i'}, '<Up>', '<Nop>')
vim.keymap.set({'n', 'v', 'i'}, '<Down>', '<Nop>')
vim.keymap.set({'n', 'v', 'i'}, '<Left>', '<Nop>')
vim.keymap.set({'n', 'v', 'i'}, '<Right>', '<Nop>')


-- jump between git merge/rebase conflicts
keymap.set("n", "]x", function()
	vim.fn.search("^<<<<<<< ", "W")
	vim.cmd("normal! zz")
end, { desc = "Next git conflict" })
keymap.set("n", "[x", function()
	vim.fn.search("^<<<<<<< ", "bW")
	vim.cmd("normal! zz")
end, { desc = "Previous git conflict" })


vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local opts = { buffer = args.buf }
		keymap.set("n", "K", function()
			vim.lsp.buf.hover({ border = "rounded" })
		end, vim.tbl_extend("force", opts, { desc = "LSP Hover" }))
		keymap.set({ "n", "i" }, "<C-k>", function()
			vim.lsp.buf.signature_help({ border = "rounded" })
		end, vim.tbl_extend("force", opts, { desc = "LSP Signature Help" }))
	end,
})


