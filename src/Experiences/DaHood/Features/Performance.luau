--!nonstrict
-- Client performance options: FPS cap (executor setfpscap) and switching 3D
-- rendering off while AFK (Juju 2025 "disable rendering").
--
-- Restoring the FPS cap: if the executor has getfpscap the previous cap is
-- restored exactly; otherwise 60 (Roblox's default) is set. If you changed
-- Roblox's own "Maximum Frame Rate" setting, set it again after disabling.

local Env = require("@Shared/Utils/Env")

local RunService = Env.service("RunService")

local DEFAULT_FPS_CAP = 60

local Performance = {
    name = "Performance",
}

function Performance.init(context)
    local flags = context.flags
    local maid = context.maid

    local originalCap: number? = nil
    local capApplied = false
    local renderingDisabled = false

    local function refreshFpsCap()
        if flags.get("fps_cap_enabled") then
            if not capApplied then
                originalCap = Env.getFpsCap()
            end

            if Env.setFpsCap(flags.get("fps_cap")) then
                capApplied = true
            else
                context.notify("This executor has no setfpscap, so the FPS cap cannot be changed.", { kind = "warn" })
                flags.set("fps_cap_enabled", false, "feature")
            end
        elseif capApplied then
            capApplied = false
            Env.setFpsCap(originalCap or DEFAULT_FPS_CAP)
        end
    end

    local function refreshRendering()
        local disable = flags.get("render_disabled")
        if disable == renderingDisabled then
            return
        end

        renderingDisabled = disable
        RunService:Set3dRenderingEnabled(not disable)
    end

    maid:GiveTask(function()
        if capApplied then
            capApplied = false
            Env.setFpsCap(originalCap or DEFAULT_FPS_CAP)
        end

        if renderingDisabled then
            renderingDisabled = false
            RunService:Set3dRenderingEnabled(true)
        end
    end)

    maid:GiveTask(flags.onChanged("fps_cap_enabled", refreshFpsCap))
    maid:GiveTask(flags.onChanged("fps_cap", refreshFpsCap))
    maid:GiveTask(flags.onChanged("render_disabled", refreshRendering))

    refreshFpsCap()
    refreshRendering()

    context.commands:register({
        name = "fps",
        description = "cap the frame rate (15-360), or 'off'",
        args = { { name = "value", kind = "string" } },
        run = function(args)
            if string.lower(args.value) == "off" then
                flags.set("fps_cap_enabled", false, "command")
                return "FPS cap off"
            end

            local value = tonumber(args.value)
            if not value then
                error("value must be a number or 'off'")
            end

            flags.set("fps_cap", value, "command")
            flags.set("fps_cap_enabled", true, "command")
            return "FPS cap " .. flags.get("fps_cap")
        end,
    })

    context.commands:register({
        name = "render",
        description = "turn 3D rendering on or off",
        args = { { name = "state", kind = "boolean" } },
        run = function(args)
            flags.set("render_disabled", not args.state, "command")
            return args.state and "rendering on" or "rendering off"
        end,
    })
end

return Performance
