-- Run with nvim --headless -i NONE -n '+luafile tests/completion.lua'
local cmp = require("cmp")
local api = vim.api
local row = "completionTest"
local suggestion = row .. "Candidate"

---@param keys string
local function press(keys)
  api.nvim_feedkeys(vim.keycode(keys), "mt", false)
end

---@param ready fun(): boolean
---@param next_step fun()
local function wait_for(ready, next_step)
  local deadline = vim.uv.now() + 2000
  local function poll()
    if ready() then
      next_step()
    elseif vim.uv.now() >= deadline then
      print("Unexpected buffer or completion state", vim.inspect(api.nvim_buf_get_lines(0, 0, -1, false)))
      vim.cmd.cquit()
    else
      vim.defer_fn(poll, 10)
    end
  end
  vim.defer_fn(poll, 10)
end

---@param select_item boolean
---@param key string
---@param expected string[]
---@param done fun()
local function check(select_item, key, expected, done)
  api.nvim_buf_set_lines(0, 0, -1, false, { suggestion, row .. ";tail" })
  api.nvim_win_set_cursor(0, { 2, #row })
  press("i")
  wait_for(function()
    return api.nvim_get_mode().mode == "i"
  end, function()
    press("<C-Space>")
    wait_for(cmp.visible, function()
      if select_item then
        press("<Tab>")
      end
      wait_for(function()
        return not select_item or cmp.get_selected_entry() ~= nil
      end, function()
        press(key)
        wait_for(function()
          return vim.deep_equal(api.nvim_buf_get_lines(0, 0, -1, false), expected)
        end, function()
          press("<Esc>")
          wait_for(function()
            return api.nvim_get_mode().mode == "n"
          end, done)
        end)
      end)
    end)
  end)
end

local split = { suggestion, row, ";tail" }
local accepted = { suggestion, suggestion .. ";tail" }
check(false, "<CR>", split, function()
  check(true, "<CR>", accepted, function()
    check(true, "<C-y>", accepted, function()
      print("Enter and explicit completion checks passed")
      vim.cmd("qa!")
    end)
  end)
end)
