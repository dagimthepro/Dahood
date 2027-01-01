--!nonstrict
-- The single floating option list shared by every Dropdown
-- (from v3 Builder/Components/Shared/DropdownFrame).
--
-- Fixed/completed from v3: addOption created rows with no parent, removeOption
-- was empty, open() never filled the list, FONT was resolved at require time
-- (before any font was loaded) and the hover-leave colours were inverted.

local DropdownOption = require("@Menu/Services/Builder/Components/Shared/DropdownOption")
local ThemedInstances = require("@Menu/Services/Builder/ThemedInstances")
local Animation = require("@Shared/Utils/Animation")
local Maid = require("@Shared/Utils/Maid")
local Gui = require("@Shared/Utils/Gui")
local Env = require("@Shared/Utils/Env")

local UserInputService = Env.service("UserInputService")

local createInstance = ThemedInstances.createInstance

local ROW_HEIGHT = 18
local ROW_PADDING = 2
local MAX_VISIBLE_ROWS = 6

local DropdownFrame = {
    isVisible = false,
    _owner = nil :: any,
    _anchor = nil :: GuiObject?,
    _frame = nil :: ScrollingFrame?,
    _options = {} :: { any },
    _onSelect = nil :: ((string) -> ())?,
    _maid = Maid.new(),
}

local function isPointInside(guiObject: GuiObject?, point: Vector2): boolean
    if not guiObject then
        return false
    end

    local position = guiObject.AbsolutePosition
    local size = guiObject.AbsoluteSize

    return point.X >= position.X and point.X <= position.X + size.X and point.Y >= position.Y and point.Y <= position.Y + size.Y
end

local function clearOptions()
    for _, option in DropdownFrame._options do
        option:Destroy()
    end

    table.clear(DropdownFrame._options)
end

function DropdownFrame.init(screenGui: ScreenGui)
    local frame = createInstance("ScrollingFrame", {
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollBarThickness = 2,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Selectable = false,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 120, 0, 60),
        Visible = false,
        ZIndex = 100,
    }, screenGui, { "DropdownOptionBackground", "DropdownOptionScrollBar" })

    createInstance("UICorner", { CornerRadius = UDim.new(0, 4) }, frame)
    createInstance("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame, "DropdownOptionBorder")
    createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 3),
        PaddingBottom = UDim.new(0, 3),
        PaddingLeft = UDim.new(0, 3),
        PaddingRight = UDim.new(0, 5),
    }, frame)
    createInstance("UIListLayout", {
        Padding = UDim.new(0, ROW_PADDING),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, frame)

    DropdownFrame._frame = frame
    DropdownFrame._maid:GiveTask(frame)

    -- Close when clicking anywhere outside the list and its dropdown box. This
    -- listens to UserInputService directly because clicks on other menu
    -- buttons are GUI-processed and never reach InputManager.
    DropdownFrame._maid:GiveTask(UserInputService.InputBegan:Connect(function(input: InputObject)
        if not DropdownFrame.isVisible then
            return
        end

        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        local point = UserInputService:GetMouseLocation()
        if not isPointInside(frame, point) and not isPointInside(DropdownFrame._anchor, point) then
            DropdownFrame.close()
        end
    end))
end

-- Opens the list under `anchor` for `owner`. Calling it again for the same
-- owner closes it (the box acts as a toggle).
function DropdownFrame.open(owner: any, anchor: GuiObject, options: { string }, selected: { [string]: boolean }, onSelect: (string) -> ())
    local frame = DropdownFrame._frame
    if not frame then
        return
    end

    if DropdownFrame.isVisible and DropdownFrame._owner == owner then
        DropdownFrame.close()
        return
    end

    clearOptions()

    DropdownFrame._owner = owner
    DropdownFrame._anchor = anchor
    DropdownFrame._onSelect = onSelect

    local font = ThemedInstances.resolveFont("Menu-Bold")
    local widest = anchor.AbsoluteSize.X

    for index, optionName in options do
        local option = DropdownOption.new(optionName, frame, index)
        option:SetSelected(selected[optionName] == true)

        option._maid:GiveTask(option._clickable.onRelease:Connect(function()
            local callback = DropdownFrame._onSelect
            if callback and DropdownFrame._owner == owner then
                callback(optionName)
            end
        end))

        table.insert(DropdownFrame._options, option)
        widest = math.max(widest, Gui.getTextSize(optionName, font, 11).X + 34)
    end

    local rows = math.min(#options, MAX_VISIBLE_ROWS)
    local height = rows * ROW_HEIGHT + math.max(rows - 1, 0) * ROW_PADDING + 8

    local anchorPosition = anchor.AbsolutePosition
    local anchorSize = anchor.AbsoluteSize
    local x = anchorPosition.X + anchorSize.X - widest
    local y = anchorPosition.Y + anchorSize.Y + 4

    frame.Size = UDim2.fromOffset(widest, height)
    frame.Position = UDim2.fromOffset(x, y - 4)
    frame.CanvasPosition = Vector2.zero
    frame.Visible = true
    DropdownFrame.isVisible = true

    Animation.runStyle("secondaryDrop", frame, { Position = UDim2.fromOffset(x, y) })
end

-- Updates the selection marks without rebuilding the rows.
function DropdownFrame.refresh(owner: any, selected: { [string]: boolean })
    if DropdownFrame._owner ~= owner then
        return
    end

    for _, option in DropdownFrame._options do
        option:SetSelected(selected[option.optionName] == true)
    end
end

function DropdownFrame.close()
    if not DropdownFrame.isVisible then
        return
    end

    DropdownFrame.isVisible = false
    DropdownFrame._owner = nil
    DropdownFrame._anchor = nil
    DropdownFrame._onSelect = nil

    if DropdownFrame._frame then
        DropdownFrame._frame.Visible = false
    end

    clearOptions()
end

function DropdownFrame.isOwnedBy(owner: any): boolean
    return DropdownFrame.isVisible and DropdownFrame._owner == owner
end

function DropdownFrame.unload()
    DropdownFrame.close()
    DropdownFrame._maid:DoCleaning()
    DropdownFrame._frame = nil
end

return DropdownFrame
