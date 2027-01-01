--!nonstrict
-- Window frame with title plate and shadow (from v3 Builder/Components/Window).
-- The shadow image is optional; without the Glow asset it is simply blank.

local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local HudObject = require("@Menu/Services/Builder/Classes/HudObject")

local createInstance = ThemedInstances.createInstance

local Window = {}
Window.__index = Window
setmetatable(Window, { __index = HudObject })

function Window.new(properties: { [string]: any })
    local references = {}

    local windowTitle = properties.windowTitle or "New Window"
    local subTitle = properties.subTitle

    references.holderFrame = createInstance("Frame", {
        Size = properties.size or UDim2.new(0, 550, 0, 400),
        Position = properties.position or UDim2.new(0.5, -275, 0.5, -200),
        ZIndex = properties.zIndex or 1,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        Visible = false,
    }, nil, "WindowBackground")

    createInstance("UICorner", { CornerRadius = UDim.new(0, 8) }, references.holderFrame)

    createInstance("ImageLabel", {
        ScaleType = Enum.ScaleType.Slice,
        ImageTransparency = 0.23,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Image = "Glow",
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 0.5, 0),
        ZIndex = -1,
        Size = UDim2.new(1, 8, 1, 8),
        SliceCenter = Rect.new(Vector2.new(10, 10), Vector2.new(118, 118)),
    }, references.holderFrame, "WindowShadow")

    createInstance("UIStroke", {}, references.holderFrame, "WindowBorder")

    references.topDivider = createInstance("Frame", {
        Size = UDim2.new(1, -20, 0, 1),
        Position = UDim2.new(0, 10, 0, 50),
        ZIndex = 11,
        BorderSizePixel = 0,
    }, references.holderFrame, "WindowTopDivider")

    references.topLeft = createInstance("Frame", {
        Size = UDim2.new(0, 60, 0, 30),
        Position = UDim2.new(0, 10, 0, 10),
        BorderSizePixel = 0,
        ZIndex = 1,
        AutomaticSize = Enum.AutomaticSize.X,
    }, references.holderFrame, "WindowHeaderBorder")

    createInstance("UICorner", { CornerRadius = UDim.new(0, 6) }, references.topLeft)

    references.insideTopLeft = createInstance("Frame", {
        Size = UDim2.new(1, -2, 1, -2),
        Position = UDim2.new(0, 1, 0, 1),
        ZIndex = 2,
        BorderSizePixel = 0,
    }, references.topLeft, "WindowHeaderBackground")

    createInstance("UICorner", { CornerRadius = UDim.new(0, 4) }, references.insideTopLeft)

    createInstance("UIPadding", {
        PaddingRight = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 6),
    }, references.insideTopLeft)

    createInstance("UIListLayout", {
        VerticalAlignment = Enum.VerticalAlignment.Center,
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, references.insideTopLeft)

    createInstance("TextLabel", {
        LayoutOrder = 1,
        FontFace = "Menu-Semibold",
        Text = windowTitle,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 3,
        TextSize = 14,
    }, references.insideTopLeft, "WindowTitle")

    if subTitle then
        references.windowSubTitleDivider = createInstance("Frame", {
            LayoutOrder = 2,
            Size = UDim2.new(0, 1, 0, 14),
            ZIndex = 4,
            BorderSizePixel = 0,
        }, references.insideTopLeft, "WindowHeaderDivider")

        references.windowSubTitleText = createInstance("TextLabel", {
            LayoutOrder = 3,
            FontFace = "Menu-Semibold",
            Text = subTitle,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.new(0, 0, 1, 0),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            ZIndex = 3,
            TextSize = 14,
        }, references.insideTopLeft, "WindowSubTitle")
    end

    properties.holderFrame = references.holderFrame

    local self = HudObject.new(properties)
    setmetatable(self, Window)
    self._references = references

    return self
end

function Window:setSubtitleText(text: string)
    local label = self._references.windowSubTitleText
    if label then
        label.Text = text
    end
end

return Window
