--!nonstrict
-- Wrapped informational text (new). Not bound to a flag.

local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local HudObjectComponent = require("@Menu/Services/Builder/Classes/HudObjectComponent")
local Signal = require("@Shared/Utils/Signal")

local createInstance = ThemedInstances.createInstance

local Label = {}
Label.__index = Label
setmetatable(Label, { __index = HudObjectComponent })

function Label.new(properties: { [string]: any })
    local holderFrame = createInstance("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BorderSizePixel = 0,
        ZIndex = 15,
    })

    local self = HudObjectComponent.new({ holderFrame = holderFrame })
    setmetatable(self, Label)

    self.onChanged = self._maid:GiveTask(Signal.new())

    self._references.textLabel = createInstance("TextLabel", {
        FontFace = "Menu-Semibold",
        Text = properties.text or "",
        TextSize = 12,
        TextWrapped = true,
        RichText = false,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BorderSizePixel = 0,
        ZIndex = 1,
    }, holderFrame, "LabelText")

    return self
end

function Label:SetText(text: string)
    self._references.textLabel.Text = text
end

return Label
