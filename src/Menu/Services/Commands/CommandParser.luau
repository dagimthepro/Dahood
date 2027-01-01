--!strict
-- Splits a command line into tokens. Pure, no Roblox APIs.
--   config save "my config"   -> { "config", "save", "my config" }
--   notify it's done          -> { "notify", "it's", "done" }
-- Double quotes group words anywhere; an apostrophe groups words only when it
-- starts a word ('my config'); a backslash escapes the next character.

local CommandParser = {}

function CommandParser.tokenize(input: string): ({ string }?, string?)
    local tokens = {}
    local current = {}
    local hasToken = false
    local quote: string? = nil
    local index = 1
    local length = #input

    while index <= length do
        local character = string.sub(input, index, index)

        if character == "\\" and index < length then
            index += 1
            table.insert(current, string.sub(input, index, index))
            hasToken = true
        elseif quote then
            if character == quote then
                quote = nil
            else
                table.insert(current, character)
            end
        elseif character == '"' or (character == "'" and not hasToken) then
            -- An apostrophe only quotes at the start of a word, so "it's" stays one word.
            quote = character
            hasToken = true
        elseif string.match(character, "%s") then
            if hasToken then
                table.insert(tokens, table.concat(current))
                table.clear(current)
                hasToken = false
            end
        else
            table.insert(current, character)
            hasToken = true
        end

        index += 1
    end

    if quote then
        return nil, "unterminated " .. quote .. " quote"
    end

    if hasToken then
        table.insert(tokens, table.concat(current))
    end

    return tokens, nil
end

return CommandParser
