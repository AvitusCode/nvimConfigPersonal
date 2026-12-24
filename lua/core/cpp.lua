local M = {}

---@param preference "auto"|"clice"|"clangd"
---@param has_clice boolean
---@param has_clangd boolean
---@return "clice"|"clangd"|nil
function M.select_server(preference, has_clice, has_clangd)
  vim.validate("cpp.server", preference, function(value)
    return value == "auto" or value == "clice" or value == "clangd"
  end, "auto, clice or clangd")
  if preference ~= "clangd" and has_clice then
    return "clice"
  end
  if has_clangd then
    return "clangd"
  end
end

---@param client vim.lsp.Client
---@param bufnr integer
local function attach(client, bufnr)
  vim.keymap.set("n", "<F4>", function()
    local win = vim.api.nvim_get_current_win()
    local function current()
      return vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == bufnr
    end

    local function open(uri)
      if not current() then
        return
      end
      if not uri or uri == vim.NIL or uri == "" then
        vim.notify("No matching source or header", vim.log.levels.INFO)
        return
      end
      vim.api.nvim_win_call(win, function()
        vim.cmd.edit(vim.fn.fnameescape(vim.uri_to_fname(uri)))
      end)
    end

    local method = client.name == "clice" and "clice/counterparts" or "textDocument/switchSourceHeader"
    client:request(method, { uri = vim.uri_from_bufnr(bufnr) }, function(err, result)
      if not current() then
        return
      end
      if err then
        vim.notify(err.message, vim.log.levels.WARN)
        return
      end
      if client.name == "clangd" or not result or result == vim.NIL then
        return open(result)
      end
      if result.preferred and result.preferred ~= vim.NIL then
        return open(result.preferred)
      end
      local candidates = result.candidates or {}
      if #candidates <= 1 then
        return open(candidates[1] and candidates[1].uri)
      end
      vim.ui.select(candidates, {
        prompt = "Open source or header",
        format_item = function(item)
          return vim.uri_to_fname(item.uri)
        end,
      }, function(choice)
        if choice then
          open(choice.uri)
        end
      end)
    end, bufnr)
  end, { buffer = bufnr, desc = "Switch C/C++ source and header" })
end

local build_files = {
  "compile_commands.json",
  "build/compile_commands.json",
  "compile_flags.txt",
  "clice.toml",
  ".clice/clice.toml",
  ".clice/clice.local.toml",
}

---@param dir string
---@return boolean
local function has_build_files(dir)
  for _, name in ipairs(build_files) do
    if vim.uv.fs_stat(vim.fs.joinpath(dir, name)) then
      return true
    end
  end
  return false
end

---@param bufnr integer
---@param on_dir fun(dir: string)
local function clice_root(bufnr, on_dir)
  local path = vim.api.nvim_buf_get_name(bufnr)
  for dir in vim.fs.parents(path) do
    if has_build_files(dir) or vim.uv.fs_stat(vim.fs.joinpath(dir, ".git")) then
      return on_dir(dir)
    end
  end
  on_dir(vim.fs.root(bufnr, "CMakeLists.txt") or vim.fs.dirname(path) or vim.fn.getcwd())
end

-- clice replaces file-based rules with editor rules. Leave configured projects alone.
---@param params lsp.InitializeParams
---@param config vim.lsp.ClientConfig
local function clice_defaults(params, config)
  local root = config.root_dir
  local user_config = vim.fs.joinpath(vim.fs.dirname(vim.fn.stdpath("config")), "clice", "clice.toml")
  if not root or params.initializationOptions or vim.uv.fs_stat(user_config) or has_build_files(root) then
    return
  end
  -- clice also discovers databases in immediate subdirectories (e.g. build/).
  for name, kind in vim.fs.dir(root) do
    if (kind == "directory" or kind == "link")
      and vim.uv.fs_stat(vim.fs.joinpath(root, name, "compile_commands.json"))
    then
      return
    end
  end
  params.initializationOptions = {
    rules = {
      {
        patterns = { "**/*.{cpp,cc,cxx,C,cppm,ixx,hpp,hh,hxx,h,inl,tpp}" },
        remove = { "-std=c++20" },
        append = { "-std=c++23" },
      },
    },
  }
end

---@param config CppConfig
function M.setup(config)
  local server = M.select_server(config.server, vim.fn.executable("clice") == 1, vim.fn.executable("clangd") == 1)
  vim.lsp.config.clice = {
    cmd = { "clice", "serve" },
    cmd_env = { CLICE_LOG_LEVEL = "warn" },
    root_dir = clice_root,
    before_init = clice_defaults,
    filetypes = { "c", "cpp" },
    on_attach = attach,
  }
  vim.lsp.config.clangd = {
    cmd = {
      "clangd",
      "--query-driver=/usr/bin/g++",
      "--background-index",
      "--clang-tidy",
      "--header-insertion=never",
    },
    root_markers = { ".clangd", "compile_commands.json", ".git" },
    filetypes = { "c", "cpp" },
    init_options = { fallbackFlags = { "-std=c++23" } },
    on_attach = attach,
  }

  for _, name in ipairs({ "clice", "clangd" }) do
    if name ~= server and vim.lsp.is_enabled(name) then
      vim.lsp.enable(name, false)
    end
  end
  if server then
    if config.server == "clice" and server == "clangd" then
      vim.notify("clice is unavailable. Using clangd.", vim.log.levels.WARN)
    end
    vim.lsp.enable(server)
  elseif config.server ~= "auto" then
    vim.notify("No executable for the selected C/C++ server", vim.log.levels.WARN)
  end
end

return M
