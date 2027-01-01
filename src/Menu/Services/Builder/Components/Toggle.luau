--!nonstrict
-- On/off switch (from v3 Builder/Components/Toggle; now bound to a boolean flag).

local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local ThemeService = require("@Menu/Services/Theme/ThemeService")
local ElementUtils = require("@Menu/Services/Builder/Utils/ElementUtils")
local BaseElement = require("@Menu/Services/Builder/Components/Base/BaseElement")
local Clickable = require("@Menu/Services/Builder/Properties/Clickable")
local Animation = require("@Shared/Utils/Animation")

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local applyProperty = ElementUtils.applyProperty
local runStyle = Animation.runStyle

local TOGGLED_CIRCLE_POSITION = UDim2.new(1, 0, 0.5, 0)
local DEFAULT_CIRCLE_POSITION = UDim2.new(0, 0, 0.5, 0)
local TOGGLED_CIRCLE_ANCHOR = Vector2.new(1, 0.5)
local DEFAULT_CIRCLE_ANCHOR = Vector2.new(0, 0.5)

local ToggleProperties = {
    selected = {
        toggleCircle = "ToggleCircleSelected",
        toggleCircleBorder = "ToggleCircleBorderSelected",
        toggleFrame = "ElementBackgroundSelected",
        toggleBorder = "ElementBorderSelected",
    },
    unselected = {
        toggleCircle = "ToggleCircleUnselected",
        toggleCircleBorder = "ToggleCircleBorderUnselected",
        toggleFrame = "ElementBackgroundUnselected",
        toggleBorder = "ElementBorderUnselected",
    },
}

local Toggle = {}
Toggle.__index = Toggle
setmetatable(Toggle, { __index = BaseElement })

function Toggle.new(properties: { [string]: any })
    local self = BaseElement.new(properties)
    setmetatable(self, Toggle)

    local references = self._references

    references.toggleFrame = createInstance("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 40, 1, -2),
        ZIndex = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, references.elementContainer, "ElementBackgroundUnselected")

    -- Clicking the label toggles too.
    references.toggleTextButtonOverlay = createInstance("TextButton", {
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 1,
        Text = "",
        AutoButtonColor = false,
    }, references.textLabel)

    createInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, references.toggleFrame)

    references.toggleBorder = createInstance("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, references.toggleFrame, "ElementBorderUnselected")

    references.toggleCircle = createInstance("Frame", {
        AnchorPoint = DEFAULT_CIRCLE_ANCHOR,
        Position = DEFAULT_CIRCLE_POSITION,
        Size = UDim2.new(0, 10, 0, 8),
        ZIndex = 2,
        BorderSizePixel = 0,
    }, references.toggleFrame, "ToggleCircleUnselected")

    createInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, references.toggleCircle)

    references.toggleCircleBorder = createInstance("UIStroke", {}, references.toggleCircle, "ToggleCircleBorderUnselected")

    createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 2),
        PaddingBottom = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 2),
        PaddingLeft = UDim.new(0, 2),
    }, references.toggleFrame)

    self:AddHoverCallback(function()
        runStyle("buttonHover", references.toggleBorder, {
            Color = getThemeColor("ElementBorderHover"),
        })
    end)

    self:AddLeaveCallback(function()
        runStyle("buttonLeave", references.toggleBorder, {
            Color = getThemeColor(self._selected and "ElementBorderSelected" or "ElementBorderUnselected"),
        })
    end)

    local clickable = self._maid:GiveTask(Clickable.new({ references.toggleFrame, references.toggleTextButtonOverlay }))
    self._clickable = clickable

    self._maid:GiveTask(clickable.onRelease:Connect(function()
        self:SetValue(not self._value)
    end))

    self:BindFlag({ kind = "boolean" }, properties.defaultValue == true)

    return self
end

function Toggle:SetValueInternal(value: boolean, shouldAnimate: boolean)
    self:SetSelected(value, shouldAnimate)

    local references = self._references
    local newProperties = value and ToggleProperties.selected or ToggleProperties.unselected
    local oldProperties = value and ToggleProperties.unselected or ToggleProperties.selected
    local animationStyle = value and "buttonActivate" or "buttonDeactivate"

    for referenceName, themeProperty in newProperties do
        applyProperty(references[referenceName], { themeProperty, oldProperties[referenceName] }, animationStyle, shouldAnimate)
    end

    local circle = references.toggleCircle
    local position = value and TOGGLED_CIRCLE_POSITION or DEFAULT_CIRCLE_POSITION
    local anchor = value and TOGGLED_CIRCLE_ANCHOR or DEFAULT_CIRCLE_ANCHOR

    if shouldAnimate then
        runStyle(animationStyle, circle, { Position = position, AnchorPoint = anchor })
    else
        circle.Position = position
        circle.AnchorPoint = anchor
    end
end

return Toggle
