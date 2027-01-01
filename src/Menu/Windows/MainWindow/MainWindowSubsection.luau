--!nonstrict
-- One page of elements inside a section (from v3 Windows/MainWindow/MainWindowSubsection).
-- Changed: elements get an explicit LayoutOrder (v3 relied on undefined tie
-- ordering) and the holder sizes itself to its content.

local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local BuilderService = require("@Menu/Services/Builder/BuilderService")
local Maid = require("@Shared/Utils/Maid")

local createInstance = ThemedInstances.createInstance

local MainWindowSubsection = {}
MainWindowSubsection.__index = MainWindowSubsection

function MainWindowSubsection.new(properties: { subsectionButton: any, parent: Instance })
    local references = {}

    references.elementHolder = createInstance("Frame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, properties.parent)

    createInstance("UIListLayout", {
        Padding = UDim.new(0, 5),
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, references.elementHolder)

    local self = setmetatable({
        _references = references,
        _isSelected = false,
        _elements = {},
        _elementsOrdered = {},
        _subsectionButton = properties.subsectionButton,
        _maid = Maid.new(),
    }, MainWindowSubsection)

    self._maid:GiveTask(references.elementHolder)

    return self
end

function MainWindowSubsection:Select()
    if self._isSelected then
        return
    end

    self._isSelected = true
    self._references.elementHolder.Visible = true
    self._subsectionButton:SetSelected(true)
end

function MainWindowSubsection:Unselect()
    if not self._isSelected then
        return
    end

    self._isSelected = false
    self._references.elementHolder.Visible = false
    self._subsectionButton:SetSelected(false)
end

function MainWindowSubsection:CreateElement(properties: { element: string, title: string?, elementProperties: { [string]: any }? })
    local elementProperties = table.clone(properties.elementProperties or {})
    elementProperties.text = elementProperties.text or properties.title

    local element = BuilderService.createUIObject(properties.element, elementProperties)

    local order = #self._elementsOrdered + 1
    element.holderFrame.LayoutOrder = order
    element.holderFrame.Parent = self._references.elementHolder

    self._elementsOrdered[order] = element
    self._elements[properties.title or tostring(order)] = element
    self._maid:GiveTask(element)

    return element
end

function MainWindowSubsection:Destroy()
    self._maid:DoCleaning()
end

return MainWindowSubsection
