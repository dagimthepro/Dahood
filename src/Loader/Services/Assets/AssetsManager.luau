--!nonstrict
-- Loads optional fonts and images from local files via getcustomasset
-- (based on v3 Loader/Services/Assets/AssetsManager; the HTTP download path was removed).

local Env = require("@Shared/Utils/Env")

local HttpService = Env.service("HttpService")

local AssetsManager = {
    _images = {} :: { [string]: string },
    _fonts = {} :: { [string]: Font },
}

local function baseName(path: string): string
    local fileName = string.match(path, "([^/\\]+)$") or path
    return (string.gsub(fileName, "%.[^%.]+$", ""))
end

local function extension(path: string): string
    return string.lower(string.match(path, "%.([^%.]+)$") or "")
end

-- Roblox loads custom fonts through a font-family JSON that points at the TTF asset.
local function loadFont(path: string): boolean
    local fontAsset = Env.getCustomAsset(path)
    if not fontAsset then
        return false
    end

    local familyPath = path .. ".font.json"
    local familyJson = HttpService:JSONEncode({
        name = baseName(path),
        faces = {
            {
                name = "Regular",
                weight = 400,
                style = "normal",
                assetId = fontAsset,
            },
        },
    })

    -- Kept next to the font: some executors resolve custom assets from the
    -- workspace file itself, so deleting it after getcustomasset can break the font.
    local written = Env.writeFile(familyPath, familyJson)
    if not written then
        return false
    end

    local familyAsset = Env.getCustomAsset(familyPath)
    if not familyAsset then
        return false
    end

    local ok, font = pcall(Font.new, familyAsset, Enum.FontWeight.Regular, Enum.FontStyle.Normal)
    if not ok then
        return false
    end

    AssetsManager._fonts[baseName(path)] = font
    return true
end

local function loadImage(path: string): boolean
    local imageAsset = Env.getCustomAsset(path)
    if not imageAsset then
        return false
    end

    AssetsManager._images[baseName(path)] = imageAsset
    return true
end

function AssetsManager.loadFile(path: string): boolean
    local kind = extension(path)

    if kind == "ttf" or kind == "otf" then
        return loadFont(path)
    elseif kind == "png" or kind == "jpg" or kind == "jpeg" then
        return loadImage(path)
    end

    return false
end

function AssetsManager.getImage(name: string): string?
    return AssetsManager._images[name]
end

function AssetsManager.getFont(name: string): Font?
    return AssetsManager._fonts[name]
end

return AssetsManager
