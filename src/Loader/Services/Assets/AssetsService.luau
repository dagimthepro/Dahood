--!nonstrict
-- Finds optional assets in the local asset folders. Never downloads anything.

local AssetsConfig = require("@Loader/Services/Assets/AssetsConfig")
local AssetsManager = require("@Loader/Services/Assets/AssetsManager")
local ProjectInfo = require("@Shared/Constants/ProjectInfo")
local Env = require("@Shared/Utils/Env")

local AssetsService = {}

export type Summary = { images: number, fonts: number, missing: { string } }

local function findFile(subfolder: string, fileName: string): string?
    for _, folder in ProjectInfo.assetFolders do
        local path = folder .. "/" .. subfolder .. "/" .. fileName
        if Env.isFile(path) then
            return path
        end
    end

    return nil
end

function AssetsService.init(): Summary
    local summary = { images = 0, fonts = 0, missing = {} }

    if not Env.fileSystem.available then
        return summary
    end

    for _, fileName in AssetsConfig.images do
        local path = findFile("Images", fileName)
        if path and AssetsManager.loadFile(path) then
            summary.images += 1
        else
            table.insert(summary.missing, fileName)
        end
    end

    for _, fileName in AssetsConfig.fonts do
        local path = findFile("Fonts", fileName)
        if path and AssetsManager.loadFile(path) then
            summary.fonts += 1
        else
            table.insert(summary.missing, fileName)
        end
    end

    return summary
end

return AssetsService
