--!nonstrict
-- Local-only looks for the tools you hold:
--   * gun skin changer (texture swap; deobfuscated (15) "Select Skin/Apply Skin")
--   * tool material + colour (deobfuscated (15) "White Guns", Juju 2025 "material tools")
--
-- v3/Skido rewrote the texture every frame from a RenderStepped binding and
-- could not undo it; here textures and materials are applied when a tool is
-- equipped or a setting changes, and restored when the tool is unequipped,
-- the toggle is turned off or the script unloads.

local SkinTextures = require("@Experiences/DaHood/Data/SkinTextures")
local PropertyRestorer = require("@Shared/Utils/PropertyRestorer")
local CharacterWatcher = require("@Shared/Utils/CharacterWatcher")
local Maid = require("@Shared/Utils/Maid")

local WeaponVisuals = {
    name = "Weapon visuals",
    MATERIALS = { "ForceField", "Neon", "Glass", "SmoothPlastic", "Foil" },
}

function WeaponVisuals.skinNames(): { string }
    local names = {}
    for name in SkinTextures do
        table.insert(names, name)
    end
    table.sort(names)

    return names
end

local function hsv(hue: number, saturation: number): Color3
    return Color3.fromHSV(hue / 360, saturation / 100, 1)
end

-- The textured mesh inside a Da Hood gun is named "Default" (MeshPart or SpecialMesh).
local function setTexture(restorer, tool: Tool, textureId: string?)
    local default = tool:FindFirstChild("Default")
    if not default then
        return
    end

    if default:IsA("MeshPart") then
        if textureId then
            restorer:set(default, "TextureID", textureId)
        else
            restorer:restoreProperty(default, "TextureID")
        end
    elseif default:IsA("SpecialMesh") then
        if textureId then
            restorer:set(default, "TextureId", textureId)
        else
            restorer:restoreProperty(default, "TextureId")
        end
    end
end

function WeaponVisuals.init(context)
    local flags = context.flags
    local maid = context.maid

    local equipped: { [Tool]: { restorer: any, maid: any } } = {}

    local function applyToTool(tool: Tool)
        local state = equipped[tool]
        if not state then
            return
        end

        local restorer = state.restorer

        local skins = flags.get("weapon_skin_enabled") and SkinTextures[flags.get("weapon_skin")]
        setTexture(restorer, tool, skins and skins[tool.Name] or nil)

        local materialEnabled = flags.get("weapon_material_enabled")
        local material = Enum.Material[flags.get("weapon_material")]
        local color = hsv(flags.get("weapon_hue"), flags.get("weapon_saturation"))

        for _, descendant in tool:GetDescendants() do
            if descendant:IsA("BasePart") then
                if materialEnabled then
                    restorer:set(descendant, "Material", material)
                    restorer:set(descendant, "Color", color)
                else
                    restorer:restoreProperty(descendant, "Material")
                    restorer:restoreProperty(descendant, "Color")
                end
            end
        end
    end

    local function refreshAll()
        for tool in equipped do
            applyToTool(tool)
        end
    end

    local function onEquipped(tool: Tool)
        if equipped[tool] then
            return
        end

        local toolMaid = Maid.new()
        local restorer = toolMaid:GiveTask(PropertyRestorer.new())
        equipped[tool] = { restorer = restorer, maid = toolMaid }

        toolMaid:GiveTask(tool.DescendantAdded:Connect(function()
            task.defer(applyToTool, tool)
        end))

        applyToTool(tool)
    end

    local function onUnequipped(tool: Tool)
        local state = equipped[tool]
        if not state then
            return
        end

        equipped[tool] = nil
        state.maid:DoCleaning()
    end

    maid:GiveTask(function()
        for tool in equipped do
            onUnequipped(tool)
        end
    end)

    maid:GiveTask(CharacterWatcher.watch(context.localPlayer, function(character, characterMaid)
        characterMaid:GiveTask(character.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then
                onEquipped(child)
            end
        end))

        characterMaid:GiveTask(character.ChildRemoved:Connect(function(child)
            if child:IsA("Tool") then
                onUnequipped(child)
            end
        end))

        characterMaid:GiveTask(function()
            for tool in equipped do
                onUnequipped(tool)
            end
        end)

        for _, child in character:GetChildren() do
            if child:IsA("Tool") then
                onEquipped(child)
            end
        end
    end))

    for _, flag in { "weapon_skin_enabled", "weapon_skin", "weapon_material_enabled", "weapon_material", "weapon_hue", "weapon_saturation" } do
        maid:GiveTask(flags.onChanged(flag, refreshAll))
    end
end

return WeaponVisuals
