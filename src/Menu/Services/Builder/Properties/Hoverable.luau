--!nonstrict
-- Hover signals for a GuiObject (from v3 Builder/Properties/Hoverable; Destroy added).

local Signal = require("@Shared/Utils/Signal")
local Maid = require("@Shared/Utils/Maid")

local Hoverable = {}
Hoverable.__index = Hoverable

export type Hoverable = typeof(setmetatable(
    {} :: {
        onHover: Signal.Signal,
        onLeave: Signal.Signal,
        _holderFrame: GuiObject,
        _isEnabled: boolean,
        _isHovering: boolean,
        _maid: Maid.Maid,
    },
    Hoverable
))

function Hoverable.new(holderFrame: GuiObject): Hoverable
    local self = setmetatable({
        onHover = Signal.new(),
        onLeave = Signal.new(),
        _holderFrame = holderFrame,
        _isEnabled = false,
        _isHovering = false,
        _maid = Maid.new(),
    }, Hoverable)

    self:enable()

    return self
end

function Hoverable.enable(self: Hoverable)
    if self._isEnabled then
        return
    end

    self._isEnabled = true

    self._maid:GiveTask(self._holderFrame.MouseEnter:Connect(function()
        self._isHovering = true
        self.onHover:Fire()
    end))

    self._maid:GiveTask(self._holderFrame.MouseLeave:Connect(function()
        self._isHovering = false
        self.onLeave:Fire()
    end))
end

function Hoverable.disable(self: Hoverable)
    if not self._isEnabled then
        return
    end

    if self._isHovering then
        self._isHovering = false
        self.onLeave:Fire()
    end

    self._isEnabled = false
    self._maid:DoCleaning()
end

function Hoverable.Destroy(self: Hoverable)
    self:disable()
    self.onHover:DisconnectAll()
    self.onLeave:DisconnectAll()
end

return Hoverable
