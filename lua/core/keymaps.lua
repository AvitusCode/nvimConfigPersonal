-- define common options
local opts = {
    noremap = true,      -- non-recursive
    silent = true,       -- do not show message
}

-----------------
-- Normal mode --
-----------------

-- Hint: see `:h vim.map.set()`
-- Better window navigation
vim.keymap.set('n', '<C-h>', '<C-w>h', opts)
vim.keymap.set('n', '<C-j>', '<C-w>j', opts)
vim.keymap.set('n', '<C-k>', '<C-w>k', opts)
vim.keymap.set('n', '<C-l>', '<C-w>l', opts)

-- Resize with arrows
-- delta: 2 lines
vim.keymap.set('n', '<C-Up>', ':resize -2<CR>', opts)
vim.keymap.set('n', '<C-Down>', ':resize +2<CR>', opts)
vim.keymap.set('n', '<C-Left>', ':vertical resize -2<CR>', opts)
vim.keymap.set('n', '<C-Right>', ':vertical resize +2<CR>', opts)

-----------------
-- Visual mode --
-----------------

-- Hint: start visual mode with the same area as the previous area and the same mode
vim.keymap.set('v', '<', '<gv', opts)
vim.keymap.set('v', '>', '>gv', opts)

-- Neotree
-- vim.keymap.set('n', '<leader>n', ':Neotree float toggle focus<CR>', opts)
vim.keymap.set('n', '<C-n>', ':Neotree left toggle focus<CR>', opts)

vim.keymap.set('n', '<leader>ff', function()
    require('telescope.builtin').find_files({
    attach_mappings = function(_, map)
        map('i', '<C-t>', function(prompt_bufnr)
            local action_state = require('telescope.actions.state')
            local entry = action_state.get_selected_entry()
            require('telescope.actions').close(prompt_bufnr)
            vim.cmd('tabnew ' .. entry.path)
        end)
        return true
    end
    })
end, { desc = 'Find File (Tab)' })


vim.api.nvim_create_user_command("Hotkeys", function()
  require("core.hotkeys").open()
end, { desc = "Show the hotkey guide" })

vim.keymap.set("n", "<leader>?", "<Cmd>Hotkeys<CR>", { desc = "Show the hotkey guide" })
