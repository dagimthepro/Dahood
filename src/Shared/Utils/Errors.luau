--!strict
-- Turns an error value into a message for the player: drops the one
-- "chunk:line: " prefix that error() adds, and nothing further inside the
-- message (a message may itself quote another error with a position).

local Errors = {}

function Errors.message(err: any): string
    local text = tostring(err)

    -- Executor chunk names usually look like [string "name"]:12: ...
    local stripped, count = string.gsub(text, '^%[string ".-"%]:%d+: ', "", 1)
    if count > 0 then
        return stripped
    end

    -- Other chunk names and script paths: no spaces or colons before :line:
    stripped = string.gsub(text, "^[^%s:]+:%d+: ", "", 1)
    return stripped
end

return Errors
