--!strict
-- Pure choice of a server from Roblox's public server list (no Roblox APIs,
-- testable outside the game). Merges the two server-hop variants found in the
-- sources: min/max player range from deobfuscated (15) and "most players"
-- from the Juju 2025 script.

export type Server = {
    id: string,
    playing: number,
    maxPlayers: number,
}

export type Preference = "Most players" | "Fewest players" | "Random"

export type Options = {
    currentJobId: string,
    minPlayers: number,
    maxPlayers: number,
    preference: Preference,
    -- Injected so tests are deterministic; receives (1, count).
    random: ((number, number) -> number)?,
}

local ServerSelection = {
    PREFERENCES = { "Most players", "Fewest players", "Random" },
}

-- Keeps only well-formed entries; the web API sometimes omits fields.
function ServerSelection.parse(data: any): { Server }
    local servers = {}

    if type(data) ~= "table" then
        return servers
    end

    for _, entry in data do
        if
            type(entry) == "table"
            and type(entry.id) == "string"
            and type(entry.playing) == "number"
            and type(entry.maxPlayers) == "number"
        then
            table.insert(servers, { id = entry.id, playing = entry.playing, maxPlayers = entry.maxPlayers })
        end
    end

    return servers
end

function ServerSelection.choose(servers: { Server }, options: Options): (Server?, string)
    local candidates: { Server } = {}

    for _, server in servers do
        if
            server.id ~= options.currentJobId
            and server.playing < server.maxPlayers
            and server.playing >= options.minPlayers
            and server.playing <= options.maxPlayers
        then
            table.insert(candidates, server)
        end
    end

    if #candidates == 0 then
        return nil, ("no server with %d-%d players and a free slot"):format(options.minPlayers, options.maxPlayers)
    end

    local chosen: Server
    if options.preference == "Random" then
        local pick = options.random or function(low: number, high: number)
            return math.random(low, high)
        end
        chosen = candidates[pick(1, #candidates)]
    else
        local wantMost = options.preference ~= "Fewest players"
        chosen = candidates[1]

        for _, server in candidates do
            if (wantMost and server.playing > chosen.playing) or (not wantMost and server.playing < chosen.playing) then
                chosen = server
            end
        end
    end

    return chosen, ("%d/%d players"):format(chosen.playing, chosen.maxPlayers)
end

return ServerSelection
