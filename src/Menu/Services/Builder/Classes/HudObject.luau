--!nonstrict
-- Top-level window base (from v3 Builder/Classes/HudObject).
--
-- Fixed from v3: the _references metatable gave the maid the table *key*
-- instead of the instance, so nothing was ever destroyed on cleanup. Instances
-- are now handed to the maid directly.

local Draggable = require("@Menu/Services/Builder/Properties/Draggable")
local Signal = require("@Shared/Utils/Signal")
local Maid = require("@Shared/Utils/Maid")

local HudObject = {}
HudObject.__index = HudObject

export type HudObject = typeof(setmetatable(
    {} :: {
        onShow: Signal.Signal,
        onHide: Signal.Signal,
        _isVisible: boolean,
        _isDraggable: boolean,
        _references: { [string]: Instance },
        _draggable: Draggable.Draggable?,
        _holderFrame: GuiObject,
        _maid: Maid.Maid,
    },
    HudObject
))

function HudObject.new(properties: { [string]: any }): HudObject
    local self = setmetatable({
        onShow = Signal.new(),
        onHide = Signal.new(),
        _isVisible = false,
        _isDraggable = properties.isDraggable or false,
        _references = {},
        _draggable = nil,
        _holderFrame = properties.holderFrame,
        _maid = Maid.new(),
    }, HudObject)

    if self._isDraggable then
        self._draggable = Draggable.new(self._holderFrame)
        self._maid:GiveTask(self._draggable)
    end

    -- Destroying the holder destroys every descendant reference with it.
    self._maid:GiveTask(self._holderFrame)
    self._maid:GiveTask(self.onShow)
    self._maid:GiveTask(self.onHide)

    return self
end

function HudObject.show(self: HudObject)
    if self._isVisible then
        return
    end

    if self._draggable then
        self._draggable:enable()
    end

    self._isVisible = true
    self._holderFrame.Visible = true
    self.onShow:Fire()
end

function HudObject.hide(self: HudObject)
    if not self._isVisible then
        return
    end

    if self._draggable then
        self._draggable:disable()
    end

    self._isVisible = false
    self._holderFrame.Visible = false
    self.onHide:Fire()
end

function HudObject.Destroy(self: HudObject)
    self._maid:DoCleaning()
end

return HudObject
