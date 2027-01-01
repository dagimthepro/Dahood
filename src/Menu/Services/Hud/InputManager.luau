--!nonstrict
-- Routes input to the menu (from v3 Menu/Services/Hud/InputManager).
--
-- While the menu is open, ContextActionService sinks keyboard, mouse and
-- touch input so the game does not react to menu clicks and key presses.
-- While it is closed, UserInputService events that the game has not already
-- processed are forwarded, so keybinds keep working.
--
-- Changed from v3: v3 bound every Enum.KeyCode and every Enum.UserInputType
-- (including None, Focus, TextInput...) in one BindAction call; the bound set
-- is now limited to real keys and pointer inputs.

local String = require("@Shared/Utils/String")
local Signal = require("@Shared/Utils/Signal")
local Maid = require("@Shared/Utils/Maid")
local Env = require("@Shared/Utils/Env")

local ContextActionService = Env.service("ContextActionService")
local UserInputService = Env.service("UserInputService")

local BOUND_INPUT_TYPES = {
    Enum.UserInputType.MouseButton1,
    Enum.UserInputType.MouseButton2,
    Enum.UserInputType.MouseButton3,
    Enum.UserInputType.MouseWheel,
    Enum.UserInputType.MouseMovement,
    Enum.UserInputType.Touch,
}

local function boundInputs(): { any }
    local inputs = table.clone(BOUND_INPUT_TYPES)

    for _, keyCode in Enum.KeyCode:GetEnumItems() do
        if keyCode ~= Enum.KeyCode.Unknown then
            table.insert(inputs, keyCode)
        end
    end

    return inputs
end

local InputManager = {
    onInputBegan = Signal.new(),
    onInputEnded = Signal.new(),
    onInputChanged = Signal.new(),
    _actionName = nil :: string?,
    _maid = Maid.new(),
}

local function forward(signal, inputObject: InputObject)
    signal:Fire(inputObject)
end

-- Menu open: sink game input through ContextActionService.
function InputManager.listen()
    InputManager._maid:DoCleaning()

    if InputManager._actionName then
        return
    end

    local actionName = "JujuLocalMenu_" .. String.randomString(8)
    InputManager._actionName = actionName

    ContextActionService:BindAction(actionName, function(_, inputState: Enum.UserInputState, inputObject: InputObject)
        if inputState == Enum.UserInputState.Begin then
            forward(InputManager.onInputBegan, inputObject)
        elseif inputState == Enum.UserInputState.End then
            forward(InputManager.onInputEnded, inputObject)
        else
            forward(InputManager.onInputChanged, inputObject)
        end

        return Enum.ContextActionResult.Sink
    end, false, table.unpack(boundInputs()))
end

-- Menu closed: release game input, keep forwarding unprocessed input for keybinds.
function InputManager.stopListening()
    if InputManager._actionName then
        ContextActionService:UnbindAction(InputManager._actionName)
        InputManager._actionName = nil
    end

    local maid = InputManager._maid
    maid:DoCleaning()

    maid:GiveTask(UserInputService.InputBegan:Connect(function(inputObject, gameProcessed)
        if not gameProcessed then
            forward(InputManager.onInputBegan, inputObject)
        end
    end))

    maid:GiveTask(UserInputService.InputChanged:Connect(function(inputObject, gameProcessed)
        if not gameProcessed then
            forward(InputManager.onInputChanged, inputObject)
        end
    end))

    maid:GiveTask(UserInputService.InputEnded:Connect(function(inputObject, gameProcessed)
        if not gameProcessed then
            forward(InputManager.onInputEnded, inputObject)
        end
    end))
end

function InputManager.unload()
    if InputManager._actionName then
        ContextActionService:UnbindAction(InputManager._actionName)
        InputManager._actionName = nil
    end

    InputManager._maid:DoCleaning()
    InputManager.onInputBegan:DisconnectAll()
    InputManager.onInputEnded:DisconnectAll()
    InputManager.onInputChanged:DisconnectAll()
end

return InputManager
