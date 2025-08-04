return {
  'nvim-telescope/telescope.nvim',
  branch = 'master',
  dependencies = { 
    'nvim-lua/plenary.nvim', 
    { "nvim-telescope/telescope-live-grep-args.nvim", version = "^1.0.0" } 
  },

  config = function()
    local telescope = require("telescope")
    local builtin = require('telescope.builtin')
    local lga_actions = require("telescope-live-grep-args.actions")

    telescope.setup({
      defaults = {
        file_ignore_patterns = {
          "build/",
          "Debug/",
          "Build/"
        },
        mappings = {
          i = {
            ["<C-k>"] = lga_actions.quote_prompt(),
            ["<C-i>"] = lga_actions.quote_prompt({ postfix = " --iglob " }),
          },
        },
      },
      extensions = {
        live_grep_args = {
          auto_quoting = true,
          mappings = {
            i = {
              ["<C-k>"] = lga_actions.quote_prompt(),
              ["<C-i>"] = lga_actions.quote_prompt({ postfix = " --iglob " }),
            },
          },
        }
      }
    })

    telescope.load_extension("live_grep_args")

    vim.keymap.set("n", "<leader>fg", telescope.extensions.live_grep_args.live_grep_args)
    vim.keymap.set('n', '<leader>ff', builtin.find_files, {})
    vim.keymap.set('n', '<leader>fw', builtin.live_grep, {})
    vim.keymap.set('n', '<leader>fb', builtin.buffers, {})
    vim.keymap.set('v', '<leader>fv', builtin.grep_string, {})
    vim.keymap.set('n', '<leader>fh', builtin.help_tags, {})
    vim.keymap.set('n', '<leader>gb', builtin.git_branches, {})
    vim.keymap.set('n', '<leader>gc', builtin.git_commits, {})
    vim.keymap.set('n', '<leader>gs', builtin.git_status, {})
    vim.keymap.set('n', '<leader>ls', builtin.lsp_document_symbols, {})
    vim.keymap.set('n', '<leader>gr', builtin.lsp_references, {noremap = true, silent = true})
    vim.keymap.set('n', '<leader>gd', builtin.lsp_definitions, {noremap = true, silent = true})
  end
}
