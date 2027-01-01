--!nonstrict
-- Dispatches key presses to internal keybinds (from v3 Menu/Services/Keybinds/KeybindService).
-- Added: rebinding (setKeyCode) and removal, so the menu key can be changed.
-- Presses are ignored while any TextBox has focus, so typing never triggers a bind.

local InternalKeybind = require("@Menu/Services/Keybinds/InternalKeybind")
local InputManager = require("@Menu/Services/Hud/InputManager")
local Maid = require("@Shared/Utils/Maid")
local Env = require("@Shared/Utils/Env")

local UserInputService = Env.service("UserInputService")

-- Opening or closing the menu switches input between UserInputService and a
-- ContextActionService binding, so the key press that did it can be delivered
-- a second time through the other path. A repeat of the same key inside this
-- window is treated as the same press (Roblox does not repeat InputBegan
-- while a key is held, and no one presses a key twice in 50 ms).
local SAME_PRESS_WINDOW = 0.05

local KeybindService = {
    _binds = {} :: { [Enum.KeyCode]: { [string]: InternalKeybind.InternalKeybind } },
    _lastPressed = {} :: { [Enum.KeyCode]: number },
    _maid = Maid.new(),
}

local binds = KeybindService._binds
local lastPressed = KeybindService._lastPressed

local function attach(bind: InternalKeybind.InternalKeybind)
    local holder = binds[bind._keyCode]
    if not holder then
        holder = {}
        binds[bind._keyCode] = holder
    end

    holder[bind._keybindName] = bind
end

local function detach(bind: InternalKeybind.InternalKeybind)
    local holder = binds[bind._keyCode]
    if not holder then
        return
    end

    holder[bind._keybindName] = nil
    if next(holder) == nil then
        binds[bind._keyCode] = nil
    end
end

function KeybindService.init()
    KeybindService._maid:GiveTask(InputManager.onInputBegan:Connect(function(input: InputObject)
        if UserInputService:GetFocusedTextBox() ~= nil then
            return
        end

        local keyCode = input.KeyCode
        local holder = binds[keyCode]
        if not holder then
            return
        end

        local now = os.clock()
        local last = lastPressed[keyCode]
        if last and now - last < SAME_PRESS_WINDOW then
            return
        end
        lastPressed[keyCode] = now

        for _, bind in holder do
            bind:trigger()
        end
    end))
end

function KeybindService.createInternalBind(properties: { name: string, keyCode: Enum.KeyCode }): InternalKeybind.InternalKeybind
    local bind = InternalKeybind.new(properties)
    attach(bind)

    return bind
end

function KeybindService.setKeyCode(bind: InternalKeybind.InternalKeybind, keyCode: Enum.KeyCode)
    detach(bind)
    bind._keyCode = keyCode
    attach(bind)
end

function KeybindService.removeBind(bind: InternalKeybind.InternalKeybind)
    detach(bind)
    bind._onTriggered:DisconnectAll()
end

function KeybindService.unload()
    KeybindService._maid:DoCleaning()
    table.clear(lastPressed)

    for keyCode, holder in binds do
        for _, bind in holder do
            bind._onTriggered:DisconnectAll()
        end
        binds[keyCode] = nil
    end
end

return KeybindService
