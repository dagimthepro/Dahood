--!nonstrict
-- The main menu window: tab bar plus pages built from a menu config
-- (from v3 Windows/MainWindow/MainWindow).
--
-- Menu config shape (see Experiences/*/Config/MenuConfig.luau):
--   { subTitle, tabs = { { title, image?, sections = { { title, side?, image?,
--     subsections = { { title, elements = { { element, title, elementProperties } } } } } } } } }

local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local BuilderService = require("@Menu/Services/Builder/BuilderService")
local MainWindowTab = require("@Menu/Windows/MainWindow/MainWindowTab")
local Window = require("@Menu/Services/Builder/Components/Window")
local Animation = require("@Shared/Utils/Animation")
local Maid = require("@Shared/Utils/Maid")

local createInstance = ThemedInstances.createInstance
local runStyle = Animation.runStyle

local MainWindow = {}
MainWindow.__index = MainWindow
setmetatable(MainWindow, { __index = Window })

function MainWindow.init(properties: { windowTitle: string, subTitle: string?, tabs: { any }? })
    local window = BuilderService.createUIObject("Window", {
        isDraggable = true,
        windowTitle = properties.windowTitle,
        subTitle = properties.subTitle,
        size = UDim2.fromOffset(560, 420),
        position = UDim2.new(0.5, -280, 0.5, -210),
    })
    setmetatable(window, MainWindow)

    local references = window._references

    window._tabs = {}
    window._tabsOrdered = {}
    window._selectedTab = nil
    window._tabMaid = window._maid:GiveTask(Maid.new())

    references.topRight = createInstance("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        BorderSizePixel = 0,
        Position = UDim2.new(1, -10, 0, 10),
        Size = UDim2.new(0, 0, 0, 30),
        ZIndex = 1,
        AutomaticSize = Enum.AutomaticSize.X,
    }, references.holderFrame, "WindowRightHeaderBackground")

    createInstance("UICorner", { CornerRadius = UDim.new(0, 6) }, references.topRight)
    createInstance("UIStroke", {}, references.topRight, "WindowRightHeaderBorder")

    references.tabSlider = createInstance("Frame", {
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 14,
    }, nil, "TabButtonSlideBackground")

    createInstance("UIStroke", {}, references.tabSlider, "TabButtonSlideBorder")
    createInstance("UICorner", { CornerRadius = UDim.new(0, 4) }, references.tabSlider)

    references.tabContainer = createInstance("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0, 2),
        Size = UDim2.new(0, 0, 1, -4),
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.X,
    }, references.topRight)

    createInstance("UIListLayout", {
        VerticalAlignment = Enum.VerticalAlignment.Center,
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, references.tabContainer)

    createInstance("UIPadding", {
        PaddingRight = UDim.new(0, 2),
        PaddingLeft = UDim.new(0, 2),
    }, references.tabContainer)

    for _, tabProperties in properties.tabs or {} do
        local tab = window:CreateTab(tabProperties)

        for _, sectionProperties in tabProperties.sections or {} do
            local section = tab:CreateSection(sectionProperties)

            for _, subsectionProperties in sectionProperties.subsections or {} do
                local subsection = section:CreateSubsection(subsectionProperties)

                for _, elementProperties in subsectionProperties.elements or {} do
                    subsection:CreateElement(elementProperties)
                end
            end
        end
    end

    return window
end

function MainWindow:CreateTab(properties: { title: string, image: string? })
    local tabButton = BuilderService.createUIObject("TabButton", {
        title = properties.title,
        image = properties.image,
    })

    local order = #self._tabsOrdered + 1
    tabButton.holderFrame.LayoutOrder = order
    tabButton.holderFrame.Parent = self._references.tabContainer
    self._tabMaid:GiveTask(tabButton)

    local tab = MainWindowTab.new({ tabButton = tabButton })
    tab._references.tabFrame.Parent = self._references.holderFrame
    self._tabMaid:GiveTask(tab)

    self._tabs[properties.title] = tab
    self._tabsOrdered[order] = tab

    if order == 1 then
        self:SetSelectedTab(properties.title)
    end

    self._tabMaid:GiveTask(tabButton._clickable.onRelease:Connect(function()
        self:SetSelectedTab(properties.title)
    end))

    return tab
end

function MainWindow:SetSelectedTab(tabName: string)
    local tab = self._tabs[tabName]
    if not tab or tab == self._selectedTab then
        return
    end

    local lastTab = self._selectedTab
    if lastTab then
        lastTab:Unselect()
    end

    tab:Select()
    self._selectedTab = tab

    local references = self._references
    local tabSlider = references.tabSlider
    local buttonFrame = tab._tabButton.holderFrame

    if not tabSlider.Parent then
        tabSlider.Parent = buttonFrame
        tabSlider.Position = UDim2.new(0, 0, 0, 0)
        return
    end

    local tabFrame = tab._references.tabFrame
    tabFrame.Position = UDim2.new(0, 9, 0, 43)
    runStyle("tabDrop", tabFrame, { Position = UDim2.new(0, 9, 0, 51) })

    -- Slide the highlight from the old button to the new one.
    local lastAbsolute = tabSlider.AbsolutePosition
    tabSlider.Parent = buttonFrame
    tabSlider.Position = UDim2.new(0, lastAbsolute.X - buttonFrame.AbsolutePosition.X, 0, 0)

    runStyle("tabSlide", tabSlider, { Position = UDim2.new(0, 0, 0, 0) })
end

function MainWindow:GetTabNames(): { string }
    local names = {}
    for index, tab in self._tabsOrdered do
        names[index] = tab._tabButton._references.buttonText.Text
    end

    return names
end

return MainWindow
