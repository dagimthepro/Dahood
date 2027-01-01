--!strict
-- Reports which optional executor APIs are present. Nothing here is required:
-- features that need a missing API say so when they are used.

local Env = require("@Shared/Utils/Env")

local EnvironmentService = {}

local OPTIONAL = {
    { key = "fileSystem", label = "configs (writefile/readfile/isfile/makefolder)" },
    { key = "listFiles", label = "config list (listfiles)" },
    { key = "deleteFiles", label = "config delete (delfile)" },
    { key = "clipboard", label = "copy job id (setclipboard)" },
    { key = "fpsCap", label = "FPS cap (setfpscap)" },
    { key = "customAssets", label = "custom menu fonts/icons (getcustomasset)" },
}

function EnvironmentService.missingFeatures(): { string }
    local capabilities = Env.capabilities()
    local missing = {}

    for _, entry in OPTIONAL do
        if not capabilities[entry.key] then
            table.insert(missing, entry.label)
        end
    end

    return missing
end

return EnvironmentService
