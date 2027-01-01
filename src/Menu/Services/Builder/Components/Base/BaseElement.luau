--!nonstrict
-- Shared row layout and value handling for menu elements
-- (from v3 Builder/Components/Base/BaseElement).
--
-- Added: flag binding. v3 stored values but never delivered them anywhere;
-- BaseElement:BindFlag now registers the element's flag with FlagService, user
-- changes are written there, and changes from commands or configs update the
-- element without echoing back.

local HudObjectComponent = require("@Menu/Services/Builder/Classes/HudObjectComponent")
local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local ThemeService = require("@Menu/Services/Theme/ThemeService")
local ElementUtils = require("@Menu/Services/Builder/Utils/ElementUtils")
local FlagService = require("@Menu/Services/Flags/FlagService")
local FlagValidator = require("@Menu/Services/Flags/FlagValidator")
local Animation = require("@Shared/Utils/Animation")
local Signal = require("@Shared/Utils/Signal")

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local applyProperty = ElementUtils.applyProperty
local runStyle = Animation.runStyle

local TEXT_PROPERTIES = {
    selected = "ElementTextSelected",
    unselected = "ElementTextUnselected",
}

local BaseElement = {}
BaseElement.__index = BaseElement
setmetatable(BaseElement, { __index = HudObjectComponent })

export type BaseElement = HudObjectComponent.HudObjectComponent & {
    onChanged: Signal.Signal,
    _value: any,
    _flag: string?,
    _locked: boolean,
    _selected: boolean,
}

function BaseElement.new(properties: { [string]: any }): BaseElement
    properties.isHoverable = true

    local references = {}

    references.holderFrame = createInstance("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, properties.height or 16),
        BorderSizePixel = 0,
        ZIndex = 15,
    })

    references.textLabel = createInstance("TextLabel", {
        FontFace = "Menu-Semibold",
        Text = properties.text or "New Element",
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 0, 1, 0),
        BorderSizePixel = 0,
        ZIndex = 16,
        TextSize = 14,
    }, references.holderFrame, "ElementTextUnselected")

    references.elementContainer = createInstance("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(properties.containerWidth or 0.6, 0, 1, 0),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
    }, references.holderFrame)

    properties.holderFrame = references.holderFrame

    local self = HudObjectComponent.new(properties)
    setmetatable(self, BaseElement)

    self._references = references
    self.onChanged = self._maid:GiveTask(Signal.new())
    self._value = nil
    self._flag = properties.flag
    self._locked = false
    self._selected = false

    if not properties.noTextHoverEffect then
        self:AddHoverCallback(function()
            runStyle("buttonHover", references.textLabel, {
                TextColor3 = getThemeColor(self._selected and "ElementTextSelectedHover" or "ElementTextHover"),
            })
        end)

        self:AddLeaveCallback(function()
            runStyle("buttonLeave", references.textLabel, {
                TextColor3 = getThemeColor(self._selected and "ElementTextSelected" or "ElementTextUnselected"),
            })
        end)
    end

    return self
end

-- Called by subclasses once their visuals exist. Without a flag the element
-- just shows defaultValue.
function BaseElement:BindFlag(meta: FlagService.Meta, defaultValue: any)
    local flag = self._flag

    if not flag then
        self._value = defaultValue
        self:SetValueInternal(defaultValue, false)
        return
    end

    self._value = FlagService.register(flag, meta, defaultValue)
    self:SetValueInternal(self._value, false)

    self._maid:GiveTask(FlagService.onChanged(flag, function(value, source)
        if source == self then
            return
        end

        self._value = value
        self:SetValueInternal(value, true)
        self.onChanged:Fire(value)
    end))
end

-- User-initiated change.
function BaseElement:SetValue(value: any)
    if self._locked then
        return
    end

    local flag = self._flag
    if flag then
        local ok = FlagService.set(flag, value, self)
        if not ok then
            -- Rejected by validation: redraw the stored value.
            self:SetValueInternal(self._value, true)
            return
        end

        value = FlagService.get(flag)
    end

    if FlagValidator.equals(self._value, value) then
        return
    end

    self._value = value
    self:SetValueInternal(value, true)
    self.onChanged:Fire(value)
end

function BaseElement:GetValue(): any
    return FlagValidator.copy(self._value)
end

function BaseElement:SetValueInternal(_value: any, _shouldAnimate: boolean)
    -- Implemented by subclasses.
end

function BaseElement:SetSelectedInternal(_isSelected: boolean, _shouldAnimate: boolean)
    -- Implemented by subclasses.
end

function BaseElement:SetSelected(isSelected: boolean, shouldAnimate: boolean)
    if self._selected == isSelected then
        return
    end

    self._selected = isSelected
    self:SetSelectedInternal(isSelected, shouldAnimate)

    local newProperty = isSelected and TEXT_PROPERTIES.selected or TEXT_PROPERTIES.unselected
    local oldProperty = isSelected and TEXT_PROPERTIES.unselected or TEXT_PROPERTIES.selected

    applyProperty(
        self._references.textLabel,
        { newProperty, oldProperty },
        isSelected and "buttonActivate" or "buttonDeactivate",
        shouldAnimate
    )
end

function BaseElement:SetText(text: string)
    self._references.textLabel.Text = text
end

function BaseElement:SetLocked(isLocked: boolean)
    self._locked = isLocked
end

function BaseElement:AddHoverCallback(callback: () -> (), customHoverable: HudObjectComponent.Hoverable?)
    local hoverable = customHoverable or self._hoverable

    return self._maid:GiveTask(hoverable.onHover:Connect(function()
        if not self._locked then
            callback()
        end
    end))
end

function BaseElement:AddLeaveCallback(callback: () -> (), customHoverable: HudObjectComponent.Hoverable?)
    local hoverable = customHoverable or self._hoverable

    return self._maid:GiveTask(hoverable.onLeave:Connect(function()
        if not self._locked then
            callback()
        end
    end))
end

return BaseElement
