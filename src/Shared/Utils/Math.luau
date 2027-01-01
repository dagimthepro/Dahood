--!strict
-- Number helpers (recovered from the v3 bundle, Shared/Utils/Math).

local Math = {}

function Math.round(number: number, decimals: number?): number
    local multiplier = 10 ^ (decimals or 0)
    return math.floor(number * multiplier + 0.5) / multiplier
end

return Math
