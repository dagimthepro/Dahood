--!strict
-- Local command registry. Commands are plain Lua functions registered by the
-- menu and features; nothing is read from or sent to chat or the network.
-- Pure apart from the command handlers themselves, so it is testable outside
-- the game.

local CommandParser = require("@Menu/Services/Commands/CommandParser")
local Errors = require("@Shared/Utils/Errors")

export type ArgKind = "string" | "number" | "integer" | "boolean" | "choice" | "rest"

export type ArgSpec = {
    name: string,
    kind: ArgKind,
    optional: boolean?,
    choices: { string }?,
    min: number?,
    max: number?,
}

export type Definition = {
    name: string,
    aliases: { string }?,
    description: string,
    args: { ArgSpec }?,
    -- Returns a message to show, or errors (the message is shown as an error).
    run: (args: { [string]: any }) -> string?,
}

export type Registry = {
    _commands: { [string]: Definition },
    _lookup: { [string]: string },
    register: (self: Registry, definition: Definition) -> (),
    unregister: (self: Registry, name: string) -> (),
    find: (self: Registry, name: string) -> Definition?,
    list: (self: Registry) -> { Definition },
    usage: (self: Registry, definition: Definition) -> string,
    suggest: (self: Registry, input: string) -> { string },
    execute: (self: Registry, input: string) -> (boolean, string),
}

local CommandRegistry = {}
CommandRegistry.__index = CommandRegistry

function CommandRegistry.new(): Registry
    local self = setmetatable({
        _commands = {},
        _lookup = {},
    }, CommandRegistry)

    return (self :: any) :: Registry
end

function CommandRegistry.register(self: Registry, definition: Definition)
    local name = string.lower(definition.name)
    assert(not self._lookup[name], "command '" .. name .. "' is already registered")

    self._commands[name] = definition
    self._lookup[name] = name

    for _, alias in definition.aliases or {} do
        local lowered = string.lower(alias)
        assert(not self._lookup[lowered], "command alias '" .. lowered .. "' is already registered")
        self._lookup[lowered] = name
    end
end

function CommandRegistry.unregister(self: Registry, name: string)
    local canonical = self._lookup[string.lower(name)]
    if not canonical then
        return
    end

    for alias, target in self._lookup do
        if target == canonical then
            self._lookup[alias] = nil
        end
    end

    self._commands[canonical] = nil
end

function CommandRegistry.find(self: Registry, name: string): Definition?
    local canonical = self._lookup[string.lower(name)]
    return canonical and self._commands[canonical] or nil
end

function CommandRegistry.list(self: Registry): { Definition }
    local result: { Definition } = {}
    for _, definition in self._commands do
        table.insert(result, definition)
    end

    table.sort(result, function(a: Definition, b: Definition): boolean
        return a.name < b.name
    end)

    return result
end

function CommandRegistry.usage(self: Registry, definition: Definition): string
    local parts = { definition.name }

    for _, spec in definition.args or {} do
        local label = spec.name
        if spec.kind == "choice" and spec.choices then
            label = table.concat(spec.choices, "|")
        elseif spec.kind == "rest" then
            label = spec.name .. "..."
        end

        table.insert(parts, spec.optional and "[" .. label .. "]" or "<" .. label .. ">")
    end

    return table.concat(parts, " ")
end

local function coerce(spec: ArgSpec, token: string): (boolean, any)
    local kind = spec.kind

    if kind == "string" or kind == "rest" then
        return true, token
    elseif kind == "number" or kind == "integer" then
        local number = tonumber(token)
        if number == nil or number ~= number then
            return false, spec.name .. " must be a number"
        end

        if kind == "integer" and math.floor(number) ~= number then
            return false, spec.name .. " must be a whole number"
        end

        if (spec.min and number < spec.min) or (spec.max and number > spec.max) then
            return false, ("%s must be between %s and %s"):format(spec.name, tostring(spec.min or "-inf"), tostring(spec.max or "inf"))
        end

        return true, number
    elseif kind == "boolean" then
        local lowered = string.lower(token)
        if lowered == "on" or lowered == "true" or lowered == "yes" or lowered == "1" then
            return true, true
        elseif lowered == "off" or lowered == "false" or lowered == "no" or lowered == "0" then
            return true, false
        end

        return false, spec.name .. " must be on or off"
    elseif kind == "choice" then
        local lowered = string.lower(token)
        for _, choice in spec.choices or {} do
            if string.lower(choice) == lowered then
                return true, choice
            end
        end

        return false, spec.name .. " must be one of: " .. table.concat(spec.choices or {}, ", ")
    end

    return false, "unknown argument kind for " .. spec.name
end

function CommandRegistry.suggest(self: Registry, input: string): { string }
    local trimmed = string.lower((string.gsub(input, "^%s+", "")))
    local first = string.match(trimmed, "^(%S*)") or ""
    local hasSpace = string.find(trimmed, "%s") ~= nil
    local result = {}

    if hasSpace then
        local definition = self:find(first)
        if definition then
            table.insert(result, self:usage(definition) .. " - " .. definition.description)
        end

        return result
    end

    for _, definition in self:list() do
        if string.sub(definition.name, 1, #first) == first then
            table.insert(result, self:usage(definition))
        end
    end

    return result
end

function CommandRegistry.execute(self: Registry, input: string): (boolean, string)
    local tokens, parseError = CommandParser.tokenize(input)
    if not tokens then
        return false, parseError :: string
    end

    if #tokens == 0 then
        return false, "type a command, or 'help' for a list"
    end

    local definition = self:find(tokens[1])
    if not definition then
        return false, "unknown command '" .. tokens[1] .. "' (try 'help')"
    end

    local specs = definition.args or {}
    local args = {}
    local tokenIndex = 2

    for _, spec in specs do
        if spec.kind == "rest" then
            if tokenIndex <= #tokens then
                args[spec.name] = table.concat(tokens, " ", tokenIndex)
                tokenIndex = #tokens + 1
            elseif not spec.optional then
                return false, "usage: " .. self:usage(definition)
            end

            continue
        end

        local token = tokens[tokenIndex]
        if token == nil then
            if spec.optional then
                continue
            end

            return false, "usage: " .. self:usage(definition)
        end

        local ok, value = coerce(spec, token)
        if not ok then
            return false, tostring(value) .. " (usage: " .. self:usage(definition) .. ")"
        end

        args[spec.name] = value
        tokenIndex += 1
    end

    if tokenIndex <= #tokens then
        return false, "too many arguments (usage: " .. self:usage(definition) .. ")"
    end

    local ok, result = pcall(definition.run, args)
    if not ok then
        -- Drop the "chunk:line:" that error() adds to handler messages.
        return false, Errors.message(result)
    end

    return true, result or "done"
end

return CommandRegistry
