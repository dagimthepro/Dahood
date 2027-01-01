--!nonstrict
-- Local lighting overrides, based on "visuals > general > world" in the Juju
-- 2025 Da Hood script: fixed time of day, ambient colour, colour correction,
-- atmosphere, shadows and fog.
--
-- The Juju version replaced Lighting's metatable (hookmetamethod-style spoof)
-- so game scripts would read the original values. That is gone: values are
-- simply set on this client and re-applied if the game changes them, and the
-- game's latest value is what gets restored when an override is released.

local PropertyRestorer = require("@Shared/Utils/PropertyRestorer")
local Env = require("@Shared/Utils/Env")

local Lighting = Env.service("Lighting")

local WorldVisuals = {
    name = "World visuals",
}

local function approximatelyEqual(a: any, b: any): boolean
    if type(a) == "number" and type(b) == "number" then
        return math.abs(a - b) < 1e-3
    end

    if typeof(a) == "Color3" and typeof(b) == "Color3" then
        return math.abs(a.R - b.R) < 1e-3 and math.abs(a.G - b.G) < 1e-3 and math.abs(a.B - b.B) < 1e-3
    end

    return a == b
end

-- Holds one property at a chosen value while active and keeps the game's own
-- later writes as the value to restore.
local function createOverride(restorer, maid, instance: Instance, property: string)
    local override = { active = false, value = nil }

    maid:GiveTask(instance:GetPropertyChangedSignal(property):Connect(function()
        if not override.active then
            return
        end

        local current = (instance :: any)[property]
        if not approximatelyEqual(current, override.value) then
            restorer:setOriginal(instance, property, current);
            (instance :: any)[property] = override.value
        end
    end))

    function override.apply(value: any)
        override.active = true
        override.value = value
        restorer:set(instance, property, value)
    end

    function override.release()
        if override.active then
            override.active = false
            restorer:restoreProperty(instance, property)
        end
    end

    maid:GiveTask(override.release)

    return override
end

function WorldVisuals.init(context)
    local flags = context.flags
    local maid = context.maid
    local restorer = maid:GiveTask(PropertyRestorer.new())

    local clockTime = createOverride(restorer, maid, Lighting, "ClockTime")
    local ambient = createOverride(restorer, maid, Lighting, "Ambient")
    local outdoorAmbient = createOverride(restorer, maid, Lighting, "OutdoorAmbient")
    local globalShadows = createOverride(restorer, maid, Lighting, "GlobalShadows")
    local fogStart = createOverride(restorer, maid, Lighting, "FogStart")
    local fogEnd = createOverride(restorer, maid, Lighting, "FogEnd")

    local colorCorrection: ColorCorrectionEffect? = nil
    local ownAtmosphere: Atmosphere? = nil

    local function refreshTime()
        if flags.get("world_time_enabled") then
            clockTime.apply(flags.get("world_time"))
        else
            clockTime.release()
        end
    end

    local function refreshAmbient()
        if flags.get("world_ambient_enabled") then
            local color = Color3.fromHSV(
                flags.get("world_ambient_hue") / 360,
                flags.get("world_ambient_saturation") / 100,
                flags.get("world_ambient_brightness") / 100
            )
            ambient.apply(color)
            outdoorAmbient.apply(color)
        else
            ambient.release()
            outdoorAmbient.release()
        end
    end

    local function refreshColor()
        if not flags.get("world_color_enabled") then
            if colorCorrection then
                colorCorrection:Destroy()
                colorCorrection = nil
            end

            return
        end

        if not colorCorrection then
            -- A separate effect, so the game's own ColorCorrection is never edited.
            colorCorrection = Instance.new("ColorCorrectionEffect")
            colorCorrection.Name = "JujuLocalColor"
            colorCorrection.Parent = Lighting
        end

        colorCorrection.Saturation = flags.get("world_saturation") / 100
        colorCorrection.Contrast = flags.get("world_contrast") / 100
        colorCorrection.Brightness = flags.get("world_brightness") / 100
    end

    local function refreshAtmosphere()
        local existing = Lighting:FindFirstChildOfClass("Atmosphere")
        if existing == ownAtmosphere then
            existing = nil
        end

        if not flags.get("world_atmosphere_enabled") then
            if ownAtmosphere then
                ownAtmosphere:Destroy()
                ownAtmosphere = nil
            end

            if existing then
                restorer:restoreInstance(existing)
            end

            return
        end

        local target = existing
        if not target then
            if not ownAtmosphere then
                ownAtmosphere = Instance.new("Atmosphere")
                ownAtmosphere.Name = "JujuLocalAtmosphere"
                ownAtmosphere.Parent = Lighting
            end

            target = ownAtmosphere
        end

        restorer:set(target, "Density", flags.get("world_atmosphere_density") / 100)
        restorer:set(target, "Haze", flags.get("world_atmosphere_haze") / 10)
    end

    local function refreshShadows()
        if flags.get("world_no_shadows") then
            globalShadows.apply(false)
        else
            globalShadows.release()
        end
    end

    local function refreshFog()
        if flags.get("world_no_fog") then
            fogStart.apply(100000)
            fogEnd.apply(100000)
        else
            fogStart.release()
            fogEnd.release()
        end
    end

    maid:GiveTask(function()
        if colorCorrection then
            colorCorrection:Destroy()
            colorCorrection = nil
        end

        if ownAtmosphere then
            ownAtmosphere:Destroy()
            ownAtmosphere = nil
        end
    end)

    local bindings = {
        [refreshTime] = { "world_time_enabled", "world_time" },
        [refreshAmbient] = { "world_ambient_enabled", "world_ambient_hue", "world_ambient_saturation", "world_ambient_brightness" },
        [refreshColor] = { "world_color_enabled", "world_saturation", "world_contrast", "world_brightness" },
        [refreshAtmosphere] = { "world_atmosphere_enabled", "world_atmosphere_density", "world_atmosphere_haze" },
        [refreshShadows] = { "world_no_shadows" },
        [refreshFog] = { "world_no_fog" },
    }

    for refresh, flagNames in bindings do
        for _, flag in flagNames do
            maid:GiveTask(flags.onChanged(flag, refresh))
        end

        refresh()
    end

    context.commands:register({
        name = "time",
        description = "fix the local time of day (0-24), or 'off'",
        args = { { name = "hour", kind = "string" } },
        run = function(args)
            if string.lower(args.hour) == "off" then
                flags.set("world_time_enabled", false, "command")
                return "time override off"
            end

            local hour = tonumber(args.hour)
            if not hour or hour < 0 or hour > 24 then
                error("hour must be between 0 and 24, or 'off'")
            end

            flags.set("world_time", hour, "command")
            flags.set("world_time_enabled", true, "command")
            return ("local time set to %.1f"):format(flags.get("world_time"))
        end,
    })
end

return WorldVisuals
