--!strict
-- Pure validation and coercion of flag values. No Roblox APIs, so it can be
-- tested outside the game. Used by FlagService (UI, commands) and by the
-- config decoder.

export type Kind = "boolean" | "number" | "string" | "option" | "options"

export type Meta = {
    kind: Kind,
    min: number?,
    max: number?,
    rounding: number?, -- decimal places kept for numbers
    options: { string }?,
    minSelected: number?,
    maxSelected: number?,
    maxLength: number?,
}

local FlagValidator = {}

local function round(number: number, decimals: number): number
    local multiplier = 10 ^ decimals
    return math.floor(number * multiplier + 0.5) / multiplier
end

local function findOption(options: { string }, value: string): string?
    local lowered = string.lower(value)

    for _, option in options do
        if string.lower(option) == lowered then
            return option
        end
    end

    return nil
end

-- Returns (true, normalisedValue) or (false, errorMessage).
-- Numbers are clamped to [min, max] and rounded; option names are matched
-- case-insensitively and returned in their canonical spelling.
function FlagValidator.normalise(meta: Meta, value: any): (boolean, any)
    local kind = meta.kind

    if kind == "boolean" then
        if type(value) ~= "boolean" then
            return false, "expected true or false"
        end

        return true, value
    elseif kind == "number" then
        if type(value) ~= "number" or value ~= value or value == math.huge or value == -math.huge then
            return false, "expected a finite number"
        end

        local result = value
        if meta.min and result < meta.min then
            result = meta.min
        end
        if meta.max and result > meta.max then
            result = meta.max
        end

        return true, round(result, meta.rounding or 0)
    elseif kind == "string" then
        if type(value) ~= "string" then
            return false, "expected text"
        end

        local maxLength = meta.maxLength or 200
        if #value > maxLength then
            return false, "text is longer than " .. maxLength .. " characters"
        end

        return true, value
    elseif kind == "option" then
        if type(value) ~= "string" then
            return false, "expected one of: " .. table.concat(meta.options or {}, ", ")
        end

        local option = findOption(meta.options or {}, value)
        if not option then
            return false, "expected one of: " .. table.concat(meta.options or {}, ", ")
        end

        return true, option
    elseif kind == "options" then
        if type(value) ~= "table" then
            return false, "expected a list of options"
        end

        local result = {}
        local seen = {}

        for index, item in value do
            if type(index) ~= "number" or type(item) ~= "string" then
                return false, "expected a list of option names"
            end

            local option = findOption(meta.options or {}, item)
            if not option then
                return false, "'" .. item .. "' is not one of: " .. table.concat(meta.options or {}, ", ")
            end

            if not seen[option] then
                seen[option] = true
                table.insert(result, option)
            end
        end

        local minSelected = meta.minSelected or 0
        local maxSelected = meta.maxSelected or #(meta.options or {})

        if #result < minSelected then
            return false, "select at least " .. minSelected
        end
        if #result > maxSelected then
            return false, "select at most " .. maxSelected
        end

        return true, result
    end

    return false, "unknown flag kind '" .. tostring(kind) .. "'"
end

-- Parses command-line text into a value of the flag's kind.
function FlagValidator.parse(meta: Meta, text: string): (boolean, any)
    local kind = meta.kind

    if kind == "boolean" then
        local lowered = string.lower(text)
        if lowered == "true" or lowered == "on" or lowered == "yes" or lowered == "1" then
            return true, true
        elseif lowered == "false" or lowered == "off" or lowered == "no" or lowered == "0" then
            return true, false
        end

        return false, "expected on/off"
    elseif kind == "number" then
        local number = tonumber(text)
        if number == nil then
            return false, "expected a number"
        end

        return FlagValidator.normalise(meta, number)
    elseif kind == "options" then
        local items = {}
        for item in string.gmatch(text, "[^,]+") do
            table.insert(items, (string.gsub(item, "^%s*(.-)%s*$", "%1")))
        end

        return FlagValidator.normalise(meta, items)
    end

    return FlagValidator.normalise(meta, text)
end

function FlagValidator.equals(a: any, b: any): boolean
    if type(a) == "table" and type(b) == "table" then
        if #a ~= #b then
            return false
        end

        for index = 1, #a do
            if a[index] ~= b[index] then
                return false
            end
        end

        return true
    end

    return a == b
end

function FlagValidator.copy(value: any): any
    if type(value) == "table" then
        return table.clone(value)
    end

    return value
end

function FlagValidator.format(value: any): string
    if type(value) == "table" then
        return table.concat(value, ", ")
    end

    return tostring(value)
end

return FlagValidator
