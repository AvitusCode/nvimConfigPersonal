return {

    "mhartington/formatter.nvim",

    config = function()
        local util = require("formatter.util")

        local function find_project_root()
            local current_file = util.get_current_buffer_file_path()
            if not current_file or current_file == "" then
                return nil
            end

            local root_files = { '.clang-format', '.git', 'Makefile', 'CMakeLists.txt' }
            local path = current_file
            while path ~= "/" do
                path = vim.fn.fnamemodify(path, ":h")
                for _, file in ipairs(root_files) do
                    local file_path = path .. "/" .. file
                    if vim.fn.filereadable(file_path) == 1 or vim.fn.isdirectory(file_path) == 1 then
                        return path
                    end
                end
            end
            return nil
        end

        local function clang_format()
            local root = find_project_root()

            if root and vim.fn.filereadable(root .. '/.clang-format') == 1 then
                return {
                    exe = "clang-format",
                    args = { "--style=file", "--assume-filename=" .. root .. "/.clang-format" },
                    stdin = true
                }
            else
                return {
                    exe = "clang-format",
                    args = {
                        "--style=file",
                        "--assume-filename=" .. os.getenv("HOME") .. "/.config/clang-format/.clang-format",
                        "--fallback-style=none"
                    },
                    stdin = true
                }
            end
        end

-- Provides the Format, FormatWrite, FormatLock, and FormatWriteLock commands
require("formatter").setup({
    -- Enable or disable logging
    logging = false,
    -- Set the log level
    log_level = vim.log.levels.WARN,
    -- All formatter configurations are opt-in
    filetype = {
        lua = {
            require("formatter.filetypes.lua").stylua,
        },

        c = { clang_format },
        cpp = { clang_format },
        h = { clang_format },
        hpp = { clang_format },
        objc = { clang_format },
        objcpp = { clang_format },

        cmake = {
            require("formatter.filetypes.cmake").cmakeformat,
        },

        python = {
            require("formatter.filetypes.python").black,
        },

        -- Use the special "*" filetype for defining formatter configurations on
        -- any filetype
        ["*"] = {
            -- "formatter.filetypes.any" defines default configurations for any
            -- filetype
            require("formatter.filetypes.any").remove_trailing_whitespace,
        },
    },
})

        local augroup = vim.api.nvim_create_augroup
        local autocmd = vim.api.nvim_create_autocmd
        augroup("__formatter__", { clear = true })
        autocmd("BufWritePost", {
            group = "__formatter__",
            command = ":FormatWrite",
        })
    end,
}
