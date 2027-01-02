--!nonstrict
-- Dahood loader. One file for every client, the main and the alts.
--
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/dagimthepro/Dahood/main/loader.lua"))()
--
-- 1. Run it on every client (same PC). Each one shows a small window with an Owner button.
-- 2. On the main account press Owner. The other clients change to "<name> is choosing".
-- 3. The main shows Sniper and Stand. Click one. Every other client loads that bot with the
--    settings below, the main loads the ; bar, and all the windows close.
--
-- The clients find each other through the executor workspace folder dahood_bus/, the same folder the
-- bar and the bots use, so they must run on the same PC. Nothing here goes through Roblox chat.
--
-- Settings: the tables below are what the alts hand to the bots. To change them for one session
-- without editing this file, set getgenv().DahoodConfig on each alt before running the loader:
--   getgenv().DahoodConfig = { Sniper = { Guns = { "Rifle" } }, Stand = { StandMode = "TheWorld" }, Whitelist = { 123 } }
-- Keys you give replace the defaults, the rest stay. A bot is loaded once per session: to switch from
-- one bot to the other on an alt, rejoin first.

local REPO = "https://raw.githubusercontent.com/dagimthepro/Dahood/main/"

-- Each bot refuses to start unless getgenv()._ holds exactly this text (the bots' own check).
local GATE = "Join discord.gg/msgabv2t9Q | discord.gg/stando to get latest update ok bai | If you pay for this script you get scammed, this script is completely free ok"

-- Whitelist: user ids (numbers) the sniper never targets. Empty by default. Add your alts' ids
-- here or through DahoodConfig, otherwise a sniper can pick another of your alts as a target.
local DEFAULT_WHITELIST = {}

-- Sniper settings. Every key the bot reads is present, because it reads them without checking.
-- The values are mine, not yours: they are valid for how the bot uses them (checked in its code)
-- but none of them is tuned. Edit what you care about.
local DEFAULT_SNIPER = {
    Guns = { "Aug" },                   -- pieces of shop item names, e.g. "Rifle" matches [Rifle]
    Strafe = "Normal",                  -- "Normal" or "Random" (anything else makes the bot kick itself)
    Void = "Unhittable",                -- "Unhittable", "Rotation", "Lerp", "Custom" or "Meta"
    CFrame = { 100000, 100000, 100000 }, -- only read when Void = "Custom": x range, y, z range
    Lerp = 0.5,                         -- only read when Void = "Lerp": a number
    Prediction = 0.1,                   -- these two are not read by this build of the bot,
    Multiplier = 1,                     -- only set by its commands
    TimesAmmo = 2,                      -- ammo purchases per refill
    SpareAmmo = 10,                     -- refill when the reserve drops below this
    ForceAmmo = 3,                      -- refill also when the reserve drops below this
    InstantRespawn = false,             -- true needs replicatesignal and gethiddenproperty in the executor
    Cooldown = 3,
    StompHeight = 3,
    RandomStompOffset = 1,
    CSync = false,                      -- true installs an __index hook
    TimeBeforeVoid = 1,
    ReloadBeforeStomp = false,
    FakePositionRefreshing = false,     -- the next six are not read by this build of the bot
    FakePositionRefreshTime = 1,
    FakePositionTime = 1,
    FreezeDelay = 0,
    RefreshDelay = 0,
    DoubleBarrelTime = 0,
    CustomAnimationPlay = false,
    CustomAnimation = false,            -- an animation id when CustomAnimationPlay is true
    CustomAnimationSpeed = 1,
    AuraRange = 30,
    SpamChat = false,                   -- true makes the bot chat one of Message on a timer
    Delay = 5,
    OnKilled = false,
    Message = { "gg" },
    SummonPrefix = "S",                 -- the text that summons the bot (typed into the bar)
    VoidingPrefix = "V",                -- the text that sends the bot into the void (typed into the bar)
    SpreadPrefix = "SS",                -- summon behind you, then glide with you ("ss name" follows that player)
    FormationRadius = 6,                -- studs from you (or the player followed) to the first row of bots behind you
    FormationSpacing = 5,               -- studs between neighbouring bots, sideways and from row to row
    FormationColumns = 2,               -- bots side by side in a row (1 = one single file behind you)
    FollowSmoothing = 7,                -- how fast a following bot closes the gap per second (7 = the stand's feel)
    FollowPose = true,                  -- bots read your real position from a file the bar writes (about 0.3 s less lag than Roblox shows them)
    FollowLead = false,                 -- seconds a bot aims ahead of you while you move; false = 1 / FollowSmoothing, 0 = off
    FollowEmote = 131108940793568,      -- emote the bots play all the time after ss (and what "emote default" picks); false = none
    BlockInterval = 0.05,               -- seconds between the bots' Block remote calls; 0 = every frame like the original (lags the server)
    FireGovernor = true,                -- true: guns fire at the pace the game's own client allows (the AUG about 4 shots a second) and the two settings below pace stomps and shop clicks; false = the original, every frame for all three
    StompInterval = 0.25,               -- seconds between the bots' Stomp remote calls (used while FireGovernor is true); 0 = every frame like the original
    BuyClickInterval = 0.25,            -- seconds between clicks on a shop item while buying (used while FireGovernor is true); 0 = every frame like the original
    BuyGiveUp = 12,                     -- seconds a purchase may take before the bot stops, says so on the bar and waits a minute; 0 = never give up, no cash check (the original)
    StaffAttribute = true,              -- also leave when a player gets the game's admin panel attribute (AdminPanelAllowed); false = only the group role check
    Blackbox = true,                    -- keep dahood_bus/blackbox_<bot>.json up to date and write kick_<bot>_<time>.json at a disconnect ("kicks" reads it)
    AutoMod = false,                    -- not read by this build of the bot
    CrewID = false,                     -- your crew's id (number) for the Crew! command
    VoidView = false,
    AntiStomp = true,
    LowGraphic = false,                 -- not read by this build of the bot
    HideScreen = false,
    CustomPrefix = "!",
    Fpscap = false,                     -- a number turns the fps cap on
}

-- Stand settings. Same rules: every key present, valid values, none of them tuned.
local DEFAULT_STAND = {
    Fps = false,                        -- a number turns the fps cap on
    Msg = "hi",                         -- what the stand says for the bar's /e msg
    CrewID = false,                     -- your crew's id (number) for the Crew! command
    Attack = "Light",                   -- "Light" or "Heavy"
    TPMode = "Cart",                    -- "Cart" or "Knock"
    GunMode = "Aug",                    -- "LMG", "Rifle", "Aug" or "Aug, Rifle"
    FlyMode = "Glide",                  -- "FlyV1", "FlyV2", "Glide", "Heaven" or "Hover" (plus the YBA modes)
    Position = "Under",                 -- "Under", "Alt" or "Walk"
    Resolver = false,
    ChatCmds = false,                   -- true lets the stand announce things in public chat
    AutoMask = false,
    MaskMode = "Skull",                 -- "Breathing", "Hockey", "Ninja", "Paintball", "Pumpkin", "Riot", "Skull", "Surgeon"
    AntiStomp = false,
    StandMode = "TheWorld",             -- "TheWorld", "Star Platinum: The World", "King Crimson", "Killer Queen", "D4C", "MIH", ...
    Smoothing = true,
    AttackMode = "Sky",                 -- "Sky" or "Under"
    CustomName = "stand",               -- only used inside the stand's own messages
    Hidescreen = false,
    SummonPoses = false,                -- "Pose1", "Pose2", "Pose3" or false
    LowGraphics = false,
    CustomPrefix = "!",
    CustomSummon = "S",                 -- the text that summons the stand (typed into the bar)
    GunPrediction = 0,                  -- seconds added to your ping when the stand aims a gun
    AutoPrediction = true,              -- true: attack prediction = ping + AttackAutoPrediction; false: AttackPrediction
    AttackDistance = 75,                -- not read by this build of the bot
    AutoSaveLocation = false,           -- "DA_FURNITURE", "Downhill_Rooftop", "Uphill_Rooftop" or false
    AttackPrediction = 0,               -- seconds, used when AutoPrediction is false
    AttackAutoPrediction = 0,           -- seconds added to your ping when AutoPrediction is true
    StandLeaveServerAfterOwnerLeft = false,
    AntiMod = false,                    -- not read by this build of the bot
    AuraRange = 30,
    Sounds = false,
    CustomSong = false,                 -- a sound id, needed by the song command
    SummonMusic = false,
    SummonMusicID = false,
    HideBoombox = false,                -- not read by this build of the bot
}

-- Executor helpers, read once.
local cloneRef = cloneref or function(instance)
    return instance
end
local getHui = gethui
local genv = (getgenv and getgenv()) or _G

-- Replace a previous copy of the loader on this client.
if type(genv.__DAHOOD_LOADER) == "function" then
    pcall(genv.__DAHOOD_LOADER)
    genv.__DAHOOD_LOADER = nil
end

local function service(name: string)
    return cloneRef(game:GetService(name))
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = service("Players")
local HttpService = service("HttpService")
local StarterGui = service("StarterGui")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task.wait()
    LocalPlayer = Players.LocalPlayer
end

-- Where the files live and how long they count as fresh (seconds).
local BUS_DIR = "dahood_bus"
local CLAIM_FILE = BUS_DIR .. "/loader_owner.json"
local LAUNCH_FILE = BUS_DIR .. "/loader_launch.json"
local CLAIM_FRESH = 4
local LAUNCH_FRESH = 60

-- Script URLs. They are read when a bot is launched and never come from the bus.
local function scriptUrl(kind: string): string
    if kind == "sniper" then
        return genv.DahoodSniperUrl or (REPO .. "sniper-bot.lua")
    elseif kind == "stand" then
        return genv.DahoodStandUrl or (REPO .. "stand-bot.lua")
    end
    return genv.DahoodBarUrl or (REPO .. "command-bar.lua")
end

local function notify(text: string, failed: boolean?)
    if failed then
        warn("[Dahood loader] " .. text)
    else
        print("[Dahood loader] " .. text)
    end
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "Dahood loader",
            Text = text,
            Duration = 8,
        })
    end)
