--!nonstrict
-- A tab page with two columns of sections (from v3 Windows/MainWindow/MainWindowTab).
-- Changed: sections go to the column named in the config (side = "left"/"right",
-- default alternating) instead of v3's frame-by-frame height measuring.

local MainWindowSection = require("@Menu/Windows/MainWindow/MainWindowSection")
local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local Maid = require("@Shared/Utils/Maid")

local createInstance = ThemedInstances.createInstance

local MainWindowTab = {}
MainWindowTab.__index = MainWindowTab

local function createColumn(parent: Instance, isRight: boolean): Frame
    local column = createInstance("Frame", {
        AnchorPoint = Vector2.new(isRight and 1 or 0, 0),
        Position = UDim2.new(isRight and 1 or 0, 0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(0.5, -5, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 1,
    }, parent)

    createInstance("UIListLayout", {
        Padding = UDim.new(0, 10),
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, column)

    return column
end

function MainWindowTab.new(properties: { tabButton: any })
    local references = {}

    references.tabFrame = createInstance("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 9, 0, 51),
        Size = UDim2.new(1, -18, 1, -53),
        ZIndex = 12,
        Visible = false,
    })

    references.sectionContainer = createInstance("ScrollingFrame", {
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollBarThickness = 3,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ElasticBehavior = Enum.ElasticBehavior.Never,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Selectable = false,
        BorderSizePixel = 0,
        ZIndex = 1,
    }, references.tabFrame, "DropdownOptionScrollBar")

    createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 6),
    }, references.sectionContainer)

    references.left = createColumn(references.sectionContainer, false)
    references.right = createColumn(references.sectionContainer, true)

    local self = setmetatable({
        _tabButton = properties.tabButton,
        _isVisible = false,
        _references = references,
        _sections = {},
        _sectionsOrdered = {},
        _maid = Maid.new(),
    }, MainWindowTab)

    self._maid:GiveTask(references.tabFrame)

    return self
end

function MainWindowTab:Select()
    if self._isVisible then
        return
    end

    self._isVisible = true
    self._references.tabFrame.Visible = true
    self._tabButton:SetSelected(true)
end

function MainWindowTab:Unselect()
    if not self._isVisible then
        return
    end

    self._isVisible = false
    self._references.tabFrame.Visible = false
    self._tabButton:SetSelected(false)
end

function MainWindowTab:CreateSection(properties: { title: string, image: string?, side: string? })
    local index = #self._sectionsOrdered + 1
    local side = properties.side or (index % 2 == 1 and "left" or "right")

    local section = MainWindowSection.new({
        title = properties.title,
        image = properties.image,
        layoutOrder = index,
    })

    section._references.holderFrame.Parent = side == "right" and self._references.right or self._references.left

    self._sections[properties.title] = section
    self._sectionsOrdered[index] = section
    self._maid:GiveTask(section)

    return section
end

function MainWindowTab:Destroy()
    self._maid:DoCleaning()
end

return MainWindowTab
