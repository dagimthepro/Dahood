--!nonstrict
-- Rejoin, server hop and join-script copy (deobfuscated (15) "Rejoin"/"Server
-- Hop", Juju 2025 "misc > main > server").
--
-- Network: the server hop is the only place in the project that makes an
-- HTTP request. It reads https://games.roblox.com/v1/games/<placeId>/servers/Public
-- (Roblox's own public server list) when you press the button or run `hop`,
-- and sends nothing else.
--
-- Changed from the originals: no self-kick before teleporting (Juju kicked
-- the player with "R.." / "H.." first), teleport failures are reported, and
-- rejoining a server where you are alone goes to a new server instead.

local ServerSelection = require("@Experiences/DaHood/Features/ServerSelection")
local NotificationService = require("@Menu/Services/Notifications/NotificationService")
local FlagService = require("@Menu/Services/Flags/FlagService")
local Env = require("@Shared/Utils/Env")
local Errors = require("@Shared/Utils/Errors")

local TeleportService = Env.service("TeleportService")
local HttpService = Env.service("HttpService")
local Players = Env.service("Players")

local MAX_PAGES = 3
local SERVERS_URL = "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100"

local ServerTools = {
    name = "Server tools",
    _busy = false,
}

local function notify(text: string, kind: string?)
    NotificationService.notify(text, { kind = kind or "info", duration = 5 })
end

local function fetchServers(): ({ ServerSelection.Server }?, string?)
    local servers = {}
    local cursor = nil

    for _ = 1, MAX_PAGES do
        local url = SERVERS_URL:format(game.PlaceId)
        if cursor then
            url ..= "&cursor=" .. HttpService:UrlEncode(cursor)
        end

        local body, err = Env.httpGet(url)
        if not body then
            if #servers > 0 then
                break
            end

            return nil, "could not read the server list (" .. tostring(err) .. ")"
        end

        local ok, decoded = pcall(HttpService.JSONDecode, HttpService, body)
        if not ok or type(decoded) ~= "table" then
            if #servers > 0 then
                break
            end

            return nil, "the server list was not valid JSON"
        end

        for _, server in ServerSelection.parse(decoded.data) do
            table.insert(servers, server)
        end

        cursor = decoded.nextPageCursor
        if type(cursor) ~= "string" or cursor == "" then
            break
        end
    end

    return servers, nil
end

function ServerTools.rejoin(): string
    local localPlayer = Players.LocalPlayer

    if #Players:GetPlayers() <= 1 or game.PrivateServerId ~= "" then
        -- An empty server closes when you leave; private servers reject instance teleports.
        TeleportService:Teleport(game.PlaceId, localPlayer)
        return "joining a new server (this one would close or is private)"
    end

    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, localPlayer)
    return "rejoining this server"
end

function ServerTools.hop(minPlayers: number?, maxPlayers: number?): string
    if ServerTools._busy then
        error("a server hop is already in progress")
    end

    ServerTools._busy = true

    local ok, result = pcall(function()
        local servers, err = fetchServers()
        if not servers then
            error(err)
        end

        local server, description = ServerSelection.choose(servers, {
            currentJobId = game.JobId,
            minPlayers = minPlayers or FlagService.get("hop_min_players"),
            maxPlayers = maxPlayers or FlagService.get("hop_max_players"),
            preference = FlagService.get("hop_preference"),
        })

        if not server then
            error(description)
        end

        TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id, Players.LocalPlayer)
        return "joining a server with " .. description
    end)

    ServerTools._busy = false

    if not ok then
        error(Errors.message(result), 0)
    end

    return result
end

function ServerTools.joinScript(): string
    return ('game:GetService("TeleportService"):TeleportToPlaceInstance(%d, "%s")'):format(game.PlaceId, game.JobId)
end

local function runAndNotify(action: () -> string)
    task.spawn(function()
        local ok, message = pcall(action)
        notify(ok and message or Errors.message(message), ok and "info" or "error")
    end)
end

-- Button callbacks for the menu config.
function ServerTools.onRejoinPressed()
    runAndNotify(ServerTools.rejoin)
end

function ServerTools.onHopPressed()
    runAndNotify(function()
        return ServerTools.hop(nil, nil)
    end)
end

function ServerTools.onCopyJoinScriptPressed()
    if Env.setClipboard(ServerTools.joinScript()) then
        notify("join script copied to the clipboard")
    else
        notify("this executor has no setclipboard", "warn")
    end
end

function ServerTools.init(context)
    context.maid:GiveTask(TeleportService.TeleportInitFailed:Connect(function(player, result, message)
        if player == context.localPlayer then
            notify(("teleport failed (%s): %s"):format(tostring(result), tostring(message)), "error")
        end
    end))

    context.commands:register({
        name = "rejoin",
        aliases = { "rj" },
        description = "rejoin this server",
        run = ServerTools.rejoin,
    })

    context.commands:register({
        name = "hop",
        description = "join another public server (optional player range)",
        args = {
            { name = "min", kind = "integer", optional = true, min = 0, max = 100 },
            { name = "max", kind = "integer", optional = true, min = 0, max = 100 },
        },
        run = function(args)
            return ServerTools.hop(args.min, args.max)
        end,
    })

    context.commands:register({
        name = "jobid",
        description = "show this server's job id (copies a join script when possible)",
        run = function()
            local copied = Env.setClipboard(ServerTools.joinScript())
            return "job id " .. game.JobId .. (copied and " (join script copied)" or "")
        end,
    })
end

return ServerTools
