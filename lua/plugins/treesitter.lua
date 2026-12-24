---@type string[]
local parsers = { "lua", "python", "c", "cpp", "go", "markdown", "markdown_inline" }

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = function()
    if vim.fn.executable("tree-sitter") == 1 then
      require("nvim-treesitter").install(parsers):wait(300000)
    else
      vim.notify("Install tree-sitter-cli before running :Lazy build nvim-treesitter", vim.log.levels.WARN)
    end
  end,
  config = function()
    require("nvim-treesitter").setup({
      install_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "site"),
    })
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
      pattern = { "lua", "python", "c", "cpp", "go", "markdown" },
      callback = function(event)
        local lang = vim.treesitter.language.get_lang(event.match)
        if lang and vim.treesitter.language.add(lang) then
          vim.treesitter.start(event.buf, lang)
        end
      end,
    })
  end,
}
