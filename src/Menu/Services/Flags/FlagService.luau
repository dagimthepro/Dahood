--!nonstrict
-- Central store for every setting ("flag"). Menu elements, commands, configs
-- and features all read and write through here, so a change from any source
-- reaches the others. v3 had no equivalent: element values were never
-- delivered anywhere (BaseElement:SetValue had an empty `if flag then end`).

local FlagValidator = require("@Menu/Services/Flags/FlagValidator")
local Signal = require("@Shared/Utils/Signal")

export type Meta = FlagValidator.Meta & { label: string? }

local FlagService = {
    -- Fires (flag, value, source) after any flag changes.
    onAnyChanged = Signal.new(),
    _values = {} :: { [string]: any },
    _defaults = {} :: { [string]: any },
    _meta = {} :: { [string]: Meta },
    _signals = {} :: { [string]: Signal.Signal },
}

local values = FlagService._values
local defaults = FlagService._defaults
local metas = FlagService._meta
local signals = FlagService._signals

local function signalFor(flag: string)
    local signal = signals[flag]
    if not signal then
        signal = Signal.new()
        signals[flag] = signal
    end

    return signal
end

-- Registering an existing flag keeps the first definition, so two elements
-- may share a flag without fighting over its default.
function FlagService.register(flag: string, meta: Meta, default: any): any
    if metas[flag] then
        return values[flag]
    end

    local ok, normalised = FlagValidator.normalise(meta, default)
    if not ok then
        error(("flag '%s' has an invalid default: %s"):format(flag, normalised), 2)
    end

    metas[flag] = meta
    defaults[flag] = FlagValidator.copy(normalised)
    values[flag] = normalised

    return normalised
end

function FlagService.exists(flag: string): boolean
    return metas[flag] ~= nil
end

function FlagService.meta(flag: string): Meta?
    return metas[flag]
end

function FlagService.get(flag: string): any
    return FlagValidator.copy(values[flag])
end

function FlagService.default(flag: string): any
    return FlagValidator.copy(defaults[flag])
end

-- source identifies who made the change (an element, "command", "config"...)
-- so a listener can ignore its own writes.
function FlagService.set(flag: string, value: any, source: any?): (boolean, string?)
    local meta = metas[flag]
    if not meta then
        return false, "unknown flag '" .. tostring(flag) .. "'"
    end

    local ok, normalised = FlagValidator.normalise(meta, value)
    if not ok then
        return false, normalised
    end

    if FlagValidator.equals(values[flag], normalised) then
        return true, nil
    end

    values[flag] = normalised

    signalFor(flag):Fire(FlagValidator.copy(normalised), source)
    FlagService.onAnyChanged:Fire(flag, FlagValidator.copy(normalised), source)

    return true, nil
end

function FlagService.reset(flag: string, source: any?): (boolean, string?)
    if not metas[flag] then
        return false, "unknown flag '" .. tostring(flag) .. "'"
    end

    return FlagService.set(flag, defaults[flag], source)
end

function FlagService.onChanged(flag: string, callback: (value: any, source: any?) -> ())
    return signalFor(flag):Connect(callback)
end

function FlagService.list(): { string }
    local names = {}
    for flag in metas do
        table.insert(names, flag)
    end
    table.sort(names)

    return names
end

function FlagService.snapshot(): { [string]: any }
    local result = {}
    for flag, value in values do
        result[flag] = FlagValidator.copy(value)
    end

    return result
end

function FlagService.metaTable(): { [string]: Meta }
    return metas
end

function FlagService.unload()
    for _, signal in signals do
        signal:DisconnectAll()
    end

    FlagService.onAnyChanged:DisconnectAll()
    table.clear(signals)
    table.clear(values)
    table.clear(defaults)
    table.clear(metas)
end

return FlagService
