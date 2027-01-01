--!nonstrict
-- Links instances to theme entries so colours can be changed at runtime
-- (from v3 Menu/Services/Theme/ThemeService).
--
-- Fixed from v3:
--  * updateLink wrote the found instance into the last slot and then cleared
--    the last slot, so it removed the wrong entry and left the instance linked
--    to its old theme property.
--  * setThemeProperty indexed instances with the colour (propertyData[2])
--    instead of the property name and never stored the new colour.
--  * unload clears the link lists so destroyed instances are not kept alive.

local MenuAnimations = require("@Menu/Services/Theme/MenuAnimations")
local ThemeProperties = require("@Menu/Services/Theme/ThemeProperties")
local Signal = require("@Shared/Utils/Signal")

local ThemeService = {
    onThemePropertyChanged = Signal.new(),
    _linkedInstances = {} :: { [string]: { Instance } },
}

local linkedInstances = ThemeService._linkedInstances

for property in ThemeProperties do
    linkedInstances[property] = {}
end

local function getDefinition(themeProperty: string)
    local definition = ThemeProperties[themeProperty]
    if not definition then
        error("unknown theme property '" .. tostring(themeProperty) .. "'", 3)
    end

    return definition
end

function ThemeService.init()
    MenuAnimations.init()
    return ThemeService
end

function ThemeService.getThemeColor(themeProperty: string): Color3
    return getDefinition(themeProperty)[2]
end

function ThemeService.getThemeProperty(themeProperty: string): string
    return getDefinition(themeProperty)[1]
end

function ThemeService.getThemePropertyData(themeProperty: string)
    return getDefinition(themeProperty)
end

function ThemeService.linkInstance(instance: any, themeProperty: string, noColorUpdate: boolean?)
    local definition = getDefinition(themeProperty)

    if not noColorUpdate then
        instance[definition[1]] = definition[2]
    end

    local list = linkedInstances[themeProperty]
    if not table.find(list, instance) then
        list[#list + 1] = instance
    end
end

function ThemeService.unlinkInstance(instance: any, themeProperty: string)
    local list = linkedInstances[themeProperty]
    if not list then
        return
    end

    local index = table.find(list, instance)
    if index then
        local last = #list
        list[index] = list[last]
        list[last] = nil
    end
end

function ThemeService.updateLink(instance: any, oldThemeProperty: string, newThemeProperty: string, noColorUpdate: boolean?)
    ThemeService.unlinkInstance(instance, oldThemeProperty)
    ThemeService.linkInstance(instance, newThemeProperty, noColorUpdate)
end

function ThemeService.setThemeProperty(themeProperty: string, value: Color3)
    local definition = getDefinition(themeProperty)
    local propertyName = definition[1]
    definition[2] = value

    local list = linkedInstances[themeProperty]
    for index = #list, 1, -1 do
        local instance = list[index]

        if instance.Parent == nil then
            -- Destroyed or detached; drop the reference.
            list[index] = list[#list]
            list[#list] = nil
            continue
        end

        instance[propertyName] = value
    end

    ThemeService.onThemePropertyChanged:Fire(themeProperty, value)
end

function ThemeService.unload()
    for property in linkedInstances do
        table.clear(linkedInstances[property])
    end

    ThemeService.onThemePropertyChanged:DisconnectAll()
end

return ThemeService
