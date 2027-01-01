--!nonstrict
-- Click signals for one or more buttons (from v3 Builder/Properties/Clickable; Destroy added).

local Signal = require("@Shared/Utils/Signal")
local Maid = require("@Shared/Utils/Maid")

local Clickable = {}
Clickable.__index = Clickable

export type Clickable = typeof(setmetatable(
    {} :: {
        onDown: Signal.Signal,
        onRelease: Signal.Signal,
        _holderFrames: { GuiButton },
        _isEnabled: boolean,
        _maid: Maid.Maid,
    },
    Clickable
))

function Clickable.new(holderFrames: GuiButton | { GuiButton }): Clickable
    local frames = {}

    if typeof(holderFrames) == "Instance" then
        frames[1] = holderFrames
    else
        for _, frame in holderFrames :: { GuiButton } do
            frames[#frames + 1] = frame
        end
    end

    local self = setmetatable({
        onDown = Signal.new(),
        onRelease = Signal.new(),
        _holderFrames = frames,
        _isEnabled = false,
        _maid = Maid.new(),
    }, Clickable)

    self:enable()

    return self
end

function Clickable.enable(self: Clickable)
    if self._isEnabled then
        return
    end

    self._isEnabled = true

    for _, holderFrame in self._holderFrames do
        self._maid:GiveTask(holderFrame.MouseButton1Down:Connect(function()
            self.onDown:Fire()
        end))

        self._maid:GiveTask(holderFrame.MouseButton1Up:Connect(function()
            self.onRelease:Fire()
        end))
    end
end

function Clickable.disable(self: Clickable)
    if not self._isEnabled then
        return
    end

    self._isEnabled = false
    self._maid:DoCleaning()
end

function Clickable.Destroy(self: Clickable)
    self:disable()
    self.onDown:DisconnectAll()
    self.onRelease:DisconnectAll()
end

return Clickable
