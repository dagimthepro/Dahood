--!nonstrict
-- Load / unload lifecycle. Replaces v3 SecureLoadUnload, which stored the
-- unload function under a random key in getreg() and called hand-picked
-- service unloads. Here every module registers its own cleanup with
-- Lifecycle.give, and one unload path runs it all (newest first).

local ProjectInfo = require("@Shared/Constants/ProjectInfo")
local Maid = require("@Shared/Utils/Maid")
local Env = require("@Shared/Utils/Env")

local Lifecycle = {
    _maid = Maid.new(),
    _state = "idle" :: "idle" | "loaded" | "unloading" | "unloaded",
}

local function unloadPrevious()
    local registry = Env.globalTable()
    local previous = registry[ProjectInfo.globalKey]

    if type(previous) == "table" and type(previous.unload) == "function" then
        local ok, err = pcall(previous.unload)
        if not ok then
            warn("[" .. ProjectInfo.name .. "] previous instance failed to unload: " .. tostring(err))
        end
    end
end

function Lifecycle.begin()
    unloadPrevious()

    Env.globalTable()[ProjectInfo.globalKey] = {
        unload = Lifecycle.unload,
        version = ProjectInfo.version,
    }

    Lifecycle._state = "loaded"
end

function Lifecycle.give<T>(task: T): T
    return Lifecycle._maid:GiveTask(task)
end

function Lifecycle.isLoaded(): boolean
    return Lifecycle._state == "loaded"
end

function Lifecycle.unload()
    if Lifecycle._state ~= "loaded" then
        return
    end

    Lifecycle._state = "unloading"
    Lifecycle._maid:DoCleaning()

    local registry = Env.globalTable()
    local entry = registry[ProjectInfo.globalKey]
    if type(entry) == "table" and entry.unload == Lifecycle.unload then
        registry[ProjectInfo.globalKey] = nil
    end

    Lifecycle._state = "unloaded"
end

return Lifecycle
