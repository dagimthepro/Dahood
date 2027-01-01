--!nonstrict
-- Base for interactive pieces inside a window (from v3 Builder/Classes/HudObjectComponent).
-- Fixed the same maid bug as HudObject: references were never cleaned up.

local Hoverable = require("@Menu/Services/Builder/Properties/Hoverable")
local Clickable = require("@Menu/Services/Builder/Properties/Clickable")
local Maid = require("@Shared/Utils/Maid")

local HudObjectComponent = {}
HudObjectComponent.__index = HudObjectComponent

export type Hoverable = Hoverable.Hoverable
export type Clickable = Clickable.Clickable

export type HudObjectComponent = typeof(setmetatable(
    {} :: {
        holderFrame: GuiObject,
        _references: { [string]: Instance },
        _hoverable: Hoverable?,
        _clickable: Clickable?,
        _maid: Maid.Maid,
    },
    HudObjectComponent
))

function HudObjectComponent.new(properties: { [string]: any }): HudObjectComponent
    local holderFrame = properties.holderFrame

    local self = setmetatable({
        holderFrame = holderFrame,
        _references = {},
        _hoverable = nil,
        _clickable = nil,
        _maid = Maid.new(),
    }, HudObjectComponent)

    if properties.isHoverable then
        self._hoverable = self._maid:GiveTask(Hoverable.new(holderFrame))
    end

    if properties.isClickable then
        self._clickable = self._maid:GiveTask(Clickable.new(holderFrame))
    end

    return self
end

-- Destroys the component's instances and disconnects everything it created.
function HudObjectComponent.Destroy(self: HudObjectComponent)
    self._maid:DoCleaning()

    if self.holderFrame then
        self.holderFrame:Destroy()
    end
end

return HudObjectComponent