end

-- Files ---------------------------------------------------------------------

local function filesReady(): boolean
    return type(readfile) == "function"
        and type(writefile) == "function"
        and type(isfile) == "function"
        and type(delfile) == "function"
        and type(isfolder) == "function"
        and type(makefolder) == "function"
end

local function ensureBus()
    local okFolder, exists = pcall(isfolder, BUS_DIR)
    if okFolder and not exists then
        pcall(makefolder, BUS_DIR)
    end
end

-- A missing, empty or half-written file reads as nil and is picked up on the next poll.
local function readJson(path: string)
    local okFile, exists = pcall(isfile, path)
    if not okFile or not exists then
        return nil
    end

    local okRead, raw = pcall(readfile, path)
    if not okRead or type(raw) ~= "string" or raw == "" then
        return nil
    end

    local okJson, data = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if okJson and type(data) == "table" then
        return data
    end
    return nil
end

local function writeJson(path: string, data): boolean
    ensureBus()
    local okEncode, raw = pcall(function()
        return HttpService:JSONEncode(data)
    end)
    if not okEncode then
        return false
    end
    return (pcall(writefile, path, raw))
end

local function removeFile(path: string)
    pcall(function()
        if isfile(path) then
            delfile(path)
        end
    end)
end

-- Helpers -------------------------------------------------------------------

