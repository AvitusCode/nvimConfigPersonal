local M = {}

function M.smart_close()
    local bufs = vim.fn.getbufinfo({ buflisted = 1 })
    local current_buf = vim.api.nvim_get_current_buf()

    if #bufs <= 1 then
        vim.cmd('hide')
        vim.notify("Last buffer - hidden instead of closed", vim.log.levels.INFO)
        return
    end

    if vim.bo.modified then
        local choice = vim.fn.confirm("Save changes before closing?", "&Yes\n&No\n&Cancel", 1)
        if choice == 1 then
            vim.cmd('w')
            vim.cmd('bd')
        elseif choice == 2 then
            vim.cmd('bd!')
        end
    else
        vim.cmd('bd')
    end
end

function M.close_and_switch(direction)
    direction = direction or "next" -- "next" or "prev"
    local bufs = vim.fn.getbufinfo({ buflisted = 1 })

    if #bufs <= 1 then
        M.smart_close()
        return
    end

    local current_bufnr = vim.api.nvim_get_current_buf()

    local target_bufnr
    for i, buf in ipairs(bufs) do
        if buf.bufnr == current_bufnr then
            if direction == "next" then
                target_bufnr = bufs[i % #bufs + 1].bufnr
            else
                target_bufnr = bufs[(i - 2) % #bufs + 1].bufnr
            end
            break
        end
    end

    if target_bufnr then
        vim.cmd('buffer ' .. target_bufnr)
        vim.cmd('bdelete ' .. current_bufnr)
    else
        M.smart_close()
    end
end

return M
