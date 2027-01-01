--!nonstrict
-- Subsection header button (from v3 Builder/Components/SubsectionButton).

local HudObjectComponent = require("@Menu/Services/Builder/Classes/HudObjectComponent")
local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local ThemeService = require("@Menu/Services/Theme/ThemeService")
local Animation = require("@Shared/Utils/Animation")

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local updateLink = ThemeService.updateLink
local runStyle = Animation.runStyle

local SubsectionButton = {}
SubsectionButton.__index = SubsectionButton
setmetatable(SubsectionButton, { __index = HudObjectComponent })

function SubsectionButton.new(properties: { [string]: any })
    local holderFrame = createInstance("TextButton", {
        FontFace = "Menu-Bold",
        Selectable = false,
        ZIndex = 16,
        TextSize = 11,
        Size = UDim2.new(0, 0, 0, 25),
        Text = string.upper(properties.title),
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.X,
    }, nil, "SectionHeaderTextUnselected")

    properties.holderFrame = holderFrame
    properties.isHoverable = true
    properties.isClickable = true

    local self = HudObjectComponent.new(properties)
    setmetatable(self, SubsectionButton)

    self._references = { holderFrame = holderFrame }
    self._isSelected = false

    self._maid:GiveTask(self._hoverable.onHover:Connect(function()
        if not self._isSelected then
            runStyle("buttonHover", holderFrame, { TextColor3 = getThemeColor("SectionHeaderTextHover") })
        end
    end))

    self._maid:GiveTask(self._hoverable.onLeave:Connect(function()
        if not self._isSelected then
            runStyle("buttonLeave", holderFrame, { TextColor3 = getThemeColor("SectionHeaderTextUnselected") })
        end
    end))

    return self
end

function SubsectionButton:SetSelected(isSelected: boolean)
    if self._isSelected == isSelected then
        return
    end

    self._isSelected = isSelected

    local holderFrame = self.holderFrame
    local style = isSelected and "buttonActivate" or "buttonDeactivate"

    if isSelected then
        runStyle(style, holderFrame, { TextColor3 = getThemeColor("SectionHeaderTextSelected") })
        updateLink(holderFrame, "SectionHeaderTextUnselected", "SectionHeaderTextSelected", true)
    else
        runStyle(style, holderFrame, { TextColor3 = getThemeColor("SectionHeaderTextUnselected") })
        updateLink(holderFrame, "SectionHeaderTextSelected", "SectionHeaderTextUnselected", true)
    end
end

return SubsectionButton
