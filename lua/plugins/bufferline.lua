return {
      "akinsho/bufferline.nvim",
  version = "*",
  dependencies = {
    "nvim-tree/nvim-web-devicons",
    "neovim/nvim-lspconfig",
    "famiu/bufdelete.nvim",
  },
  opts = {
    options = {
      mode = "buffers",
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
      enforce_regular_tabs = false,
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
      show_buffer_close_icons = true,
      show_duplicate_prefix = false,
      persist_buffer_sort = true,
      move_wraps_at_ends = true,
      sort_by = 'insert_after_current',
    },
  },
  config = function(_, opts)
    require("bufferline").setup(opts)

    local function safe_close_buffer()
      local bufs = vim.fn.getbufinfo({buflisted = 1})

      if #bufs > 1 then
        require('bufdelete').bufdelete(0, false)
      else
        vim.cmd('enew')
        require('bufdelete').bufdelete(bufs[1].bufnr, false)
        vim.notify("Created new buffer - prevented exit", vim.log.levels.INFO)
      end
    end

    vim.keymap.set('n', '<leader>tn', ':tabnew<CR>', { desc = 'New Tab' })
    vim.keymap.set('n', '<leader>tc', ':tabclose<CR>', { desc = 'Close Tab' })
    vim.keymap.set('n', '<leader>to', ':tabonly<CR>', { desc = 'Close Other Tabs' })
    vim.keymap.set('n', '<leader>tm', ':tabmove', { desc = 'Move Tab' })

    vim.keymap.set('n', '<leader>bn', ':bnext<CR>', { desc = 'Next buffer' })
    vim.keymap.set('n', '<leader>bp', ':bprevious<CR>', { desc = 'Previous buffer' })
    vim.keymap.set('n', '<leader>bd', safe_close_buffer, { desc = 'Close buffer' })
    vim.keymap.set('n', '<leader>bD', function()
        require('bufdelete').bufdelete(0, true)
    end, { desc = 'Force close buffer' })
    vim.keymap.set('n', '<leader>bo', ':BufOnly<CR>', { desc = 'Close other buffers' })

    vim.keymap.set('n', '<Tab>', ':bnext<CR>', { desc = 'Next buffer' })
    vim.keymap.set('n', '<S-Tab>', ':bprevious<CR>', { desc = 'Previous buffer' })

    for i = 1, 9 do
      vim.keymap.set('n', '<M-'..i..'>', function()
        vim.cmd('buffer ' .. i)
      end, { desc = 'Go to buffer '..i })
    end
  end,
}
