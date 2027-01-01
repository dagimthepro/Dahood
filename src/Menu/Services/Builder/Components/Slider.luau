--!nonstrict
-- Numeric slider with an editable value box (from v3 Builder/Components/Slider).
--
-- Fixed from v3: dragging only redrew the slider (SetValueInternal) and never
-- reported the value; a click or tap without movement did nothing because the
-- drag loop exited before sampling. Values now go through SetValue/FlagService.

local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local ThemeService = require("@Menu/Services/Theme/ThemeService")
local ElementUtils = require("@Menu/Services/Builder/Utils/ElementUtils")
local BaseElement = require("@Menu/Services/Builder/Components/Base/BaseElement")
local Clickable = require("@Menu/Services/Builder/Properties/Clickable")
local Hoverable = require("@Menu/Services/Builder/Properties/Hoverable")
local Animation = require("@Shared/Utils/Animation")
local Math = require("@Shared/Utils/Math")
local Env = require("@Shared/Utils/Env")

local UserInputService = Env.service("UserInputService")
local RunService = Env.service("RunService")

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local applyProperty = ElementUtils.applyProperty
local runStyle = Animation.runStyle

local SliderProperties = {
    selected = {
        sliderCircle = "SliderCircleSelected",
        sliderCircleBorder = "SliderCircleBorderSelected",
        valueBox = "ElementBackgroundSelected",
        valueBoxBorder = "SliderValueBoxBorderSelected",
        valueLabel = "SliderValueTextSelected",
    },
    unselected = {
        sliderCircle = "SliderCircleUnselected",
        sliderCircleBorder = "SliderCircleBorderUnselected",
        valueBox = "ElementBackgroundUnselected",
        valueBoxBorder = "SliderValueBoxBorderUnselected",
        valueLabel = "SliderValueTextUnselected",
    },
}

local VALUE_BOX_START_POSITION = UDim2.new(1, -68, 0.5, 2)
local VALUE_BOX_END_POSITION = UDim2.new(1, -68, 0.5, 0)

local Slider = {}
Slider.__index = Slider
setmetatable(Slider, { __index = BaseElement })

