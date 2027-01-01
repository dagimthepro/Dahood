--!nonstrict
-- Instance factory that resolves menu fonts/icons and links theme colours
-- (from v3 Builder/ThemedInstances).
--
-- Fixed from v3: a missing custom font raised an error, so the whole menu
-- failed whenever the downloaded fonts were absent. Missing fonts now fall back
-- to built-in Gotham faces and missing icons to an empty image.
-- Added: themeProperty may be a list, for instances that need several links
-- (for example a TextBox's text and placeholder colours).

local AssetsManager = require("@Loader/Services/Assets/AssetsManager")
local ThemeService = require("@Menu/Services/Theme/ThemeService")
local Instances = require("@Shared/Utils/Instances")

local FALLBACK_FONTS = {
    ["Menu-Semibold"] = Font.fromEnum(Enum.Font.GothamMedium),
    ["Menu-Bold"] = Font.fromEnum(Enum.Font.GothamBold),
}

local DEFAULT_FONT = Font.fromEnum(Enum.Font.Gotham)

local ThemedInstances = {}

function ThemedInstances.resolveFont(name: string): Font
    return AssetsManager.getFont(name) or FALLBACK_FONTS[name] or DEFAULT_FONT
end

function ThemedInstances.createInstance(
    className: string,
    properties: { [string]: any },
    parent: Instance?,
    themeProperty: (string | { string })?
): any
    local image = properties.Image
    if type(image) == "string" and image ~= "" and not string.find(image, "://", 1, true) then
        properties.Image = AssetsManager.getImage(image) or ""
    end

    local fontFace = properties.FontFace
    if type(fontFace) == "string" then
        properties.FontFace = ThemedInstances.resolveFont(fontFace)
    end

    local newInstance = Instances.createInstance(className, properties, parent)

    -- ZIndex in properties is relative to the parent's ZIndex.
    if parent and newInstance:IsA("GuiObject") and parent:IsA("GuiObject") then
        local zIndex = properties.ZIndex
        newInstance.ZIndex = zIndex and parent.ZIndex + zIndex or parent.ZIndex
    end

    if type(themeProperty) == "string" then
        ThemeService.linkInstance(newInstance, themeProperty)
    elseif type(themeProperty) == "table" then
        for _, property in themeProperty do
            ThemeService.linkInstance(newInstance, property)
        end
    end

    return newInstance
end

return ThemedInstances
