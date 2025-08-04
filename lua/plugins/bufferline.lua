return {
      "akinsho/bufferline.nvim",
  version = "*",
  dependencies = {
    "nvim-tree/nvim-web-devicons",
    "neovim/nvim-lspconfig",
  },
  opts = {
    options = {
      mode = "tabs",
      diagnostics = "nvim_lsp",
      diagnostics_indicator = function(count, level)
        local icon = level:match("error") and " " or " "
        return icon .. count
      end,
      -- separator_style = "padded_slant",
      separator_style = { "", "" },
      color_icons = true,
      show_close_icon = false,
      always_show_bufferline = true,
      enforce_regular_tabs = true,
      tab_size = 22,
      max_name_length = 18,
      offsets = {
        {
          filetype = "NvimTree",
          text = "File",
          highlight = "Directory",
          text_align = "left",
          --  padding = 1,
        },
      },
    },
  },
  config = function(_, opts)
    require("bufferline").setup(opts)
    
    vim.keymap.set('n', '<leader>tn', ':tabnew<CR>', { desc = 'New Tab' })
    vim.keymap.set('n', '<leader>tc', ':tabclose<CR>', { desc = 'Close Tab' })
    vim.keymap.set('n', '<leader>to', ':tabonly<CR>', { desc = 'Close Other Tabs' })
    vim.keymap.set('n', '<leader>tm', ':tabmove', { desc = 'Move Tab' })

    -- A navigation between tabs
    vim.keymap.set('n', '<Tab>', ':tabnext<CR>', { desc = 'Next Tab' })
    vim.keymap.set('n', '<S-Tab>', ':tabprevious<CR>', { desc = 'Previous Tab' })

    for i = 1, 9 do
        vim.keymap.set('n', '<M-'..i..'>', function() vim.cmd('tabnext '..i) end, { desc = 'Go to Tab '..i })
    end
  end,
}
