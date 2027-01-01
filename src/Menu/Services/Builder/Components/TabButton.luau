--!nonstrict
-- Tab header button (from v3 Builder/Components/TabButton; unchanged apart from
-- the icon being optional and text measurement using the resolved font).

local HudObjectComponent = require("@Menu/Services/Builder/Classes/HudObjectComponent")
local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local ThemeService = require("@Menu/Services/Theme/ThemeService")
local AssetsManager = require("@Loader/Services/Assets/AssetsManager")
local Animation = require("@Shared/Utils/Animation")
local Gui = require("@Shared/Utils/Gui")

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local updateLink = ThemeService.updateLink
local runStyle = Animation.runStyle

local TabButton = {}
TabButton.__index = TabButton
setmetatable(TabButton, { __index = HudObjectComponent })

function TabButton.new(properties: { [string]: any })
    local title = properties.title
    local hasIcon = properties.image ~= nil and AssetsManager.getImage(properties.image) ~= nil
    local textOffset = hasIcon and 22 or 8

    local references = {}

    references.holderFrame = createInstance("TextButton", {
        Selectable = false,
        ZIndex = 16,
        Size = UDim2.new(0, 0, 0, 25),
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Text = "",
        BorderSizePixel = 0,
    })

    references.buttonText = createInstance("TextLabel", {
        FontFace = "Menu-Semibold",
        Text = title,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(0, textOffset, 0, 0),
        BorderSizePixel = 0,
        ZIndex = 15,
        TextSize = 14,
    }, references.holderFrame, "TabButtonTextUnselected")

    references.buttonImage = createInstance("ImageLabel", {
        Size = UDim2.new(0, 14, 0, 14),
        AnchorPoint = Vector2.new(0, 0.5),
        Image = properties.image or "",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 4, 0.5, 0),
        ZIndex = 15,
        BorderSizePixel = 0,
        Visible = hasIcon,
    }, references.holderFrame, "TabButtonImageUnselected")

    properties.holderFrame = references.holderFrame
    properties.isHoverable = true
    properties.isClickable = true

    local self = HudObjectComponent.new(properties)
    setmetatable(self, TabButton)

    self._references = references
    self._isSelected = false

    local textSize = Gui.getTextSize(title, references.buttonText.FontFace, 14)
    references.holderFrame.Size = UDim2.new(0, textSize.X + textOffset + 6, 0, 25)

    self._maid:GiveTask(self._hoverable.onHover:Connect(function()
        if self._isSelected then
            return
        end

        runStyle("buttonHover", references.buttonText, { TextColor3 = getThemeColor("TabButtonTextHover") })
        runStyle("buttonHover", references.buttonImage, { ImageColor3 = getThemeColor("TabButtonImageHover") })
    end))

    self._maid:GiveTask(self._hoverable.onLeave:Connect(function()
        if self._isSelected then
            return
        end

        runStyle("buttonLeave", references.buttonText, { TextColor3 = getThemeColor("TabButtonTextUnselected") })
        runStyle("buttonLeave", references.buttonImage, { ImageColor3 = getThemeColor("TabButtonImageUnselected") })
    end))

    return self
end

function TabButton:SetSelected(isSelected: boolean)
    if self._isSelected == isSelected then
        return
    end

    self._isSelected = isSelected

    local references = self._references

    if isSelected then
        runStyle("buttonActivate", references.buttonText, { TextColor3 = getThemeColor("TabButtonTextSelected") })
        runStyle("buttonActivate", references.buttonImage, { ImageColor3 = getThemeColor("TabButtonImageSelected") })
        updateLink(references.buttonImage, "TabButtonImageUnselected", "TabButtonImageSelected", true)
        updateLink(references.buttonText, "TabButtonTextUnselected", "TabButtonTextSelected", true)
    else
        runStyle("buttonDeactivate", references.buttonImage, { ImageColor3 = getThemeColor("TabButtonImageUnselected") })
        runStyle("buttonDeactivate", references.buttonText, { TextColor3 = getThemeColor("TabButtonTextUnselected") })
        updateLink(references.buttonImage, "TabButtonImageSelected", "TabButtonImageUnselected", true)
        updateLink(references.buttonText, "TabButtonTextSelected", "TabButtonTextUnselected", true)
    end
end

return TabButton
