--!nonstrict
-- Property tweening on Heartbeat (recovered from the v3 bundle, Shared/Utils/Animation).
--
-- Changes from v3: an unknown style applies the target values immediately
-- instead of erroring, onComplete fires once per run instead of once per
-- property, and Animation.cancel / cancelAll exist so unload can stop tweens.

local Env = require("@Shared/Utils/Env")

local RunService = Env.service("RunService")
local heartbeat = RunService.Heartbeat

local color3New = Color3.new
local udim2New = UDim2.new
local mathClamp = math.clamp
local osClock = os.clock
local mathSin = math.sin
local mathCos = math.cos
local mathSqrt = math.sqrt
local mathPi = math.pi

type EasingFunction = (number) -> number
type Style = { easing: EasingFunction, duration: number }

local Animation = {
    _runningAnimations = {} :: { [Instance]: { [string]: RBXScriptConnection } },
    _styleCache = {} :: { [string]: Style },
    _easings = {} :: { [string]: EasingFunction },
}

local runningAnimations = Animation._runningAnimations
local styleCache = Animation._styleCache
local easings = Animation._easings

local function udim2Lerp(start: UDim2, target: UDim2, alpha: number): UDim2
    return udim2New(
        start.X.Scale + (target.X.Scale - start.X.Scale) * alpha,
        start.X.Offset + (target.X.Offset - start.X.Offset) * alpha,
        start.Y.Scale + (target.Y.Scale - start.Y.Scale) * alpha,
        start.Y.Offset + (target.Y.Offset - start.Y.Offset) * alpha
    )
end

local function color3Lerp(start: Color3, target: Color3, alpha: number): Color3
    return color3New(start.R + (target.R - start.R) * alpha, start.G + (target.G - start.G) * alpha, start.B + (target.B - start.B) * alpha)
end

local function defaultLerp(start: any, target: any, alpha: number): any
    return start + (target - start) * alpha
end

local function getLerpFunction(value: any)
    local valueType = typeof(value)

    if valueType == "UDim2" then
        return udim2Lerp
    elseif valueType == "Color3" then
        return color3Lerp
    elseif valueType == "number" or valueType == "Vector2" or valueType == "Vector3" then
        return defaultLerp
    end

    return nil
end

function Animation.createStyle(name: string, easing: string, duration: number)
    local easingFunction = easings[easing]
    assert(easingFunction, "unknown easing '" .. tostring(easing) .. "'")

    styleCache[name] = {
        easing = easingFunction,
        duration = duration,
    }
end

local function stopProperty(instance: Instance, property: string)
    local running = runningAnimations[instance]
    if not running then
        return
    end

    local connection = running[property]
    if connection then
        connection:Disconnect()
        running[property] = nil
    end

    if next(running) == nil then
        runningAnimations[instance] = nil
    end
end

function Animation.cancel(instance: Instance)
    local running = runningAnimations[instance]
    if not running then
        return
    end

    for _, connection in running do
        connection:Disconnect()
    end

    runningAnimations[instance] = nil
end

function Animation.cancelAll()
    for instance in runningAnimations do
        Animation.cancel(instance)
    end
end

function Animation.runStyle(name: string, instance: any, properties: { [string]: any }, onComplete: (() -> ())?)
    local styleData = styleCache[name]

    for property in properties do
        stopProperty(instance, property)
    end

    if not styleData or styleData.duration <= 0 then
        for property, value in properties do
            instance[property] = value
        end

        if onComplete then
            onComplete()
        end

        return
    end

    local running = runningAnimations[instance]
    if not running then
        running = {}
        runningAnimations[instance] = running
    end

    local startTick = osClock()
    local easingFunction = styleData.easing
    local duration = styleData.duration
    local remaining = 0

    local function finishOne()
        remaining -= 1

        if remaining == 0 and onComplete then
            onComplete()
        end
    end

    for property, value in properties do
        local lerpFunction = getLerpFunction(value)

        if not lerpFunction then
            -- Booleans, enums and other non-interpolable values snap.
            instance[property] = value
            continue
        end

        remaining += 1

        local startValue = instance[property]
        local connection
        connection = heartbeat:Connect(function()
            local alpha = mathClamp((osClock() - startTick) / duration, 0, 1)
            instance[property] = lerpFunction(startValue, value, easingFunction(alpha))

            if alpha >= 1 then
                stopProperty(instance, property)
                finishOne()
            end
        end)

        running[property] = connection
    end

    if remaining == 0 then
        if next(running) == nil then
            runningAnimations[instance] = nil
        end

        if onComplete then
            onComplete()
        end
    end
end

-- Easing functions (unchanged from v3) ------------------------------------------

easings.linear = function(t)
    return t
end

easings.quadIn = function(t)
    return t * t
end

easings.quadOut = function(t)
    return t * (2 - t)
end

easings.quadInOut = function(t)
    if t < 0.5 then
        return 2 * t * t
    end

    return -1 + (4 - 2 * t) * t
end

easings.cubicIn = function(t)
    return t * t * t
end

easings.cubicOut = function(t)
    local f = t - 1
    return f * f * f + 1
end

easings.quartIn = function(t)
    return t * t * t * t
end

easings.quartOut = function(t)
    local f = t - 1
    return 1 - f * f * f * f
end

easings.sineIn = function(t)
    return 1 - mathCos(t * mathPi / 2)
end

easings.sineOut = function(t)
    return mathSin(t * mathPi / 2)
end

easings.expoOut = function(t)
    if t == 1 then
        return 1
    end

    return 1 - 2 ^ (-10 * t)
end

easings.circularOut = function(t)
    return mathSqrt((2 - t) * t)
end

easings.backOut = function(t)
    local s = 1.70158
    local f = 1 - t
    return 1 - (f * f * ((s + 1) * f - s))
end

return Animation
