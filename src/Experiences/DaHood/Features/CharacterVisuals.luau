--!nonstrict
-- Local-only looks for your own character:
--   * material + colour override (from "White Character" in deobfuscated (15)
--     and "character material" in the Juju 2025 script)
--   * outline highlight (Juju 2025 "character highlight")
--   * client-side headless (deobfuscated (15) "Headless (Client Sided)", now reversible)
--
-- Property changes made by a client on its own character's parts are not
-- replicated, so other players never see these. Everything is restored when
-- the toggles are turned off or the script unloads.

local PropertyRestorer = require("@Shared/Utils/PropertyRestorer")
local CharacterWatcher = require("@Shared/Utils/CharacterWatcher")
local Env = require("@Shared/Utils/Env")

local CharacterVisuals = {
    name = "Character visuals",
    MATERIALS = { "ForceField", "Neon", "Glass", "SmoothPlastic", "Foil" },
}

local function hsv(hue: number, saturation: number): Color3
    return Color3.fromHSV(hue / 360, saturation / 100, 1)
end

local function isBodyPart(instance: Instance): boolean
    return instance:IsA("BasePart") and instance.Name ~= "HumanoidRootPart" and instance:FindFirstAncestorOfClass("Tool") == nil
end

function CharacterVisuals.init(context)
    local flags = context.flags
    local maid = context.maid

    local materialRestorer = maid:GiveTask(PropertyRestorer.new())
    local headlessRestorer = maid:GiveTask(PropertyRestorer.new())

    local character: Model? = nil
    local highlight: Highlight? = nil

    local function applyMaterialTo(part: BasePart)
        materialRestorer:set(part, "Material", Enum.Material[flags.get("char_material")])
        materialRestorer:set(part, "Color", hsv(flags.get("char_hue"), flags.get("char_saturation")))
    end

    local function refreshMaterial()
        if not flags.get("char_material_enabled") or not character then
            materialRestorer:restoreAll()
            return
        end

        for _, descendant in character:GetDescendants() do
            if isBodyPart(descendant) then
                applyMaterialTo(descendant)
            end
        end
    end

    local function refreshHeadless()
        headlessRestorer:restoreAll()

        if not flags.get("char_headless") or not character then
            return
        end

        local head = character:FindFirstChild("Head")
        if not head or not head:IsA("BasePart") then
            return
        end

        headlessRestorer:set(head, "Transparency", 1)

        for _, child in head:GetChildren() do
            if child:IsA("Decal") then
                headlessRestorer:set(child, "Transparency", 1)
            end
        end
    end

    local function refreshHighlight()
        if not flags.get("char_highlight") or not character then
            if highlight then
                highlight:Destroy()
                highlight = nil
            end

            return
        end

        if not highlight then
            highlight = Instance.new("Highlight")
            highlight.DepthMode = Enum.HighlightDepthMode.Occluded
            highlight.Parent = Env.guiParent()
        end

        local color = hsv(flags.get("char_highlight_hue"), 70)
        highlight.Adornee = character
        highlight.FillColor = color
        highlight.OutlineColor = color
        highlight.FillTransparency = flags.get("char_highlight_fill") / 100
        highlight.OutlineTransparency = 0
    end

    maid:GiveTask(function()
        if highlight then
            highlight:Destroy()
            highlight = nil
        end
    end)

    maid:GiveTask(CharacterWatcher.watch(context.localPlayer, function(newCharacter, characterMaid)
        character = newCharacter

        characterMaid:GiveTask(newCharacter.DescendantAdded:Connect(function(descendant)
            if flags.get("char_material_enabled") and isBodyPart(descendant) then
                applyMaterialTo(descendant)
            end

            if
                flags.get("char_headless")
                and (descendant.Name == "Head" or (descendant:IsA("Decal") and descendant.Parent and descendant.Parent.Name == "Head"))
            then
                refreshHeadless()
            end
        end))

        characterMaid:GiveTask(function()
            if character == newCharacter then
                character = nil
            end

            materialRestorer:restoreAll()
            headlessRestorer:restoreAll()
            refreshHighlight()
        end)

        refreshMaterial()
        refreshHeadless()
        refreshHighlight()
    end))

    for _, flag in { "char_material_enabled", "char_material", "char_hue", "char_saturation" } do
        maid:GiveTask(flags.onChanged(flag, refreshMaterial))
    end

    maid:GiveTask(flags.onChanged("char_headless", refreshHeadless))

    for _, flag in { "char_highlight", "char_highlight_hue", "char_highlight_fill" } do
        maid:GiveTask(flags.onChanged(flag, refreshHighlight))
    end
end

return CharacterVisuals
