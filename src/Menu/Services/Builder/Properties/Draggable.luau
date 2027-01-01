--!nonstrict
-- Drag a frame with the mouse or touch, clamped to the viewport
-- (from v3 Builder/Properties/Draggable).

local InputManager = require("@Menu/Services/Hud/InputManager")
local Camera = require("@Shared/Utils/Camera")
local Maid = require("@Shared/Utils/Maid")
local Env = require("@Shared/Utils/Env")

local UserInputService = Env.service("UserInputService")

local mouseMovement = Enum.UserInputType.MouseMovement
local mouseButton1 = Enum.UserInputType.MouseButton1
local touch = Enum.UserInputType.Touch

-- The ScreenGui ignores the top bar inset, so AbsolutePosition and the mouse
-- location are in the same space.
local Draggable = {}
Draggable.__index = Draggable

export type Draggable = typeof(setmetatable(
    {} :: {
        _holderFrame: GuiObject,
        _isDragging: boolean,
        _isEnabled: boolean,
        _maid: Maid.Maid,
        _dragMaid: Maid.Maid,
    },
    Draggable
))

function Draggable.new(holderFrame: GuiObject): Draggable
    return setmetatable({
        _holderFrame = holderFrame,
        _isDragging = false,
        _isEnabled = false,
        _maid = Maid.new(),
        _dragMaid = Maid.new(),
    }, Draggable)
end

function Draggable.enable(self: Draggable)
    if self._isEnabled then
        return
    end

    self._isEnabled = true

    local frame = self._holderFrame

    self._maid:GiveTask(frame.InputBegan:Connect(function(input: InputObject)
        local inputType = input.UserInputType
        if (inputType ~= mouseButton1 and inputType ~= touch) or self._isDragging then
            return
        end

        self._isDragging = true

        local startMouse = UserInputService:GetMouseLocation()
        local startPosition = frame.AbsolutePosition

        self._dragMaid:GiveTask(InputManager.onInputChanged:Connect(function(changed: InputObject)
            if changed.UserInputType ~= mouseMovement and changed.UserInputType ~= touch then
                return
            end

            local viewport = Camera._viewportSize
            local size = frame.AbsoluteSize
            local mouse = UserInputService:GetMouseLocation()
            local x = math.clamp(startPosition.X + (mouse.X - startMouse.X), 0, math.max(viewport.X - size.X, 0))
            local y = math.clamp(startPosition.Y + (mouse.Y - startMouse.Y), 0, math.max(viewport.Y - size.Y, 0))

            local anchor = frame.AnchorPoint
            frame.Position = UDim2.fromOffset(x + size.X * anchor.X, y + size.Y * anchor.Y)
        end))

        self._dragMaid:GiveTask(InputManager.onInputEnded:Connect(function(ended: InputObject)
            if ended.UserInputType == mouseButton1 or ended.UserInputType == touch then
                self._isDragging = false
                self._dragMaid:DoCleaning()
            end
        end))
    end))
end

function Draggable.disable(self: Draggable)
    if not self._isEnabled then
        return
    end

    self._isEnabled = false
    self._isDragging = false
    self._dragMaid:DoCleaning()
    self._maid:DoCleaning()
end

Draggable.Destroy = Draggable.disable

return Draggable