local function copyValue(value)
    if type(value) ~= "table" then
        return value
    end
    local out = {}
    for key, item in pairs(value) do
        out[key] = copyValue(item)
    end
    return out
end

-- Defaults first, then the keys of the user's override on top. Always a fresh table, because a
-- bot may change the table it is given.
local function mergedConfig(defaults, override)
    local out = copyValue(defaults)
    if type(override) == "table" then
        for key, item in pairs(override) do
            out[key] = copyValue(item)
        end
    end
    return out
end

local function userConfig(field: string)
    local all = genv.DahoodConfig
    if type(all) == "table" then
        return all[field]
    end
    return nil
end

local function findPlayer(name: string)
    local wanted = string.lower(name)
    for _, player in ipairs(Players:GetPlayers()) do
        if string.lower(player.Name) == wanted then
            return player
        end
    end
    return nil
end

local function randomName(): string
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
    local out = {}
    for index = 1, 12 do
        local pick = math.random(1, #chars)
        out[index] = string.sub(chars, pick, pick)
    end
    return table.concat(out)
end

local function newId(): string
    local ok, ms = pcall(function()
        return DateTime.now().UnixTimestampMillis
    end)
    if not ok or type(ms) ~= "number" then
        ms = os.time() * 1000
    end
    return string.format("%d", ms)
end

-- Session identity of this loader instance, told apart from other clients' claims.
local sid: string
do
    local ok, guid = pcall(function()
        return HttpService:GenerateGUID(false)
    end)
    sid = (ok and type(guid) == "string" and guid) or (randomName() .. tostring(os.time()))
end

-- Loading a script ----------------------------------------------------------

-- Download, compile and run one of the repo's scripts. Every failure ends in a notification.
local function fetchAndRun(kind: string, label: string): boolean
    local url = scriptUrl(kind)
    local okGet, body = pcall(function()
        return game:HttpGet(url)
    end)
    if not okGet or type(body) ~= "string" or #body < 1000 then
        notify("Could not download the " .. label .. " (" .. tostring(okGet and "empty answer" or body) .. ").", true)
        return false
    end

    local chunk, compileError = loadstring(body, "=dahood_" .. kind)
    if not chunk then
        notify("The " .. label .. " did not compile: " .. tostring(compileError), true)
        return false
    end

    local okRun, runError = pcall(chunk)
    if not okRun then
        notify("The " .. label .. " stopped with an error: " .. tostring(runError), true)
        return false
    end
    return true
end

-- A bot counts as running when it has left its token in getgenv() and is still rewriting its status
-- file (about once a second). The token alone proves nothing: getgenv() can outlive a rejoin, and
-- then the token is left over from a bot that is gone.
local BOT_ALIVE = 10

local function botIsRunning(kind: string): boolean
    local tokenKey = "__DahoodBusToken_" .. kind
    if not genv[tokenKey] then
        return false
    end
    local status = readJson(BUS_DIR .. "/bot_" .. string.lower(LocalPlayer.Name) .. "_" .. kind .. ".json")
    if status and status.v == 1 and type(status.t) == "number" and math.abs(os.time() - status.t) <= BOT_ALIVE then
        return true
    end
    genv[tokenKey] = nil
    return false
end

-- Alt side: hand the bot what it reads from its loader, then run it.
local function runBot(kind: string, ownerName: string)
    local other = if kind == "sniper" then "stand" else "sniper"
    if botIsRunning(other) then
        notify("The " .. other .. " is already running on this account. Rejoin to load the " .. kind .. ".", true)
        return
    end
    if botIsRunning(kind) then
        notify("The " .. kind .. " is already running on this account. Rejoin to load it again.", true)
        return
    end

    genv._ = GATE
    genv.Owner = ownerName
    local whitelist = userConfig("Whitelist")
    genv.Whitelist = copyValue(type(whitelist) == "table" and whitelist or DEFAULT_WHITELIST)
    if kind == "sniper" then
        genv.Configuration = mergedConfig(DEFAULT_SNIPER, userConfig("Sniper"))
    else
        genv._C = mergedConfig(DEFAULT_STAND, userConfig("Stand"))
    end

    notify("Loading the " .. kind .. " for " .. ownerName .. ".")
    fetchAndRun(kind, kind)
end

-- Main side: the bar reads everything it needs from the player name.
local function runBar()
    fetchAndRun("bar", "command bar")
end

-- Launch records ------------------------------------------------------------

-- Decide what an alt does with the content of loader_launch.json.
-- Returns "accept", "wait" (valid, but its owner is not in this server) or nil (ignore).
local function judgeLaunch(record, now: number)
    if type(record) ~= "table" or record.v ~= 1 then
        return nil
    end
    if type(record.id) ~= "string" or #record.id > 16 or not string.match(record.id, "^%d+$") then
        return nil
    end
    local idNumber = tonumber(record.id)
    if not idNumber or idNumber <= (tonumber(genv.__DahoodLoaderLastId) or 0) then
        return nil
    end
    if type(record.ts) ~= "number" or now - record.ts > LAUNCH_FRESH or record.ts - now > 5 then
        return nil
    end
    if record.kind ~= "sniper" and record.kind ~= "stand" then
        return nil
    end
    if type(record.owner) ~= "string" or not string.match(record.owner, "^[%w_]+$")
        or #record.owner < 3 or #record.owner > 20 then
        return nil
    end
    if string.lower(record.owner) == string.lower(LocalPlayer.Name) then
        return nil
    end
    if not findPlayer(record.owner) then
        return "wait"
    end
    return "accept"
end

local function claimIsFresh(claim, now: number): boolean
    return type(claim) == "table"
        and claim.v == 1
        and type(claim.name) == "string"
        and type(claim.sid) == "string"
        and type(claim.t) == "number"
        and now - claim.t <= CLAIM_FRESH
        and claim.t - now <= 5
end

-- The window -----------------------------------------------------------------

local TEXT = Color3.fromRGB(235, 235, 240)
local GRAY = Color3.fromRGB(150, 150, 156)
local FILL = Color3.fromRGB(20, 20, 22)
local BUTTON = Color3.fromRGB(38, 38, 44)
local LINE = Color3.fromRGB(60, 60, 66)

local function guiParent(): Instance
    if getHui then
        local ok, result = pcall(getHui)
        if ok and typeof(result) == "Instance" then
            return result
        end
    end

    local okCore, coreGui = pcall(service, "CoreGui")
    if okCore and coreGui then
        local probe = Instance.new("Folder")
        local canUse = pcall(function()
            probe.Parent = coreGui
        end)
        probe:Destroy()
        if canUse then
            return coreGui
        end
    end

    return LocalPlayer:WaitForChild("PlayerGui")
end

local function create(class: string, props, parent)
    local instance = Instance.new(class)
    for key, value in pairs(props) do
        instance[key] = value
    end
    instance.Parent = parent
    return instance
end

local alive = true
local launched = false
local connections = {}
local screenGui
local ui = {}
local state = {
    mode = "ask",   -- "ask": waiting, Owner available. "choose": this client is the owner.
    claimName = nil, -- name of another client that is choosing right now
    waitName = nil,  -- a valid launch whose owner is not in this server
    waitKind = nil,
}

local function releaseClaim()
    local claim = readJson(CLAIM_FILE)
    if claim and claim.sid == sid then
        removeFile(CLAIM_FILE)
    end
end

local function unload()
    if not alive then
        return
    end
    alive = false

    if state.mode == "choose" then
        releaseClaim()
    end
    for _, connection in ipairs(connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    table.clear(connections)
    if screenGui then
        pcall(function()
            screenGui:Destroy()
        end)
    end
    if genv.__DAHOOD_LOADER == unload then
        genv.__DAHOOD_LOADER = nil
    end
end

local function render()
    if not alive then
        return
    end

    local mode = state.mode
    ui.owner.Visible = mode == "ask" and state.claimName == nil
    ui.sniper.Visible = mode == "choose"
    ui.stand.Visible = mode == "choose"
    ui.back.Visible = mode == "choose"

    if mode == "choose" then
        ui.status.Text = "Pick the bot the other accounts should load."
    elseif state.claimName then
        ui.status.Text = state.claimName .. " is choosing. This account waits."
    elseif state.waitName then
        ui.status.Text = state.waitName .. " picked the " .. tostring(state.waitKind)
            .. ", but is not in this server."
    else
        ui.status.Text = "Press Owner on your main account. Every other account just waits."
    end
end

local function writeClaim(): boolean
    return writeJson(CLAIM_FILE, { v = 1, name = LocalPlayer.Name, sid = sid, t = os.time() })
end

local function becomeOwner()
    if state.mode ~= "ask" or state.claimName then
        return
    end
    if not writeClaim() then
        notify("Could not write to the dahood_bus folder.", true)
        return
    end
    state.mode = "choose"
    render()
end

local function leaveOwner()
    if state.mode ~= "choose" then
        return
    end
    releaseClaim()
    state.mode = "ask"
    state.claimName = nil
    render()
end

-- Main side: publish the choice, then load the bar here. Returns nothing, the window closes.
local function choose(kind: string)
    if state.mode ~= "choose" or launched then
        return
    end

    local id = newId()
    local record = { v = 1, id = id, ts = os.time(), owner = LocalPlayer.Name, kind = kind }
    if not writeJson(LAUNCH_FILE, record) then
        notify("Could not write the launch file.", true)
        return
    end
    local readBack = readJson(LAUNCH_FILE)
    if not readBack or readBack.id ~= id then
        notify("The launch file did not read back. Nothing was started.", true)
        return
    end

    launched = true
    genv.__DahoodLoaderLastId = id
    -- The bar reads this to show the commands of the bot that was picked.
    genv.DahoodSelectedKind = kind
    unload()

    -- The alts stop accepting it after LAUNCH_FRESH seconds; drop the file if nobody replaced it.
    task.delay(LAUNCH_FRESH + 5, function()
        local current = readJson(LAUNCH_FILE)
        if current and current.id == id then
            removeFile(LAUNCH_FILE)
        end
    end)

    task.spawn(runBar)
end

-- Alt side: a valid launch arrived.
local function accept(record)
    genv.__DahoodLoaderLastId = record.id
    local kind, ownerName = record.kind, record.owner
    unload()
    task.spawn(runBot, kind, ownerName)
end

local function step()
    local now = os.time()

    if state.mode == "ask" then
        local record = readJson(LAUNCH_FILE)
        local verdict = record and judgeLaunch(record, now)
        if verdict == "accept" then
            accept(record)
            return
        end
        if verdict == "wait" then
            state.waitName, state.waitKind = record.owner, record.kind
        else
            state.waitName, state.waitKind = nil, nil
        end

        local claim = readJson(CLAIM_FILE)
        if claimIsFresh(claim, now) and claim.sid ~= sid
            and string.lower(claim.name) ~= string.lower(LocalPlayer.Name) then
            state.claimName = claim.name
        else
            state.claimName = nil
        end
    elseif state.mode == "choose" then
        -- Keep the claim alive once a second, unless another client took it in the meantime.
        local claim = readJson(CLAIM_FILE)
        if claimIsFresh(claim, now) and claim.sid ~= sid then
            state.mode = "ask"
        elseif not (claim and claim.sid == sid and claim.t == now) then
            writeClaim()
        end
    end

    render()
end

local function buildWindow()
    screenGui = create("ScreenGui", {
        Name = randomName(),
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 1001,
    }, nil)

    local panel = create("Frame", {
        Name = "Panel",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(300, 156),
        BackgroundColor3 = FILL,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
    }, screenGui)
    create("UICorner", { CornerRadius = UDim.new(0, 8) }, panel)
    create("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = LINE }, panel)

    create("TextLabel", {
        Name = "Title",
        Text = "Dahood loader",
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextColor3 = TEXT,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(16, 12),
        Size = UDim2.fromOffset(220, 20),
    }, panel)

    ui.close = create("TextButton", {
        Name = "Close",
        Text = "x",
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = GRAY,
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(266, 10),
        Size = UDim2.fromOffset(24, 24),
    }, panel)

    ui.status = create("TextLabel", {
        Name = "Status",
        Text = "",
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor3 = GRAY,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(16, 40),
        Size = UDim2.fromOffset(268, 38),
    }, panel)

    local function button(name: string, x: number, width: number)
        local instance = create("TextButton", {
            Name = name,
            Text = name,
            Font = Enum.Font.GothamBold,
            TextSize = 14,
            TextColor3 = TEXT,
            AutoButtonColor = true,
            BackgroundColor3 = BUTTON,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(x, 86),
            Size = UDim2.fromOffset(width, 38),
        }, panel)
        create("UICorner", { CornerRadius = UDim.new(0, 6) }, instance)
        create("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = LINE }, instance)
        return instance
    end

    ui.owner = button("Owner", 16, 268)
    ui.sniper = button("Sniper", 16, 130)
    ui.stand = button("Stand", 154, 130)

    ui.back = create("TextButton", {
        Name = "Back",
        Text = "Back",
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = GRAY,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(16, 130),
        Size = UDim2.fromOffset(60, 18),
    }, panel)

    table.insert(connections, ui.close.Activated:Connect(unload))
    table.insert(connections, ui.owner.Activated:Connect(becomeOwner))
    table.insert(connections, ui.back.Activated:Connect(leaveOwner))
    table.insert(connections, ui.sniper.Activated:Connect(function()
        choose("sniper")
    end))
    table.insert(connections, ui.stand.Activated:Connect(function()
        choose("stand")
    end))

    screenGui.Parent = guiParent()
end

-- Start ----------------------------------------------------------------------

genv.__DAHOOD_LOADER = unload

if not filesReady() then
    notify("This executor has no file functions (readfile, writefile, isfile, delfile, isfolder, makefolder). The loader needs them.", true)
    genv.__DAHOOD_LOADER = nil
    return
end

ensureBus()
buildWindow()
render()

task.spawn(function()
    while alive do
        local ok, err = pcall(step)
        if not ok then
            warn("[Dahood loader] " .. tostring(err))
        end
        task.wait(0.25)
    end
end)
