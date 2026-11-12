local gitsigns = require("gitsigns")

gitsigns.setup({
    on_attach = function(bufnr)
        local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
        end

        -- jump between changes (centered on screen)
        local function center() vim.cmd("normal! zz") end
        map("n", "]c", function() gitsigns.nav_hunk("next", nil, center) end, "Next git change")
        map("n", "[c", function() gitsigns.nav_hunk("prev", nil, center) end, "Previous git change")

        -- inspect / undo changes
        map("n", "<Leader>hp", gitsigns.preview_hunk, "Preview git change")
        map("n", "<Leader>hr", gitsigns.reset_hunk, "Reset git change")
        map("n", "<Leader>hb", gitsigns.blame_line, "Blame line")
        map("n", "<Leader>hd", gitsigns.diffthis, "Diff file against git")
    end,
})
