--!nonstrict
-- Calls a handler for a player's current and future characters, giving each
-- character its own maid that is cleaned when the character is replaced or
-- removed.

local Maid = require("@Shared/Utils/Maid")

local CharacterWatcher = {}

-- Returns a maid; cleaning it stops watching and cleans the current character's maid.
function CharacterWatcher.watch(player: Player, onCharacter: (character: Model, characterMaid: Maid.Maid) -> ()): Maid.Maid
    local watcherMaid = Maid.new()

    local function attach(character: Model)
        local characterMaid = Maid.new()
        watcherMaid:Set("character", characterMaid)

        task.spawn(onCharacter, character, characterMaid)
    end

    watcherMaid:GiveTask(player.CharacterAdded:Connect(attach))
    watcherMaid:GiveTask(player.CharacterRemoving:Connect(function()
        watcherMaid:Set("character", nil)
    end))

    if player.Character then
        attach(player.Character)
    end

    return watcherMaid
end

return CharacterWatcher
