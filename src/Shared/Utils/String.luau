--!strict
-- String helpers (recovered from the v3 bundle, Shared/Utils/String).
--
-- v3 built names from utf8.char(0..255), which produces control and multi-byte
-- characters; names are now plain alphanumerics.

local ALPHABET = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
local random = Random.new()

local String = {}

function String.randomString(length: number): string
    local characters = table.create(length)

    for index = 1, length do
        local position = random:NextInteger(1, #ALPHABET)
        characters[index] = string.sub(ALPHABET, position, position)
    end

    return table.concat(characters)
end

function String.trim(text: string): string
    return (string.gsub(text, "^%s*(.-)%s*$", "%1"))
end

return String
