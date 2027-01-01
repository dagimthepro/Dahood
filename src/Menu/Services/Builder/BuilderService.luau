--!nonstrict
-- Creates components by name (from v3 Builder/BuilderService).
-- Shared pieces (the dropdown list) are initialised by Menu.init.

local ComponentRegistry = require("@Menu/Services/Builder/ComponentRegistry")

local BuilderService = {}

function BuilderService.createUIObject(objectType: string, properties: { [string]: any }): any
    local component = ComponentRegistry._components[objectType]
    if not component then
        error("unknown menu element type '" .. tostring(objectType) .. "'", 2)
    end

    return component.new(properties)
end

return BuilderService
