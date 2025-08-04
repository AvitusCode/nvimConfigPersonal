return {
  "ray-x/lsp_signature.nvim",
  event = "VeryLazy",
  config = function()
    require("lsp_signature").setup({
      debug = false,
      bind = true,
      doc_lines = 10, 
      max_height = 12,
      max_width = 80,
      wrap = true,
      floating_window = true,
      floating_window_above_cur_line = true,
      hint_enable = true,
      hint_prefix = "🐼 ",
      hi_parameter = "LspSignatureActiveParameter",
      handler_opts = {
        border = "rounded"
      },
      always_trigger = true,
      transparency = 10,
      toggle_key = "<M-s>", -- Alt-S
      extra_trigger_chars = { "(", "," },
      zindex = 50,
      timer_interval = 100,
      fix_pos = false,
      close_timeout = 4000,
      hint_scheme = "Comment",
      select_signature_key = "<M-n>", -- Alt-n
    })

    vim.keymap.set("i", "<C-l>", function()
      require("lsp_signature").toggle_float_win()
    end, { silent = true, noremap = true })
  end
}
