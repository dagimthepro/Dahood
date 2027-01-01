--!nonstrict
-- Single- or multi-select dropdown (from v3 Builder/Components/Dropdown).
--
-- Completed from v3: SetValueInternal was empty and the box had no click
-- handler, so the dropdown could not open or hold a value. Single-select
-- (maximumSelected = 1) stores an option name; multi-select stores a list.

local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local ThemeService = require("@Menu/Services/Theme/ThemeService")
local ElementUtils = require("@Menu/Services/Builder/Utils/ElementUtils")
local BaseElement = require("@Menu/Services/Builder/Components/Base/BaseElement")
local DropdownFrame = require("@Menu/Services/Builder/Components/Shared/DropdownFrame")
local Clickable = require("@Menu/Services/Builder/Properties/Clickable")
local Hoverable = require("@Menu/Services/Builder/Properties/Hoverable")
local Animation = require("@Shared/Utils/Animation")

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local applyProperty = ElementUtils.applyProperty
local runStyle = Animation.runStyle

local DropdownProperties = {
    selected = {
        dropdownBox = "ElementBackgroundSelected",
        boxBorder = "ElementBorderSelected",
        boxLabel = "DropdownBoxTextSelected",
        boxArrow = "DropdownBoxTextSelected",
    },
    unselected = {
        dropdownBox = "ElementBackgroundUnselected",
        boxBorder = "ElementBorderUnselected",
        boxLabel = "DropdownBoxTextUnselected",
        boxArrow = "DropdownBoxTextUnselected",
    },
}

local Dropdown = {}
Dropdown.__index = Dropdown
setmetatable(Dropdown, { __index = BaseElement })

function Dropdown.new(properties: { [string]: any })
    local self = BaseElement.new(properties)
    setmetatable(self, Dropdown)

    local references = self._references
    local maid = self._maid

    self._options = properties.options or {}
    self._minimumSelected = properties.minimumSelected or 0
    self._maximumSelected = properties.maximumSelected or 1
    self._isMulti = self._maximumSelected ~= 1

    assert(#self._options > 0, "dropdown '" .. tostring(properties.text) .. "' has no options")

    references.dropdownBox = createInstance("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        BorderSizePixel = 0,
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 0, 1, -2),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = "",
        AutoButtonColor = false,
    }, references.elementContainer, "ElementBackgroundUnselected")

    createInstance("UIListLayout", {
        VerticalAlignment = Enum.VerticalAlignment.Center,
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, references.dropdownBox)

    createInstance("UICorner", { CornerRadius = UDim.new(0.25, 0) }, references.dropdownBox)

    references.boxBorder = createInstance("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, references.dropdownBox, "ElementBorderUnselected")

    createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 2),
        PaddingBottom = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 5),
        PaddingLeft = UDim.new(0, 5),
    }, references.dropdownBox)

    references.boxLabel = createInstance("TextLabel", {
        FontFace = "Menu-Bold",
        Text = "None",
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd,
        BorderSizePixel = 0,
        TextSize = 11,
        LayoutOrder = 1,
    }, references.dropdownBox, "DropdownBoxTextUnselected")

    -- Text arrow instead of the v3 "Dropdown" image, so no asset is required.
    references.boxArrow = createInstance("TextLabel", {
        FontFace = "Menu-Bold",
        Text = "v",
        Size = UDim2.new(0, 7, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        TextSize = 9,
        LayoutOrder = 2,
    }, references.dropdownBox, "DropdownBoxTextUnselected")

    local boxHoverable = maid:GiveTask(Hoverable.new(references.dropdownBox))

    self:AddHoverCallback(function()
        runStyle("buttonHover", references.boxBorder, { Color = getThemeColor("ElementBorderHover") })
    end, boxHoverable)

    self:AddLeaveCallback(function()
        runStyle("buttonLeave", references.boxBorder, {
            Color = getThemeColor(self._selected and "ElementBorderSelected" or "ElementBorderUnselected"),
        })
    end, boxHoverable)

    local clickable = maid:GiveTask(Clickable.new({ references.dropdownBox }))
    self._clickable = clickable

    maid:GiveTask(clickable.onRelease:Connect(function()
        if self._locked then
            return
        end

        DropdownFrame.open(self, references.dropdownBox, self._options, self:_selectedSet(), function(optionName)
            self:_choose(optionName)
        end)
    end))

    maid:GiveTask(function()
        if DropdownFrame.isOwnedBy(self) then
            DropdownFrame.close()
        end
    end)

    local defaultValue = properties.defaultValue
    if self._isMulti then
        self:BindFlag({
            kind = "options",
            options = self._options,
            minSelected = self._minimumSelected,
            maxSelected = self._maximumSelected,
        }, type(defaultValue) == "table" and defaultValue or {})
    else
        self:BindFlag({
            kind = "option",
            options = self._options,
        }, defaultValue or self._options[1])
    end

    return self
end

function Dropdown:_selectedSet(): { [string]: boolean }
    local set = {}
    local value = self._value

    if type(value) == "table" then
        for _, optionName in value do
            set[optionName] = true
        end
    elseif type(value) == "string" then
        set[value] = true
    end

    return set
end

function Dropdown:_choose(optionName: string)
    if not self._isMulti then
        self:SetValue(optionName)
        DropdownFrame.close()
        return
    end

    local list = table.clone(self._value or {})
    local index = table.find(list, optionName)

    if index then
        if #list <= self._minimumSelected then
            return
        end

        table.remove(list, index)
    else
        if #list >= self._maximumSelected then
            return
        end

        table.insert(list, optionName)
    end

    self:SetValue(list)
    DropdownFrame.refresh(self, self:_selectedSet())
end

function Dropdown:SetValueInternal(value: any, shouldAnimate: boolean)
    local text

    if type(value) == "table" then
        if #value == 0 then
            text = "None"
        elseif #value <= 2 then
            text = table.concat(value, ", ")
        else
            text = #value .. " selected"
        end
    else
        text = tostring(value or "None")
    end

    self._references.boxLabel.Text = text
    self:SetSelected(type(value) == "string" or (type(value) == "table" and #value > 0), shouldAnimate)

    if DropdownFrame.isOwnedBy(self) then
        DropdownFrame.refresh(self, self:_selectedSet())
    end
end

function Dropdown:SetSelectedInternal(isSelected: boolean, shouldAnimate: boolean)
    local references = self._references
    local newProperties = isSelected and DropdownProperties.selected or DropdownProperties.unselected
    local oldProperties = isSelected and DropdownProperties.unselected or DropdownProperties.selected

    for referenceName, themeProperty in newProperties do
        applyProperty(
            references[referenceName],
            { themeProperty, oldProperties[referenceName] },
            isSelected and "buttonActivate" or "buttonDeactivate",
            shouldAnimate
        )
    end
end

return Dropdown
