--!nonstrict
-- Text measurement (recovered from the v3 bundle, Shared/Utils/Gui).
-- GetTextBoundsAsync yields and can fail for fonts that are still loading, so
-- a rough estimate is returned instead of an error.

local Env = require("@Shared/Utils/Env")

local TextService = Env.service("TextService")

local Gui = {}

function Gui.getTextSize(text: string, font: Font, textSize: number, width: number?): Vector2
    local ok, bounds = pcall(function()
        local params = Instance.new("GetTextBoundsParams")
        params.Text = text
        params.Font = font
        params.Size = textSize
        params.Width = width or 1000

        return TextService:GetTextBoundsAsync(params)
    end)

    if ok and typeof(bounds) == "Vector2" then
        return bounds
    end

    return Vector2.new(#text * textSize * 0.55, textSize)
end

return Gui
