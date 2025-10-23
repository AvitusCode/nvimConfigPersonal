
function SampleColor()
    local colors = require("gruvbox-baby.colors").config()

    -- vim.g.gruvbox_baby_color_overrides = {
    --
    -- }

    vim.cmd.colorscheme("gruvbox-baby")
end

function PlaceColor(color)
    color = color or "sample_color"

    if color == "sample_color" then
         SampleColor()
    else
        vim.cmd.colorscheme(color)
    end
end

PlaceColor("sample_color")
