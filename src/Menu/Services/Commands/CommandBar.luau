--!nonstrict
-- Local command bar, opened with the apostrophe key (').
--
-- Replaces the chat-command interfaces of the stand scripts: input comes only
-- from this TextBox on the local client, is parsed by CommandRegistry and
-- answered with a notification. Nothing is sent to chat or the network.
-- Enter runs the command, Escape (or clicking away) closes the bar, Up/Down
-- walk through this session's history.

local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local KeybindService = require("@Menu/Services/Keybinds/KeybindService")
local NotificationService = require("@Menu/Services/Notifications/NotificationService")
local Animation = require("@Shared/Utils/Animation")
local Maid = require("@Shared/Utils/Maid")
local Env = require("@Shared/Utils/Env")

local UserInputService = Env.service("UserInputService")

local createInstance = ThemedInstances.createInstance

local HISTORY_LIMIT = 30
local OPEN_KEY = Enum.KeyCode.Quote

local CommandBar = {
    isOpen = false,
    _registry = nil :: any,
    _references = {} :: { [string]: any },
    _history = {} :: { string },
    _historyIndex = 0,
    _maid = Maid.new(),
}

local references = CommandBar._references

local function updateHint()
    local registry = CommandBar._registry
    local text = references.textBox.Text

    if text == "" then
        references.hint.Text = "help - list commands  |  Enter: run  |  Esc: close"
        return
    end

    local suggestions = registry:suggest(text)
    references.hint.Text = #suggestions > 0 and table.concat(suggestions, "   ", 1, math.min(#suggestions, 4)) or "no matching command"
end

local function pushHistory(input: string)
    local history = CommandBar._history
    if history[#history] ~= input then
        table.insert(history, input)
    end

    while #history > HISTORY_LIMIT do
        table.remove(history, 1)
    end

    CommandBar._historyIndex = #history + 1
end

function CommandBar.init(screenGui: ScreenGui, registry: any)
    CommandBar._registry = registry

    references.holder = createInstance("Frame", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 72),
        Size = UDim2.fromOffset(460, 30),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 300,
    }, screenGui, "CommandBarBackground")
    CommandBar._maid:GiveTask(references.holder)

    createInstance("UICorner", { CornerRadius = UDim.new(0, 6) }, references.holder)
    createInstance("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, references.holder, "CommandBarBorder")

    createInstance("TextLabel", {
        FontFace = "Menu-Bold",
        Text = "'",
        TextSize = 15,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(0, 10, 1, 0),
        ZIndex = 1,
    }, references.holder, "CommandBarPrompt")

    references.textBox = createInstance("TextBox", {
        FontFace = "Menu-Semibold",
        Text = "",
        PlaceholderText = "type a command",
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(26, 0),
        Size = UDim2.new(1, -36, 1, 0),
        ZIndex = 1,
    }, references.holder, { "CommandBarText", "CommandBarPlaceholder" })

    references.hint = createInstance("TextLabel", {
        FontFace = "Menu-Semibold",
        Text = "",
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 4, 1, 4),
        Size = UDim2.new(1, -8, 0, 16),
        ZIndex = 1,
    }, references.holder, "CommandBarHint")

    local textBox = references.textBox

    CommandBar._maid:GiveTask(textBox:GetPropertyChangedSignal("Text"):Connect(function()
        -- The key that opened the bar can land in the box on some clients.
        if CommandBar._stripOpenKey and string.sub(textBox.Text, 1, 1) == "'" then
            CommandBar._stripOpenKey = false
            textBox.Text = string.sub(textBox.Text, 2)
            return
        end

        updateHint()
    end))

    CommandBar._maid:GiveTask(textBox.FocusLost:Connect(function(enterPressed: boolean)
        local input = textBox.Text

        CommandBar.close()

        if not enterPressed or string.match(input, "^%s*$") then
            return
        end

        pushHistory(input)

        local ok, message = registry:execute(input)
        NotificationService.notify(message, { kind = ok and "info" or "error", duration = ok and 4 or 6 })
    end))

    CommandBar._maid:GiveTask(UserInputService.InputBegan:Connect(function(input: InputObject)
        if not CommandBar.isOpen or UserInputService:GetFocusedTextBox() ~= textBox then
            return
        end

        local history = CommandBar._history
        if input.KeyCode == Enum.KeyCode.Up and #history > 0 then
            CommandBar._historyIndex = math.max(CommandBar._historyIndex - 1, 1)
            textBox.Text = history[CommandBar._historyIndex]
            textBox.CursorPosition = #textBox.Text + 1
        elseif input.KeyCode == Enum.KeyCode.Down and #history > 0 then
            CommandBar._historyIndex = math.min(CommandBar._historyIndex + 1, #history + 1)
            textBox.Text = history[CommandBar._historyIndex] or ""
            textBox.CursorPosition = #textBox.Text + 1
        end
    end))

    local openBind = KeybindService.createInternalBind({ name = "OpenCommandBar", keyCode = OPEN_KEY })
    CommandBar._maid:GiveTask(function()
        KeybindService.removeBind(openBind)
    end)

    openBind._onTriggered:Connect(function()
        CommandBar.open()
    end)
end

function CommandBar.open()
    if CommandBar.isOpen then
        return
    end

    CommandBar.isOpen = true
    CommandBar._historyIndex = #CommandBar._history + 1

    local holder = references.holder
    local textBox = references.textBox

    textBox.Text = ""
    updateHint()

    holder.Position = UDim2.new(0.5, 0, 0, 64)
    holder.Visible = true
    Animation.runStyle("commandBarIn", holder, { Position = UDim2.new(0.5, 0, 0, 72) })

    CommandBar._stripOpenKey = true

    -- Focus on the next frame so the opening key press is not typed into the box.
    task.defer(function()
        if CommandBar.isOpen then
            textBox:CaptureFocus()
            task.delay(0.2, function()
                CommandBar._stripOpenKey = false
            end)
        end
    end)
end

function CommandBar.close()
    if not CommandBar.isOpen then
        return
    end

    CommandBar.isOpen = false
    CommandBar._stripOpenKey = false
    references.holder.Visible = false

    if UserInputService:GetFocusedTextBox() == references.textBox then
        references.textBox:ReleaseFocus()
    end
end

function CommandBar.unload()
    CommandBar.isOpen = false
    CommandBar._maid:DoCleaning()
    table.clear(references)
end

return CommandBar
