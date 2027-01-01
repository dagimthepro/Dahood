--!nonstrict
-- Shows and hides the menu windows together (from v3 Menu/Services/Hud/HudService).

local InputManager = require("@Menu/Services/Hud/InputManager")
local DropdownFrame = require("@Menu/Services/Builder/Components/Shared/DropdownFrame")
local Signal = require("@Shared/Utils/Signal")

local HudService = {
    onVisibilityChanged = Signal.new(),
    _hudObjects = {} :: { [string]: any },
    _screenGui = nil :: ScreenGui?,
    _isOpen = false,
}

function HudService.init(properties: { screenGui: ScreenGui })
    HudService._screenGui = properties.screenGui
    InputManager.stopListening()
end

function HudService.addHudObject(name: string, hudObject: any)
    HudService._hudObjects[name] = hudObject
    hudObject._holderFrame.Parent = HudService._screenGui
end

function HudService.openHud()
    if HudService._isOpen then
        return
    end

    HudService._isOpen = true

    for _, hudObject in HudService._hudObjects do
        hudObject:show()
    end

    InputManager.listen()
    HudService.onVisibilityChanged:Fire(true)
end

function HudService.closeHud()
    if not HudService._isOpen then
        return
    end

    HudService._isOpen = false
    DropdownFrame.close()

    for _, hudObject in HudService._hudObjects do
        hudObject:hide()
    end

    InputManager.stopListening()
    HudService.onVisibilityChanged:Fire(false)
end

function HudService.toggleHud()
    if HudService._isOpen then
        HudService.closeHud()
    else
        HudService.openHud()
    end
end

function HudService.unload()
    for name, hudObject in HudService._hudObjects do
        hudObject:Destroy()
        HudService._hudObjects[name] = nil
    end

    HudService._isOpen = false
    HudService._screenGui = nil
    HudService.onVisibilityChanged:DisconnectAll()
    InputManager.unload()
end

return HudService
