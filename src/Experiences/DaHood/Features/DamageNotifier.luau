--!nonstrict
-- Shows a notification with the player who last damaged you, read from your
-- own character's BodyEffects.LastDamager (from the "Hit by ..." toasts in
-- deobfuscated (15)). Reads only your own character; off by default.
-- Not verified on the current Da Hood build: that LastDamager still exists
-- and holds the attacker's character model.

local CharacterWatcher = require("@Shared/Utils/CharacterWatcher")
local Env = require("@Shared/Utils/Env")

local Players = Env.service("Players")

local REPEAT_COOLDOWN = 1.5
local WAIT_TIMEOUT = 15

local DamageNotifier = {
    name = "Damage notifier",
}

function DamageNotifier.init(context)
    local flags = context.flags
    local maid = context.maid
    local lastShown: { [Player]: number } = {}

    maid:GiveTask(CharacterWatcher.watch(context.localPlayer, function(character, characterMaid)
        local bodyEffects = character:WaitForChild("BodyEffects", WAIT_TIMEOUT)
        local lastDamager = bodyEffects and bodyEffects:WaitForChild("LastDamager", WAIT_TIMEOUT)

        if not lastDamager or not lastDamager:IsA("ObjectValue") or character.Parent == nil then
            return
        end

        characterMaid:GiveTask(lastDamager:GetPropertyChangedSignal("Value"):Connect(function()
            if not flags.get("damage_notifier") then
                return
            end

            -- Usually the attacker's character model; accept a Player too.
            local value = lastDamager.Value
            local attacker = nil
            if value and value:IsA("Player") then
                attacker = value
            elseif value and value:IsA("Model") then
                attacker = Players:GetPlayerFromCharacter(value)
            end

            if not attacker or attacker == context.localPlayer then
                return
            end

            local now = os.clock()
            if lastShown[attacker] and now - lastShown[attacker] < REPEAT_COOLDOWN then
                return
            end

            lastShown[attacker] = now
            context.notify(("Hit by %s (@%s)"):format(attacker.DisplayName, attacker.Name), {
                userId = attacker.UserId,
                duration = 4,
            })
        end))
    end))

    maid:GiveTask(Players.PlayerRemoving:Connect(function(player)
        lastShown[player] = nil
    end))
end

return DamageNotifier
