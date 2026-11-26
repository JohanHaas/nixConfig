local harpoon = require("harpoon")

harpoon:setup()

local keymap = vim.keymap

-- mark files / open the list
keymap.set("n", "<Leader>a", function() harpoon:list():add() end, { desc = "Harpoon add file" })
keymap.set("n", "<Leader>e", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end, { desc = "Harpoon menu" })

-- jump to marked files
for i = 1, 4 do
    keymap.set("n", "<Leader>" .. i, function() harpoon:list():select(i) end, { desc = "Harpoon file " .. i })
end

-- cycle through marked files
keymap.set("n", "<Leader>j", function() harpoon:list():next() end, { desc = "Harpoon next file" })
keymap.set("n", "<Leader>k", function() harpoon:list():prev() end, { desc = "Harpoon previous file" })
