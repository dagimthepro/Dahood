--!nonstrict
-- Toast notifications in the bottom-right corner, themed like the menu.
-- Replaces the standalone "StandaloneLogs" toasts from deobfuscated (15) and
-- the ad-hoc Notify() of the stand scripts. Purely local UI.

local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local ThemeService = require("@Menu/Services/Theme/ThemeService")
local Animation = require("@Shared/Utils/Animation")
local Maid = require("@Shared/Utils/Maid")

local createInstance = ThemedInstances.createInstance

local MAX_VISIBLE = 5
local DEFAULT_DURATION = 3.5
local WIDTH = 290

local ACCENTS = {
    info = "NotificationAccentInfo",
    success = "NotificationAccentSuccess",
    warn = "NotificationAccentWarn",
    error = "NotificationAccentError",
}

export type Kind = "info" | "success" | "warn" | "error"

export type Options = {
    kind: Kind?,
    duration: number?,
    -- Shows the player's avatar headshot next to the text.
    userId: number?,
}

local NotificationService = {
    _container = nil :: Frame?,
    _active = {} :: { any },
    _enabled = true,
    _order = 0,
    _maid = Maid.new(),
}

function NotificationService.init(screenGui: ScreenGui)
    local container = createInstance("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -16, 1, -16),
        Size = UDim2.new(0, WIDTH, 1, -32),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 200,
    }, screenGui)

    createInstance("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
    }, container)

    NotificationService._container = container
    NotificationService._maid:GiveTask(container)
end

-- Non-error notifications can be muted from the settings tab.
function NotificationService.setEnabled(enabled: boolean)
    NotificationService._enabled = enabled
end

local function dismiss(entry)
    if entry.dismissed then
        return
    end

    entry.dismissed = true

    local index = table.find(NotificationService._active, entry)
    if index then
        table.remove(NotificationService._active, index)
    end

    Animation.runStyle("notificationOut", entry.frame, { BackgroundTransparency = 1 })
    Animation.runStyle("notificationOut", entry.label, { TextTransparency = 1 })
    Animation.runStyle("notificationOut", entry.stroke, { Transparency = 1 }, function()
        entry.maid:DoCleaning()
    end)
end

function NotificationService.notify(text: string, options: Options?)
    local container = NotificationService._container
    local kind = options and options.kind or "info"

    if not container then
        print("[notify] " .. text)
        return
    end

    if not NotificationService._enabled and kind ~= "error" then
        return
    end

    NotificationService._order += 1

    local maid = Maid.new()
    local userId = options and options.userId

    local frame = createInstance("Frame", {
        Size = UDim2.new(0, WIDTH, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = NotificationService._order,
        ZIndex = 1,
    }, nil, "NotificationBackground")
    maid:GiveTask(frame)

    createInstance("UICorner", { CornerRadius = UDim.new(0, 5) }, frame)

    local stroke = createInstance("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Transparency = 1,
    }, frame, "NotificationBorder")

    createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 14),
        PaddingRight = UDim.new(0, 10),
    }, frame)

    local accentProperty = ACCENTS[kind] or ACCENTS.info
    local accent = createInstance("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, -8, 0.5, 0),
        Size = UDim2.new(0, 2, 1, 0),
        BorderSizePixel = 0,
        ZIndex = 2,
    }, frame, accentProperty)

    local textOffset = 0
    if userId then
        textOffset = 30

        createInstance("ImageLabel", {
            Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=48&h=48"):format(userId),
            Size = UDim2.fromOffset(24, 24),
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 2,
        }, frame)
    end

    local label = createInstance("TextLabel", {
        FontFace = "Menu-Semibold",
        Text = text,
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTransparency = 1,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(0, textOffset, 0, 0),
        Size = UDim2.new(1, -textOffset, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 2,
    }, frame, "NotificationText")

    frame.Parent = container

    local entry = { frame = frame, label = label, stroke = stroke, maid = maid, dismissed = false }
    table.insert(NotificationService._active, entry)
    NotificationService._maid:GiveTask(maid)

    while #NotificationService._active > MAX_VISIBLE do
        dismiss(NotificationService._active[1])
    end

    Animation.runStyle("notificationIn", frame, { BackgroundTransparency = 0.05 })
    Animation.runStyle("notificationIn", label, { TextTransparency = 0 })
    Animation.runStyle("notificationIn", stroke, { Transparency = 0 })

    local duration = options and options.duration or DEFAULT_DURATION
    maid:GiveTask(task.delay(duration, dismiss, entry))

    -- Drop the theme links so finished toasts are not kept alive by ThemeService.
    maid:GiveTask(function()
        ThemeService.unlinkInstance(frame, "NotificationBackground")
        ThemeService.unlinkInstance(label, "NotificationText")
        ThemeService.unlinkInstance(stroke, "NotificationBorder")
        ThemeService.unlinkInstance(accent, accentProperty)
    end)
end

function NotificationService.unload()
    table.clear(NotificationService._active)
    NotificationService._maid:DoCleaning()
    NotificationService._container = nil
end

return NotificationService
