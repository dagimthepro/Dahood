--!nonstrict
-- Swaps an instance from one theme entry to another, optionally animated
-- (from v3 Builder/Utils/ElementUtils).

local ThemeService = require("@Menu/Services/Theme/ThemeService")
local Animation = require("@Shared/Utils/Animation")

local ElementUtils = {}

-- themeProperties = { newThemeProperty, oldThemeProperty }
function ElementUtils.applyProperty(instance: Instance, themeProperties: { string }, animationStyle: string, shouldAnimate: boolean)
    local newThemeProperty = themeProperties[1]
    local oldThemeProperty = themeProperties[2]

    local definition = ThemeService.getThemePropertyData(newThemeProperty)
    ThemeService.updateLink(instance, oldThemeProperty, newThemeProperty, true)

    local target = { [definition[1]] = definition[2] }

    if shouldAnimate then
        Animation.runStyle(animationStyle, instance, target)
    else
        (instance :: any)[definition[1]] = definition[2]
    end
end

return ElementUtils
