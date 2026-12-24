local capabilities = require("cmp_nvim_lsp").default_capabilities()
vim.lsp.config("*", {
  capabilities = vim.tbl_deep_extend("force", capabilities, {
    textDocument = {
      semanticTokens = {
        multilineTokenSupport = true,
      }
    }
  }),
  root_markers = { ".git" },
})

vim.lsp.config["jsonls"] = {
  cmd = { "vscode-json-language-server", "--stdio" },
  filetypes = { "json", "jsonc" },
}

vim.lsp.config["neocmake"] = {
  cmd = { "neocmakelsp", "--stdio" },
  filetypes = { "cmake" },
  root_markers = { ".git", "CMakeLists.txt" },
  init_options = {
    format = { enable = true },
    lint = { enable = true },
    scan_cmake_in_package = false,
    semantic_token = false
  }
}

-- gopls
vim.lsp.config["gopls"] = {
  cmd = { "gopls", "serve" },
  filetypes = { "go", "gomod" },
  root_markers = { "go.work", "go.mod", ".git" },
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

---@param client vim.lsp.Client
---@param bufnr integer
local function attach_clangd(client, bufnr)
  vim.keymap.set("n", "<F4>", function()
    local win = vim.api.nvim_get_current_win()
    local params = vim.lsp.util.make_text_document_params(bufnr)
    client:request("textDocument/switchSourceHeader", params, function(err, uri)
      if not vim.api.nvim_win_is_valid(win) or vim.api.nvim_win_get_buf(win) ~= bufnr then
        return
      end
      if err or not uri or uri == "" then
        vim.notify(err and err.message or "No matching source or header", vim.log.levels.WARN)
        return
      end
      vim.api.nvim_win_call(win, function()
        vim.cmd.edit(vim.fn.fnameescape(vim.uri_to_fname(uri)))
      end)
    end, bufnr)
  end, { buffer = bufnr, desc = "Switch C/C++ source and header" })
end

vim.lsp.config["clangd"] = {
  on_attach = attach_clangd,
  root_markers = { ".clangd", "compile_commands.json" },
  filetypes = { "c", "cpp" },
  cmd = {
    "clangd",
    "--query-driver=/usr/bin/g++",
    "--background-index",
    "--clang-tidy",
    "--header-insertion=never"
  },
  init_options = {
    fallbackFlags = { "-std=c++23" }
  }
}

-- pyright
vim.lsp.config["pyright"] = {
  cmd = { "pyright-langserver", "--stdio" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "pyrightconfig.json", ".git" },
  settings = {
    python = {
      analysis = {
        typeCheckingMode = "basic"
      }
    }
  }
}

-- Optional servers can be installed independently.
for _, name in ipairs({ "jsonls", "neocmake", "gopls", "clangd", "pyright" }) do
  if vim.fn.executable(vim.lsp.config[name].cmd[1]) == 1 then
    vim.lsp.enable(name)
  end
end

vim.diagnostic.config({
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.INFO] = " ",
      [vim.diagnostic.severity.HINT] = "󰌵"
    }
  },
  virtual_text = false,
  severity_sort = true,
  float = { border = "double" }
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
  callback = function(ev)
    vim.bo[ev.buf].omnifunc = "v:lua.vim.lsp.omnifunc"

    local opts = { buffer = ev.buf }
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "K", function()
      vim.lsp.buf.hover({ border = "double" })
    end, opts)
    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
    vim.keymap.set("n", "<C-k>", function()
      vim.lsp.buf.signature_help({ border = "double" })
    end, opts)
    vim.keymap.set("n", "<space>wa", vim.lsp.buf.add_workspace_folder, opts)
    vim.keymap.set("n", "<space>wr", vim.lsp.buf.remove_workspace_folder, opts)
    vim.keymap.set("n", "<space>wl", function()
      print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, opts)
    vim.keymap.set("n", "<space>D", vim.lsp.buf.type_definition, opts)
    vim.keymap.set("n", "<space>rn", vim.lsp.buf.rename, opts)
    vim.keymap.set({ "n", "v" }, "<space>ca", vim.lsp.buf.code_action, opts)
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
  end
})

vim.keymap.set("n", "<space>i", vim.diagnostic.open_float)
vim.keymap.set("n", "[d", function()
  vim.diagnostic.jump({ count = -1, float = true })
end)
vim.keymap.set("n", "]d", function()
  vim.diagnostic.jump({ count = 1, float = true })
end)
vim.keymap.set("n", "<space>q", vim.diagnostic.setloclist)
