--!nonstrict
-- A named key binding owned by the menu (from v3 Menu/Services/Keybinds/InternalKeybind).

local Signal = require("@Shared/Utils/Signal")

local InternalKeybind = {}
InternalKeybind.__index = InternalKeybind

export type InternalKeybind = typeof(setmetatable(
    {} :: {
        _keybindName: string,
        _keyCode: Enum.KeyCode,
        _onTriggered: Signal.Signal,
    },
    InternalKeybind
))

function InternalKeybind.new(properties: { name: string?, keyCode: Enum.KeyCode? }): InternalKeybind
    return setmetatable({
        _keybindName = properties.name or "Unknown Keybind",
        _keyCode = properties.keyCode or Enum.KeyCode.Unknown,
        _onTriggered = Signal.new(),
    }, InternalKeybind)
end

function InternalKeybind.trigger(self: InternalKeybind)
    self._onTriggered:Fire()
end

return InternalKeybind
