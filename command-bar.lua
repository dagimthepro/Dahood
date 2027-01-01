--!nonstrict
-- Standalone command bar for an executor.
--
-- Press ; (semicolon) to open a text bar, Enter or Esc to close it. That is all
-- it does: it opens, it closes, and it holds no commands. Nothing is sent
-- anywhere, nothing is hooked, and it touches no other player.
--
-- Re-executing it replaces the running copy. To remove it, run:
--   if getgenv().__CMD_BAR then getgenv().__CMD_BAR() end

local OPEN_KEY = Enum.KeyCode.Semicolon
local GLOBAL_KEY = "__CMD_BAR"

-- Executor helpers, read once; each degrades if the executor lacks it.
local cloneRef = cloneref or function(instance)
    return instance
end
local getHui = gethui
local genv = (getgenv and getgenv()) or _G

-- Remove a previous copy before building a new one.
if type(genv[GLOBAL_KEY]) == "function" then
    pcall(genv[GLOBAL_KEY])
    genv[GLOBAL_KEY] = nil
end

local function service(name: string)
    return cloneRef(game:GetService(name))
end

local UserInputService = service("UserInputService")
local Players = service("Players")

-- Where to parent the ScreenGui: the executor's hidden container, then CoreGui,
-- then the local PlayerGui.
local function guiParent(): Instance
    if getHui then
        local ok, result = pcall(getHui)
        if ok and typeof(result) == "Instance" then
            return result
        end
    end

    local okCore, coreGui = pcall(service, "CoreGui")
    if okCore and coreGui then
        local probe = Instance.new("Folder")
        local canUse = pcall(function()
            probe.Parent = coreGui
        end)
        probe:Destroy()
        if canUse then
            return coreGui
        end
    end

    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- A random name so the GUI is not trivially found by name.
local function randomName(): string
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
    local out = {}
    for index = 1, 12 do
        local pick = math.random(1, #chars)
        out[index] = string.sub(chars, pick, pick)
    end
    return table.concat(out)
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = randomName()
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 1000
screenGui.Parent = guiParent()

-- The bar itself (hidden until the key is pressed).
local holder = Instance.new("Frame")
holder.Name = "Bar"
holder.AnchorPoint = Vector2.new(0.5, 0)
holder.Position = UDim2.new(0.5, 0, 0, 72)
holder.Size = UDim2.fromOffset(460, 30)
holder.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
holder.BackgroundTransparency = 0.05
holder.BorderSizePixel = 0
holder.Visible = false
holder.ZIndex = 2
holder.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 6)
corner.Parent = holder

local stroke = Instance.new("UIStroke")
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Color = Color3.fromRGB(60, 60, 66)
stroke.Parent = holder

local prompt = Instance.new("TextLabel")
prompt.Name = "Prompt"
prompt.Text = ";"
prompt.Font = Enum.Font.GothamBold
prompt.TextSize = 15
prompt.TextColor3 = Color3.fromRGB(150, 150, 156)
prompt.BackgroundTransparency = 1
prompt.BorderSizePixel = 0
prompt.Position = UDim2.fromOffset(10, 0)
prompt.Size = UDim2.new(0, 10, 1, 0)
prompt.ZIndex = 3
prompt.Parent = holder

local textBox = Instance.new("TextBox")
textBox.Name = "Input"
textBox.Text = ""
textBox.PlaceholderText = "no commands loaded"
textBox.Font = Enum.Font.Gotham
textBox.TextSize = 14
textBox.TextColor3 = Color3.fromRGB(235, 235, 240)
textBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 126)
textBox.TextXAlignment = Enum.TextXAlignment.Left
textBox.ClearTextOnFocus = false
textBox.BackgroundTransparency = 1
textBox.BorderSizePixel = 0
textBox.Position = UDim2.fromOffset(26, 0)
textBox.Size = UDim2.new(1, -36, 1, 0)
textBox.ZIndex = 3
textBox.Parent = holder

-- Connection bookkeeping so unload leaves nothing behind.
local connections = {}
local function track(connection)
    table.insert(connections, connection)
    return connection
end

local isOpen = false
local stripOpenKey = false

local function close()
    if not isOpen then
        return
    end

    isOpen = false
    stripOpenKey = false
    holder.Visible = false

    if UserInputService:GetFocusedTextBox() == textBox then
        textBox:ReleaseFocus()
    end
end

local function open()
    if isOpen then
        return
    end

    isOpen = true
    textBox.Text = ""
    holder.Visible = true

    -- The key that opened the bar can land in the box on some executors;
    -- strip a leading ';' on the first change after opening.
    stripOpenKey = true

    task.defer(function()
        if isOpen then
            textBox:CaptureFocus()
            task.delay(0.2, function()
                stripOpenKey = false
            end)
        end
    end)
end

track(textBox:GetPropertyChangedSignal("Text"):Connect(function()
    if stripOpenKey and string.sub(textBox.Text, 1, 1) == ";" then
        stripOpenKey = false
        textBox.Text = string.sub(textBox.Text, 2)
    end
end))

-- Enter or clicking away closes it. With no commands, submitting does nothing.
track(textBox.FocusLost:Connect(function()
    close()
end))

track(UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
    if gameProcessed then
        return
    end

    if input.KeyCode == OPEN_KEY and UserInputService:GetFocusedTextBox() == nil then
        open()
    elseif input.KeyCode == Enum.KeyCode.Escape and isOpen then
        close()
    end
end))

-- Single unload path, stored for re-execution and manual removal.
local function unload()
    for _, connection in connections do
        pcall(function()
            connection:Disconnect()
        end)
    end
    table.clear(connections)

    if screenGui then
        screenGui:Destroy()
    end

    if genv[GLOBAL_KEY] == unload then
        genv[GLOBAL_KEY] = nil
    end
end

genv[GLOBAL_KEY] = unload