function Slider.new(properties: { [string]: any })
    local self = BaseElement.new(properties)
    setmetatable(self, Slider)

    local references = self._references
    local maid = self._maid

    self._minimumValue = properties.minimumValue or 0
    self._maximumValue = properties.maximumValue or 100
    self._rounding = properties.rounding or 0
    self._valuePrefix = properties.valuePrefix
    self._valueSuffix = properties.valueSuffix
    self._dragging = false

    references.sliderBar = createInstance("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 60, 0, 2),
        BorderSizePixel = 0,
    }, references.elementContainer, "ElementBackgroundUnselected")

    createInstance("UIStroke", {}, references.sliderBar, "ElementBorderUnselected")
    createInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, references.sliderBar)
    createInstance("UIPadding", { PaddingRight = UDim.new(0, 8) }, references.sliderBar)

    references.sliderFillBar = createInstance("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BorderSizePixel = 0,
    }, references.sliderBar, "SliderBarFill")

    createInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, references.sliderFillBar)

    references.sliderCircle = createInstance("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 8, 0, 8),
        BorderSizePixel = 0,
    }, references.sliderFillBar, "SliderCircleUnselected")

    createInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, references.sliderCircle)

    references.sliderCircleBorder = createInstance("UIStroke", {}, references.sliderCircle, "SliderCircleBorderUnselected")
    references.sliderBarFillBorder = createInstance("UIStroke", {}, references.sliderFillBar, "SliderBarFillBorder")

    references.valueBox = createInstance("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        BorderSizePixel = 0,
        Position = VALUE_BOX_END_POSITION,
        Size = UDim2.new(0, 0, 1, -2),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = "",
        AutoButtonColor = false,
    }, references.elementContainer, "ElementBackgroundUnselected")

    createInstance("UICorner", { CornerRadius = UDim.new(0.25, 0) }, references.valueBox)

    references.valueBoxBorder = createInstance("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, references.valueBox, "SliderValueBoxBorderUnselected")

    createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 2),
        PaddingBottom = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8),
    }, references.valueBox)

    references.valueLabel = createInstance("TextBox", {
        FontFace = "Menu-Bold",
        AnchorPoint = Vector2.new(0.5, 0),
        TextSize = 11,
        Size = UDim2.new(0, 0, 1, -1),
        Text = "",
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        Interactable = false,
    }, references.valueBox, "SliderValueTextUnselected")

    references.sliderButtonOverlay = createInstance("TextButton", {
        Text = "",
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(1, 0.5),
        Size = UDim2.new(0, 60, 0, 14),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, 0, 0.5, 0),
        BorderSizePixel = 0,
    }, references.elementContainer)

    -- Dragging --------------------------------------------------------------

    local function valueAtMouse(): number
        local bar = references.sliderBar
        local mouse = UserInputService:GetMouseLocation()
        local width = math.max(bar.AbsoluteSize.X, 1)
        local alpha = math.clamp((mouse.X - bar.AbsolutePosition.X) / width, 0, 1)

        return Math.round(self._minimumValue + (self._maximumValue - self._minimumValue) * alpha, self._rounding)
    end

    local clickable = maid:GiveTask(Clickable.new({ references.sliderButtonOverlay }))
    self._clickable = clickable

    maid:GiveTask(clickable.onDown:Connect(function()
        if self._locked then
            return
        end

        self._dragging = true
        self:SetValue(valueAtMouse())

        local lastMouse = UserInputService:GetMouseLocation()
        while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
            RunService.RenderStepped:Wait()

            local mouse = UserInputService:GetMouseLocation()
            if mouse ~= lastMouse then
                lastMouse = mouse
                self:SetValue(valueAtMouse())
            end
        end

        self._dragging = false

        if not self._barHoverable._isHovering then
            self._barHoverable.onLeave:Fire()
        end
    end))

    -- Hover effects ---------------------------------------------------------

    local barHoverable = maid:GiveTask(Hoverable.new(references.sliderButtonOverlay))
    self._barHoverable = barHoverable

    self:AddHoverCallback(function()
        runStyle("buttonHover", references.sliderBarFillBorder, { Color = getThemeColor("ElementBorderHover") })
        runStyle("buttonHover", references.sliderCircle, { BackgroundColor3 = getThemeColor("SliderCircleHover") })
    end, barHoverable)

    self:AddLeaveCallback(function()
        if self._dragging then
            return
        end

        runStyle("buttonLeave", references.sliderBarFillBorder, { Color = getThemeColor("SliderBarFillBorder") })
        runStyle("buttonLeave", references.sliderCircle, {
            BackgroundColor3 = getThemeColor(self._selected and "SliderCircleSelected" or "SliderCircleUnselected"),
        })
    end, barHoverable)

    local boxHoverable = maid:GiveTask(Hoverable.new(references.valueBox))

    self:AddHoverCallback(function()
        runStyle("buttonHover", references.valueBoxBorder, { Color = getThemeColor("ElementBorderHover") })
    end, boxHoverable)

    self:AddLeaveCallback(function()
        runStyle("buttonLeave", references.valueBoxBorder, {
            Color = getThemeColor(self._selected and "SliderValueBoxBorderSelected" or "SliderValueBoxBorderUnselected"),
        })
    end, boxHoverable)

    -- Typed value -------------------------------------------------------------

    local boxClickable = maid:GiveTask(Clickable.new({ references.valueBox }))
    local valueLabel = references.valueLabel

    maid:GiveTask(boxClickable.onRelease:Connect(function()
        if self._locked then
            return
        end

        valueLabel.Interactable = true
        valueLabel:CaptureFocus()
    end))

    maid:GiveTask(valueLabel.FocusLost:Connect(function(enterPressed: boolean)
        valueLabel.Interactable = false

        local newValue = tonumber(valueLabel.Text)
        if enterPressed and newValue ~= nil then
            self:SetValue(newValue)
        end

        self:SetValueLabel(self._value)
    end))

    -- Mouse wheel while hovering the bar --------------------------------------

    self:AddHoverCallback(function()
        maid:Set(
            "scroll",
            UserInputService.InputChanged:Connect(function(input: InputObject)
                if input.UserInputType ~= Enum.UserInputType.MouseWheel then
                    return
                end

                -- One notch moves 1% of the range, but never less than the smallest rounded step.
                local step = math.max((self._maximumValue - self._minimumValue) / 100, 10 ^ -self._rounding)
                self:SetValue(self._value + input.Position.Z * step)
            end)
        )
    end, barHoverable)

    self:AddLeaveCallback(function()
        maid:Set("scroll", nil)
    end, barHoverable)

    self:BindFlag({
        kind = "number",
        min = self._minimumValue,
        max = self._maximumValue,
        rounding = self._rounding,
    }, properties.defaultValue or self._minimumValue)

    return self
end

function Slider:SetValueInternal(value: number, shouldAnimate: boolean)
    local minimumValue = self._minimumValue
    local maximumValue = self._maximumValue
    local clamped = Math.round(math.clamp(value, minimumValue, maximumValue), self._rounding)

    self:SetSelected(clamped > minimumValue, shouldAnimate)

    local references = self._references
    local range = math.max(maximumValue - minimumValue, 1e-9)
    local fillSize = UDim2.new((clamped - minimumValue) / range, 0, 1, 0)

    if shouldAnimate then
        references.valueBox.Position = VALUE_BOX_START_POSITION
        runStyle("tabDrop", references.valueBox, { Position = VALUE_BOX_END_POSITION })
        runStyle("sliderSlide", references.sliderFillBar, { Size = fillSize })
    else
        references.sliderFillBar.Size = fillSize
    end

    self:SetValueLabel(clamped)
end

function Slider:SetValueLabel(value: number)
    self._references.valueLabel.Text = (self._valuePrefix or "") .. tostring(value) .. (self._valueSuffix or "")
end

function Slider:SetSelectedInternal(isSelected: boolean, shouldAnimate: boolean)
    local references = self._references
    local newProperties = isSelected and SliderProperties.selected or SliderProperties.unselected
    local oldProperties = isSelected and SliderProperties.unselected or SliderProperties.selected

    for referenceName, themeProperty in newProperties do
        applyProperty(
            references[referenceName],
            { themeProperty, oldProperties[referenceName] },
            isSelected and "buttonActivate" or "buttonDeactivate",
            shouldAnimate
        )
    end
end

return Slider
