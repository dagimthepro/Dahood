--!strict
-- Pure encode/decode of config files (no Roblox APIs; JSON text is produced
-- by ConfigService). A config only ever contains registered flags, and every
-- value is re-validated on load, so a hand-edited or foreign file cannot push
-- arbitrary values into features.

local FlagValidator = require("@Menu/Services/Flags/FlagValidator")

export type Document = {
    format: string,
    version: number,
    flags: { [string]: any },
}

local FORMAT = "juju-local-config"
local VERSION = 1
local NAME_MAX_LENGTH = 40

local ConfigCodec = {
    FORMAT = FORMAT,
    VERSION = VERSION,
}

-- Config names become file names: letters, digits, space, '_' and '-' only.
function ConfigCodec.sanitiseName(name: string): (string?, string?)
    local trimmed = string.gsub(name, "^%s*(.-)%s*$", "%1")

    if trimmed == "" then
        return nil, "config name is empty"
    end

    if #trimmed > NAME_MAX_LENGTH then
        return nil, "config name is longer than " .. NAME_MAX_LENGTH .. " characters"
    end

    if string.find(trimmed, "[^%w _%-]") then
        return nil, "config names may only use letters, digits, spaces, '_' and '-'"
    end

    return trimmed, nil
end

function ConfigCodec.encode(values: { [string]: any }, metas: { [string]: FlagValidator.Meta }): Document
    local flags = {}

    for flag, value in values do
        if metas[flag] then
            flags[flag] = FlagValidator.copy(value)
        end
    end

    return {
        format = FORMAT,
        version = VERSION,
        flags = flags,
    }
end

-- Returns (values, warnings) or (nil, error).
function ConfigCodec.decode(document: any, metas: { [string]: FlagValidator.Meta }): ({ [string]: any }?, { string } | string)
    if type(document) ~= "table" then
        return nil, "config is not a JSON object"
    end

    if document.format ~= FORMAT then
        return nil, "not a " .. FORMAT .. " file"
    end

    if type(document.version) ~= "number" or document.version > VERSION then
        return nil, "unsupported config version " .. tostring(document.version)
    end

    if type(document.flags) ~= "table" then
        return nil, "config has no flags table"
    end

    local result = {}
    local warnings = {}

    for flag, value in document.flags do
        if type(flag) ~= "string" then
            continue
        end

        local meta = metas[flag]
        if not meta then
            table.insert(warnings, "ignored unknown flag '" .. flag .. "'")
            continue
        end

        local ok, normalised = FlagValidator.normalise(meta, value)
        if ok then
            result[flag] = normalised
        else
            table.insert(warnings, ("ignored '%s': %s"):format(flag, tostring(normalised)))
        end
    end

    table.sort(warnings)

    return result, warnings
end

return ConfigCodec
