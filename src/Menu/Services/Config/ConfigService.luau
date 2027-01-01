--!nonstrict
-- Saves and loads flag snapshots as JSON files under ProjectInfo.configFolder.
-- Needs the executor file API; every function returns (ok, message) instead
-- of erroring when it is missing.

local ConfigCodec = require("@Menu/Services/Config/ConfigCodec")
local FlagService = require("@Menu/Services/Flags/FlagService")
local ProjectInfo = require("@Shared/Constants/ProjectInfo")
local Env = require("@Shared/Utils/Env")

local HttpService = Env.service("HttpService")

local ConfigService = {}

local function pathFor(name: string): string
    return ProjectInfo.configFolder .. "/" .. name .. ".json"
end

local function requireFileSystem(): (boolean, string?)
    if not Env.fileSystem.available then
        return false, "configs need writefile/readfile/isfile/makefolder, which this executor does not provide"
    end

    if not Env.makeFolderPath(ProjectInfo.configFolder) then
        return false, "could not create " .. ProjectInfo.configFolder
    end

    return true, nil
end

function ConfigService.save(rawName: string): (boolean, string)
    local name, nameError = ConfigCodec.sanitiseName(rawName)
    if not name then
        return false, nameError :: string
    end

    local ready, fsError = requireFileSystem()
    if not ready then
        return false, fsError :: string
    end

    local document = ConfigCodec.encode(FlagService.snapshot(), FlagService.metaTable())
    local okEncode, json = pcall(HttpService.JSONEncode, HttpService, document)
    if not okEncode then
        return false, "could not encode config: " .. tostring(json)
    end

    local written, writeError = Env.writeFile(pathFor(name), json)
    if not written then
        return false, writeError :: string
    end

    return true, "saved config '" .. name .. "'"
end

function ConfigService.load(rawName: string): (boolean, string)
    local name, nameError = ConfigCodec.sanitiseName(rawName)
    if not name then
        return false, nameError :: string
    end

    local ready, fsError = requireFileSystem()
    if not ready then
        return false, fsError :: string
    end

    local path = pathFor(name)
    if not Env.isFile(path) then
        return false, "no config named '" .. name .. "'"
    end

    local json, readError = Env.readFile(path)
    if not json then
        return false, readError :: string
    end

    local okDecode, document = pcall(HttpService.JSONDecode, HttpService, json)
    if not okDecode then
        return false, "config '" .. name .. "' is not valid JSON"
    end

    local values, warnings = ConfigCodec.decode(document, FlagService.metaTable())
    if not values then
        return false, "config '" .. name .. "': " .. tostring(warnings)
    end

    local applied = 0
    for flag, value in values do
        if FlagService.set(flag, value, "config") then
            applied += 1
        end
    end

    local message = ("loaded config '%s' (%d settings)"):format(name, applied)
    if #warnings > 0 then
        message ..= "; " .. #warnings .. " skipped: " .. table.concat(warnings, "; ")
    end

    return true, message
end

function ConfigService.delete(rawName: string): (boolean, string)
    local name, nameError = ConfigCodec.sanitiseName(rawName)
    if not name then
        return false, nameError :: string
    end

    local path = pathFor(name)
    if not Env.isFile(path) then
        return false, "no config named '" .. name .. "'"
    end

    local deleted, deleteError = Env.deleteFile(path)
    if not deleted then
        return false, deleteError :: string
    end

    return true, "deleted config '" .. name .. "'"
end

function ConfigService.list(): ({ string }?, string?)
    local ready, fsError = requireFileSystem()
    if not ready then
        return nil, fsError
    end

    local files, listError = Env.listFiles(ProjectInfo.configFolder)
    if not files then
        return nil, listError
    end

    local names = {}
    for _, path in files do
        -- Executors return either '/' or '\' separated paths.
        local fileName = string.match(path, "([^/\\]+)%.json$")
        if fileName and ConfigCodec.sanitiseName(fileName) then
            table.insert(names, fileName)
        end
    end
    table.sort(names)

    return names, nil
end

-- The autoload file holds the name of a config to load at startup.
function ConfigService.setAutoload(rawName: string?): (boolean, string)
    local ready, fsError = requireFileSystem()
    if not ready then
        return false, fsError :: string
    end

    if rawName == nil then
        if Env.isFile(ProjectInfo.autoloadFile) then
            local deleted, deleteError = Env.deleteFile(ProjectInfo.autoloadFile)
            if not deleted then
                -- Without delfile, an empty file also disables autoload.
                local written = Env.writeFile(ProjectInfo.autoloadFile, "")
                if not written then
                    return false, deleteError :: string
                end
            end
        end

        return true, "autoload disabled"
    end

    local name, nameError = ConfigCodec.sanitiseName(rawName)
    if not name then
        return false, nameError :: string
    end

    if not Env.isFile(pathFor(name)) then
        return false, "no config named '" .. name .. "'"
    end

    local written, writeError = Env.writeFile(ProjectInfo.autoloadFile, name)
    if not written then
        return false, writeError :: string
    end

    return true, "config '" .. name .. "' will load at startup"
end

function ConfigService.getAutoload(): string?
    if not Env.fileSystem.available or not Env.isFile(ProjectInfo.autoloadFile) then
        return nil
    end

    local content = Env.readFile(ProjectInfo.autoloadFile)
    if not content then
        return nil
    end

    return ConfigCodec.sanitiseName(content)
end

return ConfigService
