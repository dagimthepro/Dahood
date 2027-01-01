--!nonstrict
-- Full-width action button (new; v3 had no button element). Styled with the
-- same theme entries as the other elements. properties.callback runs on click.

local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local ThemeService = require("@Menu/Services/Theme/ThemeService")
local BaseElement = require("@Menu/Services/Builder/Components/Base/BaseElement")
local Clickable = require("@Menu/Services/Builder/Properties/Clickable")
local Hoverable = require("@Menu/Services/Builder/Properties/Hoverable")
local Animation = require("@Shared/Utils/Animation")

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local runStyle = Animation.runStyle

local Button = {}
Button.__index = Button
setmetatable(Button, { __index = BaseElement })

function Button.new(properties: { [string]: any })
    properties.height = properties.height or 20
    properties.containerWidth = 1
    properties.noTextHoverEffect = true

    local self = BaseElement.new(properties)
    setmetatable(self, Button)

    local references = self._references
    local maid = self._maid

    -- The button replaces the row label.
    references.textLabel.Visible = false

    references.button = createInstance("TextButton", {
        FontFace = "Menu-Semibold",
        Text = properties.text or "Button",
        TextSize = 13,
        Size = UDim2.new(1, 0, 1, -2),
        Position = UDim2.new(0, 0, 0, 1),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        ZIndex = 1,
    }, references.elementContainer, { "ButtonBackground", "ButtonText" })

    createInstance("UICorner", { CornerRadius = UDim.new(0, 4) }, references.button)

    references.buttonBorder = createInstance("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, references.button, "ButtonBorder")

    local hoverable = maid:GiveTask(Hoverable.new(references.button))

    self:AddHoverCallback(function()
        runStyle("buttonHover", references.buttonBorder, { Color = getThemeColor("ButtonBorderHover") })
    end, hoverable)

    self:AddLeaveCallback(function()
        runStyle("buttonLeave", references.buttonBorder, { Color = getThemeColor("ButtonBorder") })
    end, hoverable)

    local clickable = maid:GiveTask(Clickable.new({ references.button }))
    self._clickable = clickable
    self._callback = properties.callback

    maid:GiveTask(clickable.onRelease:Connect(function()
        if self._locked then
            return
        end

        -- Brief press feedback.
        references.buttonBorder.Color = getThemeColor("ElementBorderSelected")
        runStyle("buttonDeactivate", references.buttonBorder, { Color = getThemeColor("ButtonBorderHover") })

        self.onChanged:Fire()

        local callback = self._callback
        if callback then
            local ok, err = pcall(callback)
            if not ok then
                warn("[Menu] button '" .. tostring(properties.text) .. "' failed: " .. tostring(err))
            end
        end
    end))

    return self
end

function Button:SetCallback(callback: () -> ())
    self._callback = callback
end

function Button:SetText(text: string)
    self._references.button.Text = text
end

return Button
