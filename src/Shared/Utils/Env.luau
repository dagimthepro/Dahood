--!nonstrict
-- Single access point for executor-only APIs.
--
-- Every executor global this project can use is read here, once, and wrapped
-- so a missing or failing function degrades to a clear "unavailable" result
-- instead of an error. Nothing in this file talks to the network.

local Env = {}

-- Captured at require time; nil when the executor does not provide them.
local executorCloneRef = cloneref
local executorGetHui = gethui
local executorGetGenv = getgenv
local executorWriteFile = writefile
local executorReadFile = readfile
local executorIsFile = isfile
local executorIsFolder = isfolder
local executorMakeFolder = makefolder
local executorListFiles = listfiles
local executorDelFile = delfile
local executorSetClipboard = setclipboard or toclipboard
local executorSetFpsCap = setfpscap
local executorGetFpsCap = getfpscap
local executorGetCustomAsset = getcustomasset

function Env.cloneref<T>(instance: T): T
    if executorCloneRef then
        local ok, result = pcall(executorCloneRef, instance)
        if ok and result ~= nil then
            return result
        end
    end

    return instance
end

local serviceCache: { [string]: Instance } = {}

function Env.service(name: string): any
    local cached = serviceCache[name]
    if cached then
        return cached
    end

    local service = Env.cloneref(game:GetService(name))
    serviceCache[name] = service

    return service
end

-- Table shared between executions of this script (used to find and unload a
-- previous instance). Falls back to _G when getgenv is missing.
function Env.globalTable(): { [string]: any }
    if executorGetGenv then
        local ok, result = pcall(executorGetGenv)
        if ok and type(result) == "table" then
            return result
        end
    end

    return _G
end

local function canParentTo(container: Instance): boolean
    local probe = Instance.new("Folder")
    local ok = pcall(function()
        probe.Parent = container
    end)
    probe:Destroy()

    return ok
end

-- Where the menu ScreenGui is parented: the executor's hidden UI container,
-- then CoreGui, then the local PlayerGui.
function Env.guiParent(): Instance
    if executorGetHui then
        local ok, result = pcall(executorGetHui)
        if ok and typeof(result) == "Instance" then
            return Env.cloneref(result)
        end
    end

    local okCore, coreGui = pcall(function()
        return Env.service("CoreGui")
    end)

    if okCore and coreGui and canParentTo(coreGui) then
        return coreGui
    end

    local localPlayer = Env.service("Players").LocalPlayer
    return localPlayer:WaitForChild("PlayerGui")
end

-- File system ---------------------------------------------------------------

Env.fileSystem = {
    available = executorWriteFile ~= nil
        and executorReadFile ~= nil
        and executorIsFile ~= nil
        and executorIsFolder ~= nil
        and executorMakeFolder ~= nil,
    canList = executorListFiles ~= nil,
    canDelete = executorDelFile ~= nil,
}

function Env.isFile(path: string): boolean
    if not executorIsFile then
        return false
    end

    local ok, result = pcall(executorIsFile, path)
    return ok and result == true
end

function Env.isFolder(path: string): boolean
    if not executorIsFolder then
        return false
    end

    local ok, result = pcall(executorIsFolder, path)
    return ok and result == true
end

function Env.makeFolder(path: string): boolean
    if not executorMakeFolder then
        return false
    end

    if Env.isFolder(path) then
        return true
    end

    return (pcall(executorMakeFolder, path))
end

-- Creates every folder along a "a/b/c" path.
function Env.makeFolderPath(path: string): boolean
    local current = ""

    for segment in string.gmatch(path, "[^/]+") do
        current = current == "" and segment or current .. "/" .. segment

        if not Env.makeFolder(current) then
            return false
        end
    end

    return true
end

function Env.readFile(path: string): (string?, string?)
    if not executorReadFile then
        return nil, "readfile is not available in this executor"
    end

    local ok, result = pcall(executorReadFile, path)
    if not ok or type(result) ~= "string" then
        return nil, "could not read " .. path
    end

    return result, nil
end

function Env.writeFile(path: string, content: string): (boolean, string?)
    if not executorWriteFile then
        return false, "writefile is not available in this executor"
    end

    local ok, err = pcall(executorWriteFile, path, content)
    if not ok then
        return false, "could not write " .. path .. ": " .. tostring(err)
    end

    return true, nil
end

function Env.deleteFile(path: string): (boolean, string?)
    if not executorDelFile then
        return false, "delfile is not available in this executor"
    end

    local ok, err = pcall(executorDelFile, path)
    if not ok then
        return false, "could not delete " .. path .. ": " .. tostring(err)
    end

    return true, nil
end

function Env.listFiles(path: string): ({ string }?, string?)
    if not executorListFiles then
        return nil, "listfiles is not available in this executor"
    end

    local ok, result = pcall(executorListFiles, path)
    if not ok or type(result) ~= "table" then
        return nil, "could not list " .. path
    end

    return result, nil
end

-- Other optional APIs ---------------------------------------------------------

function Env.setClipboard(text: string): boolean
    if not executorSetClipboard then
        return false
    end

    return (pcall(executorSetClipboard, text))
end

function Env.setFpsCap(fps: number): boolean
    if not executorSetFpsCap then
        return false
    end

    return (pcall(executorSetFpsCap, fps))
end

-- Only some executors can report the current cap.
function Env.getFpsCap(): number?
    if not executorGetFpsCap then
        return nil
    end

    local ok, result = pcall(executorGetFpsCap)
    if ok and type(result) == "number" then
        return result
    end

    return nil
end

-- game:HttpGet is an executor extension, not a Roblox API. The only caller in
-- this project is the server hop, which reads Roblox's public server list.
function Env.httpGet(url: string): (string?, string?)
    local ok, result = pcall(function()
        return (game :: any):HttpGet(url)
    end)

    if not ok then
        return nil, tostring(result)
    end

    if type(result) ~= "string" then
        return nil, "empty response"
    end

    return result, nil
end

function Env.getCustomAsset(path: string): string?
    if not executorGetCustomAsset then
        return nil
    end

    local ok, result = pcall(executorGetCustomAsset, path)
    if ok and type(result) == "string" and result ~= "" then
        return result
    end

    return nil
end

-- Snapshot of what this executor offers, for the startup report.
function Env.capabilities(): { [string]: boolean }
    return {
        cloneref = executorCloneRef ~= nil,
        gethui = executorGetHui ~= nil,
        getgenv = executorGetGenv ~= nil,
        fileSystem = Env.fileSystem.available,
        listFiles = Env.fileSystem.canList,
        deleteFiles = Env.fileSystem.canDelete,
        clipboard = executorSetClipboard ~= nil,
        fpsCap = executorSetFpsCap ~= nil,
        fpsCapRead = executorGetFpsCap ~= nil,
        customAssets = executorGetCustomAsset ~= nil,
    }
end

return Env
