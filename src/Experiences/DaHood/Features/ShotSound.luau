--!nonstrict
-- Plays a chosen sound on this client when the equipped gun's Ammo value
-- drops (i.e. when you fire), optionally muting the tool's own sounds.
-- From "Hit Sound" in deobfuscated (15); renamed because it reacts to your
-- shots, not to hits.
--
-- Fixed from the original: it compared every change against the ammo count
-- seen when the tool was first equipped (the "last value" was never updated),
-- and `Ammo and Ammo:IsA(...) or Ammo:IsA(...)` errored for tools without Ammo.

local ShotSounds = require("@Experiences/DaHood/Data/ShotSounds")
local PropertyRestorer = require("@Shared/Utils/PropertyRestorer")
local CharacterWatcher = require("@Shared/Utils/CharacterWatcher")
local Maid = require("@Shared/Utils/Maid")
local Env = require("@Shared/Utils/Env")

local SoundService = Env.service("SoundService")

local ShotSound = {
    name = "Shot sound",
    SOUND_NAMES = ShotSounds.order,
}

local function getAmmoValue(tool: Tool): (IntValue | NumberValue)?
    local ammo = tool:FindFirstChild("Ammo")
    if ammo and (ammo:IsA("IntValue") or ammo:IsA("NumberValue")) then
        return ammo :: any
    end

    return nil
end

function ShotSound.init(context)
    local flags = context.flags
    local maid = context.maid

    local muteRestorer = maid:GiveTask(PropertyRestorer.new())
    local toolMaids: { [Tool]: any } = {}

    local function play()
        local soundId = ShotSounds.ids[flags.get("shot_sound")]
        if not soundId then
            return
        end

        local sound = Instance.new("Sound")
        sound.SoundId = soundId
        sound.Volume = flags.get("shot_sound_volume") / 50
        sound.Parent = SoundService

        sound.Ended:Once(function()
            sound:Destroy()
        end)

        -- Fallback in case the asset never loads and Ended never fires.
        task.delay(5, function()
            if sound.Parent then
                sound:Destroy()
            end
        end)

        sound:Play()
    end

    local function muteSound(sound: Sound, toolMaid)
        if not flags.get("shot_sound_enabled") or not flags.get("shot_sound_mute_game") then
            return
        end

        muteRestorer:set(sound, "Volume", 0)

        -- The game may set the volume again before playing; keep it at 0 and
        -- remember the game's value for restoring.
        toolMaid:GiveTask(sound:GetPropertyChangedSignal("Volume"):Connect(function()
            if muteRestorer:isChanged(sound, "Volume") and sound.Volume ~= 0 then
                muteRestorer:setOriginal(sound, "Volume", sound.Volume)
                sound.Volume = 0
            end
        end))
    end

    local function watchTool(tool: Tool)
        if toolMaids[tool] then
            return
        end

        local toolMaid = Maid.new()
        toolMaids[tool] = toolMaid

        local ammo = getAmmoValue(tool)
        if ammo then
            local lastValue = ammo.Value

            toolMaid:GiveTask(ammo:GetPropertyChangedSignal("Value"):Connect(function()
                local value = ammo.Value
                if flags.get("shot_sound_enabled") and value < lastValue then
                    play()
                end

                lastValue = value
            end))
        end

        for _, descendant in tool:GetDescendants() do
            if descendant:IsA("Sound") then
                muteSound(descendant, toolMaid)
            end
        end

        toolMaid:GiveTask(tool.DescendantAdded:Connect(function(descendant)
            if descendant:IsA("Sound") then
                muteSound(descendant, toolMaid)
            end
        end))

        toolMaid:GiveTask(function()
            for _, descendant in tool:GetDescendants() do
                if descendant:IsA("Sound") then
                    muteRestorer:restoreInstance(descendant)
                end
            end
        end)
    end

    local function unwatchTool(tool: Tool)
        local toolMaid = toolMaids[tool]
        if toolMaid then
            toolMaids[tool] = nil
            toolMaid:DoCleaning()
        end
    end

    local function rewatchAll()
        local tools = {}
        for tool in toolMaids do
            table.insert(tools, tool)
        end

        for _, tool in tools do
            unwatchTool(tool)
            watchTool(tool)
        end
    end

    maid:GiveTask(function()
        for tool in toolMaids do
            unwatchTool(tool)
        end
    end)

    maid:GiveTask(CharacterWatcher.watch(context.localPlayer, function(character, characterMaid)
        characterMaid:GiveTask(character.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then
                watchTool(child)
            end
        end))

        characterMaid:GiveTask(character.ChildRemoved:Connect(function(child)
            if child:IsA("Tool") then
                unwatchTool(child)
            end
        end))

        for _, child in character:GetChildren() do
            if child:IsA("Tool") then
                watchTool(child)
            end
        end
    end))

    -- Re-evaluate muting when the relevant toggles change.
    maid:GiveTask(flags.onChanged("shot_sound_enabled", rewatchAll))
    maid:GiveTask(flags.onChanged("shot_sound_mute_game", rewatchAll))

    context.commands:register({
        name = "shotsound",
        description = "play the selected shot sound once",
        run = function()
            play()
            return "playing " .. flags.get("shot_sound")
        end,
    })
end

return ShotSound
