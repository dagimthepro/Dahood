--!nonstrict
-- Command bar for an executor. It sends what you type to your bot alts
-- without using Roblox chat.
--
-- Press ; (semicolon) to open a text bar, type a command, and press Enter to
-- send it. Esc (or clicking away) closes the bar without sending.
--
-- How it reaches the bots: each command is written into a small file in the
-- executor's workspace folder (dahood_bus/cmd.json). Bot scripts running on
-- other Roblox clients on this same PC read that file. Nothing goes over the
-- network and nothing is sent through chat. Each bot also keeps a status file
-- (dahood_bus/bot_<name>_<kind>.json); the bar reads those to show how many
-- bots are online and to display their replies under the bar.
--
-- Re-executing it replaces the running copy. To remove it, run:
--   if getgenv().__CMD_BAR then getgenv().__CMD_BAR() end

local OPEN_KEY = Enum.KeyCode.Semicolon
local GLOBAL_KEY = "__CMD_BAR"

-- Bus settings. The bot side (DahoodBus in the bot scripts) must use the same
-- folder and file format.
local BUS_DIR = "dahood_bus"
local CMD_FILE = BUS_DIR .. "/cmd.json"
local BOT_FILE_PREFIX = "bot_"
local BOT_STALE_AFTER = 6 -- seconds without a heartbeat before a bot counts as offline
local QUEUE_SIZE = 16 -- commands kept in the file so a burst is not lost
local POLL_INTERVAL = 0.4
local TOAST_SECONDS = 5
local TOAST_LINES = 5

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
local HttpService = service("HttpService")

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
textBox.PlaceholderText = "command for the bots, Enter to send"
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

-- Status lines under the bar: what was sent and what the bots answered.
local toastLabel = Instance.new("TextLabel")
toastLabel.Name = "Toast"
toastLabel.AnchorPoint = Vector2.new(0.5, 0)
toastLabel.Position = UDim2.new(0.5, 0, 0, 108)
toastLabel.Size = UDim2.fromOffset(460, 0)
toastLabel.AutomaticSize = Enum.AutomaticSize.Y
toastLabel.Text = ""
toastLabel.Font = Enum.Font.Gotham
toastLabel.TextSize = 13
toastLabel.TextColor3 = Color3.fromRGB(205, 205, 212)
toastLabel.TextXAlignment = Enum.TextXAlignment.Left
toastLabel.TextYAlignment = Enum.TextYAlignment.Top
toastLabel.TextWrapped = true
toastLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
toastLabel.BackgroundTransparency = 0.15
toastLabel.BorderSizePixel = 0
toastLabel.Visible = false
toastLabel.ZIndex = 2
toastLabel.Parent = screenGui

local toastCorner = Instance.new("UICorner")
toastCorner.CornerRadius = UDim.new(0, 6)
toastCorner.Parent = toastLabel

local toastPadding = Instance.new("UIPadding")
toastPadding.PaddingLeft = UDim.new(0, 10)
toastPadding.PaddingRight = UDim.new(0, 10)
toastPadding.PaddingTop = UDim.new(0, 6)
toastPadding.PaddingBottom = UDim.new(0, 6)
toastPadding.Parent = toastLabel

-- Connection bookkeeping so unload leaves nothing behind.
local connections = {}
local function track(connection)
    table.insert(connections, connection)
    return connection
end

local alive = true
local isOpen = false
local stripOpenKey = false

---- Toasts -----------------------------------------------------------------

local toasts = {}

local function renderToasts()
    local now = os.clock()
    local lines = {}
    for index = #toasts, 1, -1 do
        if toasts[index].expires <= now then
            table.remove(toasts, index)
        end
    end
    for _, toast in toasts do
        table.insert(lines, toast.text)
    end
    toastLabel.Text = table.concat(lines, "\n")
    toastLabel.Visible = #lines > 0
end

local function addToast(text: string)
    if #text > 160 then
        text = string.sub(text, 1, 157) .. "..."
    end
    table.insert(toasts, { text = text, expires = os.clock() + TOAST_SECONDS })
    while #toasts > TOAST_LINES do
        table.remove(toasts, 1)
    end
    renderToasts()
end

---- Bus (file based, no chat) ----------------------------------------------

