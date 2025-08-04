return {
     "lukas-reineke/indent-blankline.nvim",
     main = "ibl",
     ---@module "ibl"
     ---@type ibl.config
     event = "BufReadPost",
     opts = {
        indent = {
        char = "·",  -- You can replace it by (·, ▏, ┊ и т.д.)
        highlight = "IndentBlanklineIndent1",  -- Группа подсветки
      },
     scope = {
         enabled = false,
     },
     exclude = {
          filetypes = { "help", "alpha", "dashboard", "neo-tree", "Trouble", "lazy" },
         },
     },

     config = function(_, opts)
         vim.api.nvim_set_hl(0, "IndentBlanklineIndent1", { fg = "#665c54", nocombine = true })

         require("ibl").setup(opts)
     end
}
