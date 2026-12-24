-- Run with clice on PATH and the full Neovim configuration.
local join = vim.fs.joinpath

---@param extension string
---@param expected string?
---@param database boolean?
local function check(extension, expected, database)
  local dir = vim.fn.tempname()
  vim.fn.mkdir(database and dir or join(dir, ".git"), "p")
  local file = join(dir, "test." .. extension)
  vim.fn.writefile({ "int value;" }, file)
  if database then
    vim.fn.mkdir(join(dir, "build"))
    vim.fn.writefile({ vim.json.encode({
      { directory = dir, file = file, arguments = { "g++", "-std=c++17", "-c", file } },
    }) }, join(dir, "build", "compile_commands.json"))
  end
  vim.cmd.edit(file)
  local client
  assert(vim.wait(5000, function()
    client = vim.lsp.get_clients({ bufnr = 0, name = "clice" })[1]
    return client ~= nil
  end), "clice did not attach")
  local response = assert(client:request_sync("clice/currentContext", { uri = vim.uri_from_bufnr(0) }, 5000, 0))
  local standard
  for _, arg in ipairs(response.result.command.arguments) do
    standard = arg:match("^%-std=(.*)") or standard
  end
  assert(standard == expected, vim.inspect(response.result.command))
  vim.fn.delete(dir, "rf")
end

check("cpp", "c++23")
check("hpp", "c++23")
check("c", nil)
check("cpp", "c++17", true)
print("C++ standard checks passed")
