--!nonstrict
-- Single-line text input bound to a string flag (new; v3 had no text input).
-- The value is committed when Enter is pressed or focus is lost.

local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local ThemeService = require("@Menu/Services/Theme/ThemeService")
local BaseElement = require("@Menu/Services/Builder/Components/Base/BaseElement")
local Animation = require("@Shared/Utils/Animation")

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local runStyle = Animation.runStyle

local Input = {}
Input.__index = Input
setmetatable(Input, { __index = BaseElement })

function Input.new(properties: { [string]: any })
    properties.height = properties.height or 18

    local self = BaseElement.new(properties)
    setmetatable(self, Input)

    local references = self._references
    local maid = self._maid

    references.inputBox = createInstance("TextBox", {
        FontFace = "Menu-Bold",
        Text = "",
        PlaceholderText = properties.placeholder or "",
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ClearTextOnFocus = false,
        Size = UDim2.new(1, 0, 1, -2),
        Position = UDim2.new(0, 0, 0, 1),
        BorderSizePixel = 0,
        ZIndex = 1,
    }, references.elementContainer, { "InputBackground", "InputText", "InputPlaceholder" })

    createInstance("UICorner", { CornerRadius = UDim.new(0.25, 0) }, references.inputBox)
    createInstance("UIPadding", {
        PaddingLeft = UDim.new(0, 6),
        PaddingRight = UDim.new(0, 6),
    }, references.inputBox)

    references.inputBorder = createInstance("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, references.inputBox, "InputBorder")

    maid:GiveTask(references.inputBox.Focused:Connect(function()
        runStyle("buttonActivate", references.inputBorder, { Color = getThemeColor("InputBorderFocused") })
    end))

    maid:GiveTask(references.inputBox.FocusLost:Connect(function()
        runStyle("buttonDeactivate", references.inputBorder, { Color = getThemeColor("InputBorder") })
        self:SetValue(references.inputBox.Text)
        -- Show the stored value (it may have been rejected or normalised).
        references.inputBox.Text = self._value or ""
    end))

    self:BindFlag({ kind = "string", maxLength = properties.maxLength or 60 }, properties.defaultValue or "")

    return self
end

function Input:SetValueInternal(value: string, _shouldAnimate: boolean)
    local box = self._references.inputBox
    if box.Text ~= value then
        box.Text = value
    end

    self:SetSelected(value ~= "", false)
end

return Input
