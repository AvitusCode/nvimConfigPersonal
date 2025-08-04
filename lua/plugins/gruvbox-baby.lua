return {
    "luisiacc/gruvbox-baby", 
    branch = "main",

    config = function()
        local colors = require("gruvbox-baby.colors").config()
        -- vim.g.gruvbox_baby_function_style = "NONE"
        -- vim.g.gruvbox_baby_keyword_style = "italic"

        -- Each highlight group must follow the structure:
        -- ColorGroup = {fg = "foreground color", bg = "background_color", style = "some_style(:h attr-list)"}
        -- See also :h highlight-guifg
        -- Example:
        -- vim.g.gruvbox_baby_highlights = {Normal = {fg = "#123123", bg = "NONE", style="underline"}}

        -- Enable telescope theme
        vim.g.gruvbox_baby_telescope_theme = 1

         -- Enable transparent mode
        -- vim.g.gruvbox_baby_transparent_mode = 1
        vim.g.gruvbox_baby_background_color = "medium"  -- medium/soft/dark
        vim.g.gruvbox_baby_color_overrides = {
            comment = "#C3C837",  -- desert
            -- background = "#282828",
        }

        vim.g.gruvbox_baby_highlights = {
            Identifier = { fg = "#ebdbb2", bg = "NONE", style = "NONE" }, -- светло-бежевый
            Statement = { fg = colors.orange, bg = "NONE", style = "bold" }, -- ярко-красный
            Conditional = { fg = colors.orange, bg = "NONE", style = "bold" }, -- if/else
            Repeat = { fg = colors.orange, bg = "NONE", style = "bold" }, -- while/for
            Operator = { fg = colors.orange, bg = "NONE", style = "NONE" }, -- and/or
            Label = { fg = colors.orange, bg = "NONE", style = "NONE" }, -- case в switch
        --   Keyword = { fg = "#fb4934", bg = "NONE", style = "bold" }, -- другие ключевые слова
        }
    end
}