local function busReady(): boolean
    return type(writefile) == "function"
        and type(readfile) == "function"
        and type(isfile) == "function"
        and type(isfolder) == "function"
        and type(makefolder) == "function"
        and type(listfiles) == "function"
end

local ownerKey = string.lower(Players.LocalPlayer.Name)
local queue = {}
local lastId = 0

-- Status files written by the bots, parsed. Half-written files are skipped and
-- picked up on the next poll.
local function readBots()
    local bots = {}
    if not busReady() or not isfolder(BUS_DIR) then
        return bots
    end

    local okList, files = pcall(listfiles, BUS_DIR)
    if not okList or type(files) ~= "table" then
        return bots
    end

    for _, path in files do
        local leaf = string.match(path, "([^/\\]+)$")
        if leaf and string.sub(leaf, 1, #BOT_FILE_PREFIX) == BOT_FILE_PREFIX and string.sub(leaf, -5) == ".json" then
            local okRead, raw = pcall(readfile, path)
            if okRead then
                local okJson, data = pcall(function()
                    return HttpService:JSONDecode(raw)
                end)
                if okJson and type(data) == "table" and type(data.bot) == "string" and data.owner == ownerKey then
                    table.insert(bots, data)
                end
            end
        end
    end

    return bots
end

local function isOnline(bot): boolean
    return math.abs(os.time() - (tonumber(bot.t) or 0)) <= BOT_STALE_AFTER
end

local function countOnline(): number
    local count = 0
    for _, bot in readBots() do
        if isOnline(bot) then
            count += 1
        end
    end
    return count
end

local function submit(rawText: string)
    local text = string.match(rawText, "^%s*(.-)%s*$")
    if text == "" then
        return
    end

    if not busReady() then
        addToast("This executor has no file functions, so the bar cannot reach the bots.")
        return
    end

    local okWrite, err = pcall(function()
        if not isfolder(BUS_DIR) then
            makefolder(BUS_DIR)
        end

        lastId = math.max(lastId + 1, DateTime.now().UnixTimestampMillis)
        table.insert(queue, { id = tostring(lastId), ts = os.time(), text = text })
        while #queue > QUEUE_SIZE do
            table.remove(queue, 1)
        end

        writefile(CMD_FILE, HttpService:JSONEncode({ v = 1, owner = ownerKey, cmds = queue }))
    end)

    if not okWrite then
        addToast("Could not write the command file: " .. tostring(err))
        return
    end

    local online = countOnline()
    if online == 0 then
        addToast("sent, but no bot is online: " .. text)
    else
        addToast("-> " .. online .. (online == 1 and " bot: " or " bots: ") .. text)
    end
end

-- Show new bot replies. Files that already existed when the bar started are
-- only used as a baseline, so old replies are not replayed.
local seenReply = {}
local baselined = false

local function pollReplies()
    for _, bot in readBots() do
        local key = bot.bot .. "/" .. tostring(bot.kind)
        local count = tonumber(bot.n) or 0
        if seenReply[key] == nil then
            seenReply[key] = baselined and 0 or count
        end

        -- A bot that was restarted counts its replies from 1 again.
        if count < seenReply[key] then
            seenReply[key] = 0
        end

        if count > seenReply[key] and type(bot.msgs) == "table" then
            for _, message in bot.msgs do
                local number = tonumber(message.n) or 0
                if number > seenReply[key] and type(message.t) == "string" then
                    addToast(bot.bot .. ": " .. message.t)
                end
            end
            seenReply[key] = count
        end
    end
    baselined = true
end

task.spawn(function()
    while alive do
        pcall(pollReplies)
        pcall(renderToasts)
        task.wait(POLL_INTERVAL)
    end
end)

---- Bar open/close ----------------------------------------------------------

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

    if busReady() then
        local online = countOnline()
        textBox.PlaceholderText = online .. (online == 1 and " bot online, " or " bots online, ") .. "Enter to send"
    else
        textBox.PlaceholderText = "no file functions in this executor"
    end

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

-- Enter sends the text and closes the bar. Esc or clicking away closes it
-- without sending (FocusLost reports enterPressed = false for both).
track(textBox.FocusLost:Connect(function(enterPressed: boolean)
    local text = textBox.Text
    close()
    if enterPressed then
        submit(text)
    end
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
    alive = false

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
