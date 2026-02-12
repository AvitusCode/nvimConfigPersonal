-- Clipboard
vim.opt.clipboard = "unnamedplus"

--vim.g.clipboard = {
--  name = 'wl-clipboard',
--  copy = {
--    ['+'] = 'wl-copy --foreground --type text/plain',
--    ['*'] = 'wl-copy --foreground --type text/plain',
--  },
--  paste = {
--    ['+'] = 'wl-paste --no-newline',
--    ['*'] = 'wl-paste --no-newline',
--  },
--}

-- Indent Settings
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.smartindent = true

-- Line Numbers
vim.opt.number = true
vim.wo.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true

-- Fillchars
vim.opt.fillchars = {
    vert = "│",
    fold = "⠀",
    eob = " ", -- suppress ~ at EndOfBuffer
    -- diff = "⣿", -- alternatives = ⣿ ░ ─ ╱
    msgsep = "‾",
    foldopen = "▾",
    foldsep = "│",
    foldclose = "▸"
}

--vim.opt.colorcolumn = '80'
--vim.opt.scrolloff = 2

vim.cmd([[
    set foldmethod=expr
    set foldexpr=nvim_treesitter#foldexpr()
    set nofoldenable                     " Disable folding at startup.
]])

vim.opt.exrc = true

-- For change layout use i_CTRL_^
vim.opt.keymap = "russian-jcukenwin"
vim.opt.iminsert = 0
vim.opt.imsearch = 0
vim.cmd([[
    highlight lCursor guifg=NONE guibg=Cyan
]])

-- vim.opt.foldmethod = "expr"
-- vim.opt.foldexpr = "nvim_treesitter#foldexpr()"
-- vim.opt.nofoldenable = true

-- LSP config

vim.lsp.config('*', {
  capabilities = {
    textDocument = {
      semanticTokens = {
        multilineTokenSupport = true,
      }
    }
  },
  root_markers = { '.git' },
})

vim.lsp.config['jsonls'] = {
}

vim.lsp.config['neocmake'] = {
  cmd = { 'neocmakelsp', '--stdio' },
  filetypes = { 'cmake' },
  root_markers = { '.git', 'CMakeLists.txt' },
  single_file_support = true,
  init_options = {
    format = { enable = true },
    lint = { enable = true },
    scan_cmake_in_package = false,
    semantic_token = false
  }
}

-- gopls
vim.lsp.config['gopls'] = {
  cmd = { 'gopls', 'serve' },
  filetypes = { 'go', 'gomod' },
  root_markers = { 'go.work', 'go.mod', '.git' },
  settings = {
    gopls = {
      analyses = {
        unusedparams = true,
        unreachable = true,
        nilness = true,
        shadow = true
      },
      staticcheck = true,
      gofumpt = true,
      hints = {
        assignVariableTypes = true,
        compositeLiteralFields = true,
        constantValues = true,
        functionTypeParameters = true
      }
    }
  }
}

-- clangd
vim.lsp.config['clangd'] = {
  root_markers = { '.clangd', 'compile_commands.json' },
  filetypes = { 'c', 'cpp' }, 
  cmd = {
    'clangd',
    '--query-driver=/usr/bin/g++',
    '--background-index',
    '--clang-tidy'
  }
}

-- pyright
vim.lsp.config['pyright'] = {
  settings = {
    python = {
      analysis = {
        typeCheckingMode = 'basic'
      }
    }
  }
}

vim.lsp.enable('jsonls')
vim.lsp.enable('neocmake')
vim.lsp.enable('gopls')
vim.lsp.enable('clangd')
vim.lsp.enable('pyright')

vim.diagnostic.config({
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = ' ',
      [vim.diagnostic.severity.WARN] = ' ',
      [vim.diagnostic.severity.INFO] = ' ',
      [vim.diagnostic.severity.HINT] = '󰌵'
    }
  },
  virtual_text = false,
  -- virtual_lines = { current_line = 'only' }, -- New feature in 0.11 [citation:8]
  severity_sort = true,
  float = { border = 'double' }
})

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspConfig', {}),
  callback = function(ev)
    vim.bo[ev.buf].omnifunc = 'v:lua.vim.lsp.omnifunc'

    local opts = { buffer = ev.buf }
    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
    vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)
    vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, opts)
    vim.keymap.set('n', '<space>wa', vim.lsp.buf.add_workspace_folder, opts)
    vim.keymap.set('n', '<space>wr', vim.lsp.buf.remove_workspace_folder, opts)
    vim.keymap.set('n', '<space>wl', function()
      print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, opts)
    vim.keymap.set('n', '<space>D', vim.lsp.buf.type_definition, opts)
    vim.keymap.set('n', '<space>rn', vim.lsp.buf.rename, opts)
    vim.keymap.set({ 'n', 'v' }, '<space>ca', vim.lsp.buf.code_action, opts)
    vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
    -- vim.keymap.set('n', '<space>f', function()
    --   vim.lsp.buf.format { async = true }
    -- end, opts)
  end
})

local _border = 'double'
vim.lsp.handlers['textDocument/hover'] = vim.lsp.with(vim.lsp.handlers.hover, {
  border = _border
})
vim.lsp.handlers['textDocument/signatureHelp'] = vim.lsp.with(vim.lsp.handlers.signature_help, {
  border = _border
})

vim.keymap.set('n', '<space>i', vim.diagnostic.open_float)
vim.keymap.set('n', '[d', vim.diagnostic.goto_prev)
vim.keymap.set('n', ']d', vim.diagnostic.goto_next)
vim.keymap.set('n', '<space>q', vim.diagnostic.setloclist)
vim.keymap.set('n', '<F4>', ':ClangdSwitchSourceHeader<CR>')
