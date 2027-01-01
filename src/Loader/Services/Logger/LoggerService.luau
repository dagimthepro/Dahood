--!strict
-- Console logging. v3's LoggerService kicked the local player on a critical
-- error in obfuscated builds; errors are now only reported.

local ProjectInfo = require("@Shared/Constants/ProjectInfo")

local PREFIX = "[" .. ProjectInfo.name .. "] "

local LoggerService = {}

function LoggerService.info(message: string)
    print(PREFIX .. message)
end

function LoggerService.warn(message: string)
    warn(PREFIX .. message)
end

function LoggerService.error(message: string)
    warn(PREFIX .. "ERROR: " .. message)
end

return LoggerService
