--!nonstrict
-- Tracks the current camera's viewport size (recovered from the v3 bundle,
-- Shared/Utils/Camera). Connections are created in init, not at require time,
-- so requiring the module has no side effects.

local Env = require("@Shared/Utils/Env")

local Workspace = Env.service("Workspace")

local Camera = {
    _viewportSize = Vector2.new(1920, 1080),
    _viewportConnection = nil :: RBXScriptConnection?,
    _cameraConnection = nil :: RBXScriptConnection?,
}

local function track(camera: Camera?)
    if Camera._viewportConnection then
        Camera._viewportConnection:Disconnect()
        Camera._viewportConnection = nil
    end

    if not camera then
        return
    end

    Camera._viewportSize = camera.ViewportSize
    Camera._viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        Camera._viewportSize = camera.ViewportSize
    end)
end

function Camera.init()
    track(Workspace.CurrentCamera)

    Camera._cameraConnection = Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        track(Workspace.CurrentCamera)
    end)
end

function Camera.unload()
    track(nil)

    if Camera._cameraConnection then
        Camera._cameraConnection:Disconnect()
        Camera._cameraConnection = nil
    end
end

return Camera
