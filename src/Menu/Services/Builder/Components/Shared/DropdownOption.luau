--!nonstrict
-- One row in the shared dropdown list (from v3 Builder/Components/Shared/DropdownOption).
--
-- Fixed from v3: SetSelected relinked from "DropdownOptionTextUnelected" (typo,
-- not a theme entry, errors in ThemeService), rows were never parented, and
-- the check mark depended on an image asset; a small indicator frame is used.

local HudObjectComponent = require("@Menu/Services/Builder/Classes/HudObjectComponent")
local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local ThemeService = require("@Menu/Services/Theme/ThemeService")
local Animation = require("@Shared/Utils/Animation")

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local runStyle = Animation.runStyle

local DropdownOption = {}
DropdownOption.__index = DropdownOption
setmetatable(DropdownOption, { __index = HudObjectComponent })

function DropdownOption.new(optionName: string, parent: Instance, layoutOrder: number)
    local holderFrame = createInstance("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 18),
        LayoutOrder = layoutOrder,
        ZIndex = 1,
    }, parent, "DropdownOptionHoverBackground")

    createInstance("UICorner", { CornerRadius = UDim.new(0, 3) }, holderFrame)

    local self = HudObjectComponent.new({
        holderFrame = holderFrame,
        isClickable = true,
        isHoverable = true,
    })
    setmetatable(self, DropdownOption)

    self.optionName = optionName
    self.isSelected = false

    local references = self._references

    references.optionLabel = createInstance("TextLabel", {
        FontFace = "Menu-Bold",
        Text = optionName,
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 6, 0, 0),
        Size = UDim2.new(1, -22, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextSize = 11,
        ZIndex = 1,
    }, holderFrame, "DropdownOptionTextUnselected")

    references.indicator = createInstance("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -6, 0.5, 0),
        Size = UDim2.new(0, 5, 0, 5),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 1,
    }, holderFrame, "DropdownOptionIndicator")

    createInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, references.indicator)

    self._maid:GiveTask(self._hoverable.onHover:Connect(function()
        runStyle("buttonHover", holderFrame, { BackgroundTransparency = 0 })
        runStyle("buttonHover", references.optionLabel, { TextColor3 = getThemeColor("DropdownOptionTextHover") })
    end))

    self._maid:GiveTask(self._hoverable.onLeave:Connect(function()
        runStyle("buttonLeave", holderFrame, { BackgroundTransparency = 1 })
        runStyle("buttonLeave", references.optionLabel, {
            TextColor3 = getThemeColor(self.isSelected and "DropdownOptionTextSelected" or "DropdownOptionTextUnselected"),
        })
    end))

    return self
end

function DropdownOption:SetSelected(isSelected: boolean)
    if self.isSelected == isSelected then
        return
    end

    self.isSelected = isSelected

    local references = self._references
    references.indicator.Visible = isSelected

    if isSelected then
        ThemeService.updateLink(references.optionLabel, "DropdownOptionTextUnselected", "DropdownOptionTextSelected")
    else
        ThemeService.updateLink(references.optionLabel, "DropdownOptionTextSelected", "DropdownOptionTextUnselected")
    end
end

function DropdownOption:Destroy()
    local references = self._references
    ThemeService.unlinkInstance(references.optionLabel, "DropdownOptionTextSelected")
    ThemeService.unlinkInstance(references.optionLabel, "DropdownOptionTextUnselected")
    ThemeService.unlinkInstance(references.indicator, "DropdownOptionIndicator")
    ThemeService.unlinkInstance(self.holderFrame, "DropdownOptionHoverBackground")

    HudObjectComponent.Destroy(self)
end

return DropdownOption
