--!nonstrict
-- A titled box with subsection tabs (from v3 Windows/MainWindow/MainWindowSection).
--
-- Fixed from v3: the section had AutomaticSize while its children were sized
-- relative to it, so it never grew with its elements; the underline waited in
-- an unbounded loop for the header to be laid out.

local MainWindowSubsection = require("@Menu/Windows/MainWindow/MainWindowSubsection")
local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local BuilderService = require("@Menu/Services/Builder/BuilderService")
local Animation = require("@Shared/Utils/Animation")
local Maid = require("@Shared/Utils/Maid")

local createInstance = ThemedInstances.createInstance

local LAYOUT_TIMEOUT = 2

local MainWindowSection = {}
MainWindowSection.__index = MainWindowSection

function MainWindowSection.new(properties: { title: string?, image: string?, layoutOrder: number? })
    local references = {}

    references.holderFrame = createInstance("Frame", {
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = properties.layoutOrder or 0,
        ZIndex = 1,
    }, nil, "SectionBorder")

    createInstance("UICorner", { CornerRadius = UDim.new(0, 6) }, references.holderFrame)
    createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 1),
        PaddingBottom = UDim.new(0, 1),
        PaddingLeft = UDim.new(0, 1),
        PaddingRight = UDim.new(0, 1),
    }, references.holderFrame)

    references.inside = createInstance("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BorderSizePixel = 0,
        ZIndex = 1,
    }, references.holderFrame, "SectionBackground")

    createInstance("UICorner", { CornerRadius = UDim.new(0, 6) }, references.inside)

    references.header = createInstance("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        ZIndex = 2,
        BorderSizePixel = 0,
    }, references.inside, "SectionHeaderBackground")

    createInstance("UICorner", { CornerRadius = UDim.new(0, 6) }, references.header)

    -- Squares off the header's bottom corners.
    createInstance("Frame", {
        Size = UDim2.new(1, 0, 0.5, 0),
        Position = UDim2.new(0, 0, 0.5, 0),
        ZIndex = 1,
        BorderSizePixel = 0,
    }, references.header, "SectionHeaderBackground")

    createInstance("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        ZIndex = 4,
        BorderSizePixel = 0,
    }, references.header, "SectionBorder")

    if properties.image then
        createInstance("ImageLabel", {
            Size = UDim2.new(0, 11, 0, 11),
            AnchorPoint = Vector2.new(0, 0.5),
            Image = properties.image,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 7, 0.5, 0),
            ZIndex = 4,
            BorderSizePixel = 0,
        }, references.header, "SectionHeaderImage")
    end

    createInstance("Frame", {
        Size = UDim2.new(0, 1, 0, 5),
        Position = UDim2.new(0, 12, 0, 18),
        ZIndex = 4,
        BorderSizePixel = 0,
    }, references.header, "SectionHeaderLine")

    references.headerBottomLine = createInstance("Frame", {
        Size = UDim2.new(0, 54, 0, 1),
        Position = UDim2.new(0, 13, 0, 22),
        ZIndex = 4,
        BorderSizePixel = 0,
    }, references.header, "SectionHeaderLine")

    references.subsectionHolder = createInstance("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 21, 0, 0),
        Size = UDim2.new(1, -30, 0, 24),
        BorderSizePixel = 0,
        ZIndex = 4,
    }, references.header)

    createInstance("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirection = Enum.FillDirection.Horizontal,
    }, references.subsectionHolder)

    references.body = createInstance("Frame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 0, 30),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 2,
    }, references.inside)

    createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 7),
        PaddingBottom = UDim.new(0, 9),
        PaddingLeft = UDim.new(0, 9),
        PaddingRight = UDim.new(0, 9),
    }, references.body)

    local self = setmetatable({
        _references = references,
        _subsections = {},
        _subsectionsOrdered = {},
        _selectedSubsection = nil,
        _maid = Maid.new(),
    }, MainWindowSection)

    self._maid:GiveTask(references.holderFrame)

    return self
end

function MainWindowSection:SetSelectedSubsection(subsection)
    local last = self._selectedSubsection
    if last == subsection then
        return
    end

    if last then
        last:Unselect()
    end

    subsection:Select()
    self._selectedSubsection = subsection

    local button = subsection._subsectionButton.holderFrame
    local started = os.clock()

    while button.AbsoluteSize.X == 0 and os.clock() - started < LAYOUT_TIMEOUT do
        task.wait()
    end

    local bottomLine = self._references.headerBottomLine
    local width = (button.AbsolutePosition.X - bottomLine.AbsolutePosition.X) + 4 + button.AbsoluteSize.X

    Animation.runStyle("sectionLine", bottomLine, { Size = UDim2.new(0, math.max(width, 8), 0, 1) })
end

function MainWindowSection:CreateSubsection(properties: { title: string })
    local button = BuilderService.createUIObject("SubsectionButton", { title = properties.title })
    button.holderFrame.LayoutOrder = #self._subsectionsOrdered + 1
    button.holderFrame.Parent = self._references.subsectionHolder
    self._maid:GiveTask(button)

    local subsection = MainWindowSubsection.new({
        subsectionButton = button,
        parent = self._references.body,
    })
    self._maid:GiveTask(subsection)

    local isFirst = #self._subsectionsOrdered == 0

    self._subsections[properties.title] = subsection
    table.insert(self._subsectionsOrdered, subsection)

    self._maid:GiveTask(button._clickable.onRelease:Connect(function()
        self:SetSelectedSubsection(subsection)
    end))

    if isFirst then
        task.spawn(self.SetSelectedSubsection, self, subsection)
    end

    return subsection
end

function MainWindowSection:Destroy()
    self._maid:DoCleaning()
end

return MainWindowSection
