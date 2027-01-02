--!nonstrict
-- Command bar for an executor. It sends what you type to your bot alts
-- without using Roblox chat.
--
-- Press ; (semicolon) to open the bar, type a command, and press Enter to
-- send it. Esc (or clicking away) closes the bar without sending.
--
--   * Autofill: while you type, the commands that fit are listed under the
--     bar. Tab completes the top one, Up/Down pick another, a click takes it.
--     After a command that takes players (for example "whitelist de") the
--     players in the server are listed with their avatar, best match first.
--     After "emote" the emotes are listed, their names in blue.
--   * help: "help" lists every command of the bots you picked in the loader
--     (sniper or stand), "help <command>" explains one command. Esc closes it.
--
-- How it reaches the bots: each command is written into a small file in the
-- executor's workspace folder (dahood_bus/cmd.json). Bot scripts running on
-- other Roblox clients on this same PC read that file. Nothing goes over the
-- network and nothing is sent through chat. Each bot also keeps a status file
-- (dahood_bus/bot_<name>_<kind>.json); the bar reads those to show how many
-- bots are online and to display their replies under the bar. The bots also
-- publish their command list (dahood_bus/cmds_<kind>.json) for the autofill.
--
-- While bots follow you (the ss command) the bar writes your real position
-- to dahood_bus/owner_pose.txt about 30 times a second, so the bots do not
-- have to wait for Roblox to replicate your character to them.
--
-- Re-executing it replaces the running copy. To remove it, run:
--   if getgenv().__CMD_BAR then getgenv().__CMD_BAR() end

local OPEN_KEY = Enum.KeyCode.Semicolon
local GLOBAL_KEY = "__CMD_BAR"
local API_KEY = "__CMD_BAR_API"

-- Bus settings. The bot side (DahoodBus in the bot scripts) must use the same
-- folder and file format.
local BUS_DIR = "dahood_bus"
local CMD_FILE = BUS_DIR .. "/cmd.json"
local POSE_FILE = BUS_DIR .. "/owner_pose.txt"
local BOT_FILE_PREFIX = "bot_"
local BOT_STALE_AFTER = 6 -- seconds without a heartbeat before a bot counts as offline
local QUEUE_SIZE = 16 -- commands kept in the file so a burst is not lost
local POLL_INTERVAL = 0.4
local CATALOG_REFRESH = 3
local TOAST_SECONDS = 6
local TOAST_LINES = 6
local POSE_INTERVAL = 1 / 30
local POSE_KEEP = 2 -- seconds a pose file stays after the last bot stopped wanting it

-- Layout.
local BAR_WIDTH = 460
local BAR_HEIGHT = 40
local BAR_TOP = 72
local GAP = 6
local MAX_ROWS = 12 -- rows in the list (pool size)
local MAX_COMMAND_ROWS = 10
local MAX_PLAYER_ROWS = 6
local HEADER_HEIGHT = 26
local COMMAND_ROW = 32
local PLAYER_ROW = 44
local EMOTE_ROW = 30
local HELP_HEIGHT = 380

-- Palette (dark, flat, one mint accent; emote names are blue).
local C = {
    panel = Color3.fromRGB(18, 18, 20),
    raised = Color3.fromRGB(23, 23, 25),
    hover = Color3.fromRGB(32, 32, 35),
    stroke = Color3.fromRGB(46, 46, 49),
    text = Color3.fromRGB(242, 242, 244),
    muted = Color3.fromRGB(150, 150, 156),
    dim = Color3.fromRGB(104, 104, 110),
    accent = Color3.fromRGB(56, 224, 186),
    blue = Color3.fromRGB(90, 170, 255),
}

-- Executor helpers, read once; each degrades if the executor lacks it.
local cloneRef = cloneref or function(instance)
    return instance
end
local getHui = gethui
local genv = (getgenv and getgenv()) or _G

-- Remove a previous copy before building a new one.
if type(genv[GLOBAL_KEY]) == "function" then
    pcall(genv[GLOBAL_KEY])
    genv[GLOBAL_KEY] = nil
end

local function service(name: string)
    return cloneRef(game:GetService(name))
end

local UserInputService = service("UserInputService")
local Players = service("Players")
local HttpService = service("HttpService")
local RunService = service("RunService")

---- Command documentation ------------------------------------------------------
-- { name (lower case, no "!"), category, arguments, description, flags }
-- flags: p = takes player names, e = takes an emote, h = the help command.
-- The bots publish the names they really have; this text is what is shown for them.

local SNIPER_DOCS = {
    { "s", "Summon", "[player]", "Summon the bots behind you; they stay where they stand. With a player name they stomp that player.", "p" },
    { "ss", "Summon", "[player]", "Spread summon: the bots line up in rows behind you, follow you and do the emote all the time. With a player name they follow that player.", "p" },
    { "v", "Summon", "", "Vanish: the bots hide in the void." },
    { "stop", "Summon", "", "Stops what the bots are doing: attack, aura, following, emote." },
    { "re", "Summon", "", "Reset the bots' characters." },
    { "exit", "Summon", "", "The bots leave the script." },
    { "rj", "Summon", "", "The bots rejoin the server (owner only)." },
    { "leave", "Summon", "", "The bots leave the game (owner only)." },

    { "emote", "Emotes", "[name | id | default | off]", "Pick the emote the bots stay on, with ss or without. A name from the list, the id of any catalog emote, default, or off. Without a name it lists the choices.", "e" },
    { "floss", "Emotes", "", "Loop the floss animation." },
    { "inv", "Emotes", "", "Loop the inv animation." },
    { "haunt", "Emotes", "", "Loop the haunt animation." },
    { "float", "Emotes", "", "Loop the float animation." },
    { "coin", "Emotes", "", "Loop the coin animation." },
    { "zen", "Emotes", "", "Loop the zen animation." },
    { "lay", "Emotes", "", "Loop the lay animation." },
    { "beat", "Emotes", "", "Loop the beat animation." },
    { "griddy", "Emotes", "", "Loop the griddy animation." },
    { "custom", "Emotes", "", "Loop the custom animation from the loader settings." },
    { "stopanim", "Emotes", "", "Stop the looping animation and the emote." },

    { "k", "Attack", "<player>", "Knock the player out.", "p" },
    { "b", "Attack", "<player>", "Knock the player out and bring them to you.", "p" },
    { "a", "Attack", "<player>", "Auto kill: knock out and stomp the player again and again.", "p" },
    { "l", "Attack", "<player>", "Loop kill: knock, hide in the void while they are down, come back when they get up and repeat.", "p" },
    { "ls", "Attack", "<player>", "Loop kill with stomp: knock, stomp, repeat, until you give another command (summon, stop, ...).", "p" },

    { "aura", "Aura", "", "Attack everyone inside the aura range except you, the bots and the aura whitelist." },
    { "unaura", "Aura", "", "Turn the aura off." },
    { "dist", "Aura", "<studs>", "Aura range in studs." },
    { "auraw", "Aura", "[players]", "Aura whitelist: adds the players you name. Without a name it adds everyone inside the aura right now.", "p" },
    { "unauraw", "Aura", "<players>", "Take players off the aura whitelist.", "p" },
    { "unaurar", "Aura", "<players>", "Same as unauraw.", "p" },
    { "clearauraw", "Aura", "", "Empty the aura whitelist." },

    { "whitelist", "Whitelist", "<players>", "The bots never attack these players. You and the bots are always on it.", "p" },
    { "unwhitelist", "Whitelist", "<players>", "Take players off the whitelist.", "p" },
    { "clearwhitelist", "Whitelist", "", "Empty the whitelist." },
    { "clearlist", "Whitelist", "", "Empty the target list of k, b, a, l and ls." },
    { "swhitelist", "Whitelist", "", "Save the whitelist to a file." },
    { "lwhitelist", "Whitelist", "", "Load the whitelist from the file." },
    { "rwhitelist", "Whitelist", "", "Clear the whitelist and rewrite the file." },
    { "dwhitelist", "Whitelist", "", "Delete the whitelist file and clear the whitelist." },

    { "sentry", "Sentry", "", "You and the bots are guarded: whoever hurts you, a bot or a whitelisted player is knocked out." },
    { "sentrys", "Sentry", "", "Same as sentry, and the offender is stomped too." },
    { "unsentry", "Sentry", "", "Turn the sentry off." },

    { "agun", "Guns", "<gun names>", "Add guns the bots buy and use. Names can be shortened, separate them with commas." },
    { "ag", "Guns", "<gun names>", "Same as agun." },
    { "g", "Guns", "<gun names>", "Same as agun." },
    { "rgun", "Guns", "<gun names | all>", "Remove guns from the list." },
    { "rg", "Guns", "<gun names | all>", "Same as rgun." },
    { "r", "Guns", "<gun names | all>", "Same as rgun." },
    { "glist", "Guns", "", "List the guns." },
    { "so", "Settings", "<number>", "Stomp height." },
    { "rso", "Settings", "<number>", "Random stomp offset." },
    { "pred", "Settings", "<number>", "Prediction." },
    { "mult", "Settings", "<number>", "Multiplier." },
    { "time", "Settings", "<seconds>", "Seconds before the bot goes to the void after a job." },

    { "bind", "Other", "", "Anti stomp on." },
    { "unbind", "Other", "", "Anti stomp off." },
    { "void", "Other", "", "Void screen on." },
    { "unvoid", "Other", "", "Void screen off." },
    { "crew", "Other", "", "Join the crew set in the loader settings." },
    { "uncrew", "Other", "", "Leave the crew." },
    { "showsc", "Other", "", "Show the bots' screen." },
    { "hidesc", "Other", "", "Hide the bots' screen." },
    { "fp", "Other", "", "Fake position on." },
    { "unfp", "Other", "", "Fake position off." },
    { "forceexclusive", "Other", "", "Does nothing (kept for old scripts)." },
    { "disableexclusive", "Other", "", "Does nothing (kept for old scripts)." },
    { "kicks", "Other", "", "Each bot tells its last disconnect: what the server said, how long the bot had been in and what it sent in the last seconds." },
}

local STAND_DOCS = {
    { "s", "Summon", "", "Summon the stand (same as summon!)." },
    { "summon", "Summon", "", "Summon the stand." },
    { "summon1", "Summon", "", "Summon variant 1." },
    { "summon2", "Summon", "", "Summon variant 2." },
    { "summon3", "Summon", "", "Summon variant 3." },
    { "killer queen", "Summon", "", "Summon this stand." },
    { "star platinum", "Summon", "", "Summon this stand." },
    { "star platinum: the world", "Summon", "", "Summon this stand." },
    { "star platinum : overheaven", "Summon", "", "Summon this stand." },
    { "star platinum, za warudo", "Summon", "", "Summon this stand." },
    { "za warudo : over heaven", "Summon", "", "Summon this stand." },
    { "c moon", "Summon", "", "Summon this stand." },
    { "d4c", "Summon", "", "Summon this stand." },
    { "king crimson", "Summon", "", "Summon this stand." },
    { "made in heaven", "Summon", "", "Summon this stand." },
    { "vanish", "Summon", "", "Vanish the stand." },
    { "desummon", "Summon", "", "Vanish the stand." },
    { "v", "Summon", "", "Vanish the stand." },
    { "exit", "Summon", "", "The bot leaves the script." },

    { "attack", "Attack", "", "Stand attacks (it needs to be in your crew)." },
    { "unattack", "Attack", "", "Stop attacking." },
    { "stab", "Attack", "", "Stab attack." },
    { "unstab", "Attack", "", "Same as unattack." },
    { "gkill", "Attack", "", "Gun kill; unattack or summon stops it." },
    { "combat", "Attack modes", "", "Default attack: combat." },
    { "knife", "Attack modes", "", "Knife attack." },
    { "pitch", "Attack modes", "", "Pitchfork attack, bigger hitbox." },
    { "sign", "Attack modes", "", "Stop sign attack, bigger hitbox." },
    { "whip", "Attack modes", "", "Whip attack, bigger hitbox." },
    { "hidden", "Attack modes", "", "Stand attacks from under the target." },
    { "default", "Attack modes", "", "Stand attacks the target from the sky." },
    { "drop", "Attack modes", "", "Drop the target." },
    { "throw", "Attack modes", "", "Throw the target." },
    { ".resolver", "Attack modes", "", "Resolver on, for players who use anti." },
    { ".noresolver", "Attack modes", "", "Resolver off." },

    { "bring", "Target", "<player>", "Bring the target.", "p" },
    { "b", "Target", "<player>", "Bring the target.", "p" },
    { "smite", "Target", "<player>", "Fling the target.", "p" },
    { "view", "Target", "<player>", "View the target.", "p" },
    { "frame", "Target", "<player>", "The stand follows the target.", "p" },
    { ".unframe", "Target", "", "The stand stops following the target." },
    { "bag", "Target", "<player>", "Bag the player.", "p" },
    { "arrest", "Target", "<player>", "Arrest the target (the stand must be a police).", "p" },
    { "knock", "Target", "<player>", "Knock the target out.", "p" },
    { "k", "Target", "<player>", "Knock the target out.", "p" },
    { "taser", "Target", "<player>", "Taser the target.", "p" },
    { "autokill", "Target", "<player>", "Loop kill the target.", "p" },
    { "akill", "Target", "<player>", "Loop kill the target.", "p" },
    { "stomp", "Target", "<player>", "Stomp the target.", "p" },
    { "st", "Target", "<player>", "Stomp the target.", "p" },
    { "annoy", "Target", "<player>", "Annoy the target.", "p" },
    { "kannoy", "Target", "<player>", "Annoy the target with a knife.", "p" },
    { "gknock", "Target", "<player>", "Knock the target out with a gun.", "p" },
    { "gk", "Target", "<player>", "Knock the target out with a gun and strafe.", "p" },
    { "gstomp", "Target", "<player>", "Stomp the target with a gun.", "p" },
    { "gs", "Target", "<player>", "Stomp the target with a gun.", "p" },
    { "gauto", "Target", "<player>", "Autokill the target with a gun.", "p" },
    { "gbring", "Target", "<player>", "Knock the target out with a gun and bring it.", "p" },
    { "rk", "Target", "<player>", "Break the target's right leg.", "p" },
    { "rk1", "Target", "<player>", "Break both of the target's legs.", "p" },
    { "rm", "Target", "<player>", "Destroy the target's body.", "p" },
    { "break", "Target", "<player>", "Break the target's lower torso.", "p" },
    { "blow", "Target", "<player>", "Only use it if the target is near you.", "p" },
    { "doggy", "Target", "<player>", "Only use it if the target is near you.", "p" },
    { "sit", "Target", "<player>", "", "p" },
    { "trail", "Target", "<player>", "", "p" },
    { "ch", "Target", "<player>", "", "p" },
    { ".god", "Target", "<player>", "", "p" },

    { "whitelist", "Whitelist", "<player>", "Add players to the whitelist.", "p" },
    { "wl", "Whitelist", "<player>", "Add players to the whitelist.", "p" },
    { "unwhitelist", "Whitelist", "<player>", "Remove players from the whitelist.", "p" },
    { "unwl", "Whitelist", "<player>", "Remove players from the whitelist.", "p" },

    { "hide", "Masks and hover", "", "The stand buys a mask and hides the display." },
    { ".surgeon", "Masks and hover", "", "Change the mask." },
    { ".paintball", "Masks and hover", "", "Change the mask." },
    { ".pumpkin", "Masks and hover", "", "Change the mask." },
    { ".hockey", "Masks and hover", "", "Change the mask." },
    { ".ninja", "Masks and hover", "", "Change the mask." },
    { ".riot", "Masks and hover", "", "Change the mask." },
    { ".hover", "Masks and hover", "", "Change the hover animation." },
    { ".flyv1", "Masks and hover", "", "Change the hover animation." },
    { ".flyv2", "Masks and hover", "", "Change the hover animation." },
    { ".glide", "Masks and hover", "", "Change the hover animation." },
    { ".heaven", "Masks and hover", "", "Change the hover animation." },

    { "tp", "Teleport", "<place>", "Teleport the owner (to, goto work too)." },
    { "to", "Teleport", "<place>", "Teleport the owner." },
    { "goto", "Teleport", "<place>", "Teleport the owner. Places: bank, roof, club, casino, ufo, mil, school, shop1, shop2, rev, db, pool, armor, subway, subway1, sewer, wheel, safe1 to safe5, basketball, boxing, bull." },

    { ".rifle", "Guns", "", "The stand uses the rifle." },
    { ".lmg", "Guns", "", "The stand uses the lmg." },
    { ".aug", "Guns", "", "The stand uses the aug." },
    { "autodrop", "DHC", "", "Drop cash." },
    { "unautodrop", "DHC", "", "Stop dropping cash." },
    { "wallet", "DHC", "", "Equip the wallet." },
    { "unwallet", "DHC", "", "Unequip the wallet." },
    { "caura", "DHC", "", "Cash aura on." },
    { "uncaura", "DHC", "", "Cash aura off." },
    { "dcash", "DHC", "", "The stand drops 15k, or the most DHC possible." },

    { "left", "Stand positions", "<player>", "Stand position: left.", "p" },
    { "right", "Stand positions", "<player>", "Stand position: right.", "p" },
    { "back", "Stand positions", "<player>", "Stand position: back.", "p" },
    { "under", "Stand positions", "<player>", "Stand position: under.", "p" },
    { "upright", "Stand positions", "<player>", "Stand position: up right.", "p" },
    { "upleft", "Stand positions", "<player>", "Stand position: up left.", "p" },
    { "mid", "Stand positions", "<player>", "Stand position: middle.", "p" },
    { "upmid", "Stand positions", "<player>", "Stand position: up middle.", "p" },

    { "ac", "Other", "", "Autocall: if you equip a phone the stand calls you." },
    { "rejoin", "Other", "", "Rejoin." },
    { "rj", "Other", "", "Rejoin." },
    { "leave", "Other", "", "Leave." },
    { ".autosave", "Other", "", "Saves you when you are knocked." },
    { ".unautosave", "Other", "", "Autosave off." },
    { "re", "Other", "", "Reset the stand." },
    { "heal", "Other", "", "The stand heals." },
    { "song", "Other", "", "Play the custom song from the settings." },
    { "stopaudio", "Other", "", "Stop the music." },
    { "stop", "Other", "", "Pause the stand." },
    { "crew", "Other", "", "Join the crew." },
    { "uncrew", "Other", "", "Leave the crew." },
    { "boxing", "Other", "", "Box farm." },
    { "unblock", "Other", "", "Break the weld." },
    { "pose1", "Other", "", "Pose 1." },
    { "pose2", "Other", "", "Pose 2." },
    { "pose3", "Other", "", "Pose 3." },
    { "police", "Other", "", "Show the join." },
    { "autoweight", "Other", "", "Autoweight." },
    { "lettuce", "Other", "", "Lettuce on." },
    { "lowgfx", "Other", "", "Low graphics." },
    { "unjail", "Other", "", "Unjail the stand." },
    { "barrage", "Other", "", "Barrage." },
    { "muda", "Other", "", "Muda." },
    { "ora", "Other", "", "Ora." },
    { "vhc", "Other", "", "Spawn a vehicle." },
    { "showsc", "Other", "", "Show the game screen." },
    { "hidesc", "Other", "", "Hide the game screen (3D rendering off)." },
    { "cl", "Other", "", "Open the developer console." },
    { "ucl", "Other", "", "Close the developer console." },
    { "refresh", "Other", "", "" },
    { "code", "Other", "", "Redeem the promo codes of the script's list (it takes a while)." },
    { "say", "Other", "<text>", "Say the text in chat." },
    { "bind", "Other", "", "AntiStomp on." },
    { "unbind", "Other", "", "AntiStomp off." },
    { "mimic", "Other", "", "" },
    { "unmimic", "Other", "", "" },
    { "automask", "Masks and hover", "", "Automask on." },
    { "unautomask", "Masks and hover", "", "Automask off." },
    { ".skull", "Masks and hover", "", "Change the mask." },
    { "light", "Attack modes", "", "Attack type: light." },
    { "heavy", "Attack modes", "", "Attack type: heavy." },
    { ".multi", "Guns", "", "Gun mode: aug and rifle." },
    { "sentry", "Other", "", "Sentry on (the stand's own sentry)." },
    { "unsentry", "Other", "", "Sentry off." },
    { ".classic", "Other", "", "Smoothing off." },
    { "classic", "Other", "", "Smoothing off." },
    { ".smooth", "Other", "", "Smoothing on." },
    { "smooth", "Other", "", "Smoothing on." },
    { ".walk", "Other", "", "Pause the stand and walk." },
    { ".aura", "Attack", "", "Aura on, the stand follows you." },
    { ".t", "Other", "", "Say the current target in chat." },
    { ".laststomp", "Other", "", "Toggle last stomp." },
    { ".bull", "Other", "", "" },
    { ".seat", "Other", "", "" },
    { ".unsit", "Other", "", "" },
    { ".revange", "Other", "", "" },
    { ".stompn", "Other", "", "" },
    { "/restore", "Other", "", "" },
    { "/destroy", "Other", "", "" },
}

local DOCS = { sniper = SNIPER_DOCS, stand = STAND_DOCS }

-- Order of the groups in the help; groups not named here come before Other and Help.
local CATEGORY_ORDER = {
    "Summon", "Emotes", "Attack", "Aura", "Whitelist", "Sentry", "Guns", "Settings", "Attack modes", "Target",
    "Masks and hover", "Teleport", "DHC", "Stand positions",
}

-- The commands that show first when little is typed.
local PRIORITY = {
    s = 1, ss = 2, v = 3, l = 4, ls = 5, k = 6, a = 7, b = 8, sentry = 9, sentrys = 10,
    aura = 11, emote = 12, help = 13, stop = 14, exit = 15,
}
local QUICK = { "s", "ss", "v", "l", "ls", "k", "a", "sentry", "emote", "help" }

local HELP_DOC = { "help", "Help", "[command | sniper | stand]", "List the commands of the bots you picked, or explain one command. It is not sent to the bots.", "h" }

---- Small helpers ----------------------------------------------------------------

local function trim(text: string): string
    return (string.match(text, "^%s*(.-)%s*$"))
end

local function hex(color: Color3): string
    return string.format("#%02X%02X%02X", math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5))
end

local function escapeRich(text: string): string
    text = string.gsub(text, "&", "&amp;")
    text = string.gsub(text, "<", "&lt;")
    text = string.gsub(text, ">", "&gt;")
    return text
end

local function colored(text: string, color: Color3): string
    return '<font color="' .. hex(color) .. '">' .. escapeRich(text) .. "</font>"
end

-- Bots put the name of an emote in braces; the bar shows it in blue.
local function replyRich(text: string): string
    local escaped = escapeRich(text)
    local result = string.gsub(escaped, "{([^{}]*)}", '<font color="' .. hex(C.blue) .. '">%1</font>')
    return result
end

local function make(className: string, properties, parent)
    local instance = Instance.new(className)
    for key, value in properties do
        instance[key] = value
    end
    instance.Parent = parent
    return instance
end

-- Where to parent the ScreenGui: the executor's hidden container, then CoreGui,
-- then the local PlayerGui.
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

    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- A random name so the GUI is not trivially found by name.
local function randomName(): string
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
    local out = {}
    for index = 1, 12 do
        local pick = math.random(1, #chars)
        out[index] = string.sub(chars, pick, pick)
    end
    return table.concat(out)
end

---- GUI --------------------------------------------------------------------------

local screenGui = make("ScreenGui", {
    Name = randomName(),
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 1000,
}, nil)
screenGui.Parent = guiParent()

-- The bar itself (hidden until the key is pressed).
local holder = make("Frame", {
    Name = "Bar",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, BAR_TOP),
    Size = UDim2.fromOffset(BAR_WIDTH, BAR_HEIGHT),
    BackgroundColor3 = C.panel,
    BackgroundTransparency = 0.02,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 2,
}, screenGui)
make("UICorner", { CornerRadius = UDim.new(0, 12) }, holder)
make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = C.stroke, Thickness = 1 }, holder)

make("Frame", {
    Name = "Accent",
    Position = UDim2.fromOffset(12, (BAR_HEIGHT - 16) / 2),
    Size = UDim2.fromOffset(3, 16),
    BackgroundColor3 = C.accent,
    BorderSizePixel = 0,
    ZIndex = 3,
}, holder)

local ghostLabel = make("TextLabel", {
    Name = "Ghost",
    Text = "",
    RichText = true,
    Font = Enum.Font.GothamMedium,
    TextSize = 14,
    TextColor3 = C.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(26, 0),
    Size = UDim2.new(1, -118, 1, 0),
    ZIndex = 3,
}, holder)

local textBox = make("TextBox", {
    Name = "Input",
    Text = "",
    PlaceholderText = "command for the bots, Enter to send",
    Font = Enum.Font.GothamMedium,
    TextSize = 14,
    TextColor3 = C.text,
    PlaceholderColor3 = C.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(26, 0),
    Size = UDim2.new(1, -118, 1, 0),
    ZIndex = 4,
}, holder)

local badgeLabel = make("TextLabel", {
    Name = "Badge",
    Text = "",
    RichText = true,
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    TextColor3 = C.muted,
    TextXAlignment = Enum.TextXAlignment.Right,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.new(1, -96, 0, 0),
    Size = UDim2.new(0, 84, 1, 0),
    ZIndex = 3,
}, holder)

-- The list under the bar: commands, players or emotes that fit what was typed.
local dropdown = make("Frame", {
    Name = "Dropdown",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, BAR_TOP + BAR_HEIGHT + GAP),
    Size = UDim2.fromOffset(BAR_WIDTH, 100),
    BackgroundColor3 = C.panel,
    BackgroundTransparency = 0.02,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 2,
}, screenGui)
make("UICorner", { CornerRadius = UDim.new(0, 12) }, dropdown)
make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = C.stroke, Thickness = 1 }, dropdown)

local headerLabel = make("TextLabel", {
    Name = "Header",
    Text = "",
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = C.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(14, 0),
    Size = UDim2.new(0.5, -14, 0, HEADER_HEIGHT),
    ZIndex = 3,
}, dropdown)

make("TextLabel", {
    Name = "Hint",
    Text = "Tab complete  -  Up/Down select",
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextColor3 = C.dim,
    TextXAlignment = Enum.TextXAlignment.Right,
    BackgroundTransparency = 1,
    Position = UDim2.new(0.5, 0, 0, 0),
    Size = UDim2.new(0.5, -14, 0, HEADER_HEIGHT),
    ZIndex = 3,
}, dropdown)

-- Rows are created once and reused.
local rowPool = {}

for index = 1, MAX_ROWS do
    local frame = make("Frame", {
        Name = "Row" .. index,
        Position = UDim2.fromOffset(6, HEADER_HEIGHT),
        Size = UDim2.new(1, -12, 0, COMMAND_ROW),
        BackgroundColor3 = C.hover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 3,
    }, dropdown)
    make("UICorner", { CornerRadius = UDim.new(0, 8) }, frame)

    local marker = make("Frame", {
        Name = "Marker",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(2, 16),
        BackgroundColor3 = C.accent,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 4,
    }, frame)

    local initial = make("TextLabel", {
        Name = "Initial",
        Text = "",
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = C.muted,
        BackgroundColor3 = C.raised,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 7),
        Size = UDim2.fromOffset(30, 30),
        Visible = false,
        ZIndex = 4,
    }, frame)
    make("UICorner", { CornerRadius = UDim.new(1, 0) }, initial)

    local avatar = make("ImageLabel", {
        Name = "Avatar",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 7),
        Size = UDim2.fromOffset(30, 30),
        Visible = false,
        ZIndex = 5,
    }, frame)
    make("UICorner", { CornerRadius = UDim.new(1, 0) }, avatar)

    local title = make("TextLabel", {
        Name = "Title",
        Text = "",
        RichText = true,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.fromOffset(120, COMMAND_ROW),
        ZIndex = 4,
    }, frame)

    local detail = make("TextLabel", {
        Name = "Detail",
        Text = "",
        RichText = true,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(140, 0),
        Size = UDim2.new(1, -150, 1, 0),
        ZIndex = 4,
    }, frame)

    local side = make("TextLabel", {
        Name = "Side",
        Text = "",
        RichText = true,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = C.dim,
        TextXAlignment = Enum.TextXAlignment.Right,
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -110, 0, 0),
        Size = UDim2.new(0, 100, 1, 0),
        Visible = false,
        ZIndex = 4,
    }, frame)

    local button = make("TextButton", {
        Name = "Click",
        Text = "",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 6,
    }, frame)

    rowPool[index] = {
        frame = frame, marker = marker, initial = initial, avatar = avatar,
        title = title, detail = detail, side = side, button = button,
    }
end

-- Status lines under the bar: what was sent and what the bots answered.
local toastLabel = make("TextLabel", {
    Name = "Toast",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, BAR_TOP + BAR_HEIGHT + GAP),
    Size = UDim2.fromOffset(BAR_WIDTH, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    Text = "",
    RichText = true,
    Font = Enum.Font.Gotham,
    TextSize = 13,
    TextColor3 = C.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true,
    BackgroundColor3 = C.panel,
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 2,
}, screenGui)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, toastLabel)
make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = C.stroke, Thickness = 1 }, toastLabel)
make("UIPadding", {
    PaddingLeft = UDim.new(0, 12),
    PaddingRight = UDim.new(0, 12),
    PaddingTop = UDim.new(0, 8),
    PaddingBottom = UDim.new(0, 8),
}, toastLabel)

-- The help panel (built when it is asked for).
local helpFrame = make("Frame", {
    Name = "Help",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, BAR_TOP + BAR_HEIGHT + GAP),
    Size = UDim2.fromOffset(BAR_WIDTH, HELP_HEIGHT),
    BackgroundColor3 = C.panel,
    BackgroundTransparency = 0.02,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 8,
}, screenGui)
make("UICorner", { CornerRadius = UDim.new(0, 12) }, helpFrame)
make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = C.stroke, Thickness = 1 }, helpFrame)

local helpTitle = make("TextLabel", {
    Name = "Title",
    Text = "",
    RichText = true,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextColor3 = C.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(14, 0),
    Size = UDim2.new(1, -90, 0, 34),
    ZIndex = 9,
}, helpFrame)

local helpClose = make("TextButton", {
    Name = "Close",
    Text = "Esc",
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = C.muted,
    AutoButtonColor = false,
    BackgroundColor3 = C.raised,
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -10, 0, 7),
    Size = UDim2.fromOffset(44, 20),
    ZIndex = 9,
}, helpFrame)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, helpClose)

local helpScroll = make("ScrollingFrame", {
    Name = "Scroll",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(6, 34),
    Size = UDim2.new(1, -12, 1, -40),
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.stroke,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ZIndex = 9,
}, helpFrame)
make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, helpScroll)
make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, helpScroll)

-- Connection bookkeeping so unload leaves nothing behind.
local connections = {}
local function track(connection)
    table.insert(connections, connection)
    return connection
end

local alive = true
local isOpen = false
local stripOpenKey = false

---- Bus (file based, no chat) ------------------------------------------------------

local function busReady(): boolean
    return type(writefile) == "function"
        and type(readfile) == "function"
        and type(isfile) == "function"
        and type(isfolder) == "function"
        and type(makefolder) == "function"
        and type(listfiles) == "function"
end

local ownerKey = string.lower(Players.LocalPlayer.Name)
local queue = {}
local lastId = 0

-- Status files written by the bots, parsed. Half-written files are skipped and
-- picked up on the next poll.
local function readBots()
    local bots = {}
    if not busReady() or not isfolder(BUS_DIR) then
        return bots
    end

    local okList, files = pcall(listfiles, BUS_DIR)
    if not okList or type(files) ~= "table" then
        return bots
    end

    for _, path in files do
        local leaf = string.match(path, "([^/\\]+)$")
        if leaf and string.sub(leaf, 1, #BOT_FILE_PREFIX) == BOT_FILE_PREFIX and string.sub(leaf, -5) == ".json" then
            local okRead, raw = pcall(readfile, path)
            if okRead then
                local okJson, data = pcall(function()
                    return HttpService:JSONDecode(raw)
                end)
                if okJson and type(data) == "table" and type(data.bot) == "string" and data.owner == ownerKey then
                    table.insert(bots, data)
                end
            end
        end
    end

    return bots
end

local function isOnline(bot): boolean
    return math.abs(os.time() - (tonumber(bot.t) or 0)) <= BOT_STALE_AFTER
end

-- What the last poll saw: online bots, their names, whether one wants the pose file.
local botsOnline = 0
local botNames = {}
local onlineKinds = {}
local poseWanted = false

local function scanBots()
    local count = 0
    local names = {}
    local kinds = {}
    local wantsPose = false

    for _, bot in readBots() do
        if isOnline(bot) then
            count += 1
            names[string.lower(bot.bot)] = true
            if type(bot.kind) == "string" then
                kinds[bot.kind] = (kinds[bot.kind] or 0) + 1
            end
            if type(bot.f) == "table" and bot.f.pose == true then
                wantsPose = true
            end
        end
    end

    botsOnline = count
    botNames = names
    onlineKinds = kinds
    poseWanted = wantsPose
end

-- The kind of bots the help and the autofill are about: the one picked in the loader, else the kind that is online.
local function selectedKind(): string
    local picked = genv.DahoodSelectedKind
    if picked == "sniper" or picked == "stand" then
        return picked
    end

    if (onlineKinds.sniper or 0) == 0 and (onlineKinds.stand or 0) > 0 then
        return "stand"
    end

    return "sniper"
end

---- Owner position (pose file) ------------------------------------------------------
-- One line: <owner lower case>|<unix milliseconds>|x|y|z|lookX|lookZ|E   (the bots read the same format)

local function writePose()
    if not busReady() then
        return
    end

    local character = Players.LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end

    local position = root.Position
    local look = root.CFrame.LookVector

    pcall(function()
        if not isfolder(BUS_DIR) then
            makefolder(BUS_DIR)
        end

        writefile(POSE_FILE, string.format(
            "%s|%.0f|%.3f|%.3f|%.3f|%.3f|%.3f|E",
            ownerKey,
            DateTime.now().UnixTimestampMillis,
            position.X, position.Y, position.Z,
            look.X, look.Z
        ))
    end)
end

local lastPoseWrite = 0
local poseFileWritten = false

track(RunService.Heartbeat:Connect(function()
    if not alive then
        return
    end

    if poseWanted then
        local now = os.clock()
        if now - lastPoseWrite >= POSE_INTERVAL then
            lastPoseWrite = now
            poseFileWritten = true
            writePose()
        end
    elseif poseFileWritten and os.clock() - lastPoseWrite > POSE_KEEP then
        -- Nobody follows any more: the file goes, so no bot reads an old position.
        poseFileWritten = false
        pcall(function()
            if isfile(POSE_FILE) then
                delfile(POSE_FILE)
            end
        end)
    end
end))

---- Command catalog and suggestions ---------------------------------------------------

local docsCache = {}

local function docsFor(kind: string)
    local built = docsCache[kind]
    if built then
        return built
    end

    local list = {}
    local byLower = {}
    for _, row in (DOCS[kind] or {}) do
        local entry = {
            name = row[1],
            lower = string.lower(row[1]),
            cat = row[2],
            args = row[3] or "",
            desc = row[4] or "",
            flags = row[5] or "",
        }
        table.insert(list, entry)
        byLower[entry.lower] = entry
    end

    built = { list = list, byLower = byLower }
    docsCache[kind] = built
    return built
end

-- cmds_<kind>.json, written by the bots: { cmds = { { n, k, p } }, emotes = { { n, id, k } } }.
local catalogs = {}

local function loadCatalog(kind: string)
    local cached = catalogs[kind]
    if cached and os.clock() - cached.at < CATALOG_REFRESH then
        return cached
    end

    local result = { at = os.clock(), cmds = {}, emotes = {}, present = false }

    if busReady() then
        local path = BUS_DIR .. "/cmds_" .. kind .. ".json"
        local okFile, exists = pcall(isfile, path)
        if okFile and exists then
            local okRead, raw = pcall(readfile, path)
            if okRead then
                local okJson, data = pcall(function()
                    return HttpService:JSONDecode(raw)
                end)
                if okJson and type(data) == "table" then
                    if type(data.cmds) == "table" then
                        result.cmds = data.cmds
                    end
                    if type(data.emotes) == "table" then
                        result.emotes = data.emotes
                    end
                    result.present = true
                end
            end
        end
    end

    catalogs[kind] = result
    return result
end

-- The commands of a kind as the autofill and help use them: what the bots published, with the texts above.
local mergedCache = {}

local function commandsFor(kind: string)
    local catalog = loadCatalog(kind)
    local cached = mergedCache[kind]
    if cached and cached.source == catalog then
        return cached
    end

    local docs = docsFor(kind)
    local list = {}
    local seen = {}

    local function add(name: string, doc)
        local lower = string.lower(name)
        local entry = seen[lower]

        if not entry then
            entry = {
                name = name,
                lower = lower,
                cat = doc and doc.cat or "Other",
                args = doc and doc.args or "",
                desc = doc and doc.desc or "",
                flags = doc and doc.flags or "",
                takesPlayer = false,
                takesArgs = false,
            }
            seen[lower] = entry
            table.insert(list, entry)
        end

        if doc and string.find(doc.flags, "p", 1, true) then
            entry.takesPlayer = true
        end
        if doc and string.find(doc.flags, "e", 1, true) then
            entry.takesArgs = true
        end
        if doc and doc.args ~= "" then
            entry.takesArgs = true
        end

        return entry
    end

    if catalog.present then
        -- What the bot really has, by lower case name.
        local published = {}
        local publishedOrder = {}

        for _, item in catalog.cmds do
            if type(item) == "table" and type(item.n) == "string" then
                local shown = string.lower((string.gsub(item.n, "!+$", "")))
                local info = published[shown]
                if not info then
                    info = { takesPlayer = false, takesArgs = false }
                    published[shown] = info
                    table.insert(publishedOrder, shown)
                end
                if item.p then
                    info.takesPlayer = true
                end
                if item.k == "args" or item.k == "target" then
                    info.takesArgs = true
                end
            end
        end

        -- The documented ones first, in the order of the texts, then whatever the bot has beyond them.
        for _, doc in docs.list do
            local info = published[doc.lower]
            if info then
                local entry = add(doc.name, doc)
                entry.takesPlayer = entry.takesPlayer or info.takesPlayer
                entry.takesArgs = entry.takesArgs or info.takesArgs
            end
        end
        for _, name in publishedOrder do
            if not seen[name] then
                local entry = add(name, nil)
                entry.takesPlayer = published[name].takesPlayer
                entry.takesArgs = published[name].takesArgs
            end
        end
    else
        for _, doc in docs.list do
            add(doc.name, doc)
        end
    end

    local helpEntry = add("help", {
        cat = HELP_DOC[2], args = HELP_DOC[3], desc = HELP_DOC[4], flags = HELP_DOC[5],
    })
    helpEntry.takesArgs = true

    cached = { source = catalog, list = list, byLower = seen, emotes = catalog.emotes }
    mergedCache[kind] = cached
    return cached
end

-- True when the letters of needle appear in haystack in that order (dth finds death).
local function isSubsequence(needle: string, haystack: string): boolean
    local position = 1
    for index = 1, #needle do
        local found = string.find(haystack, string.sub(needle, index, index), position, true)
        if not found then
            return false
        end
        position = found + 1
    end
    return true
end

-- Players that can be a target: everyone but this player and the bots. Best text match first (starts with it, then
-- contains it, then has its letters in order), and among equal matches the closest to you.
local function playerMatches(token: string)
    local wanted = string.lower(token)
    local me = Players.LocalPlayer
    local myRoot = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
    local found = {}

    for _, player in Players:GetPlayers() do
        local name = string.lower(player.Name)
        if player ~= me and not botNames[name] then
            local display = string.lower(player.DisplayName)
            local rank
            local matched = 0

            if wanted == "" then
                rank = 1
            elseif string.sub(name, 1, #wanted) == wanted then
                rank, matched = 1, #wanted
            elseif string.sub(display, 1, #wanted) == wanted then
                rank, matched = 1, 0
            elseif string.find(name, wanted, 1, true) or string.find(display, wanted, 1, true) then
                rank = 2
            elseif isSubsequence(wanted, name) or isSubsequence(wanted, display) then
                rank = 3
            end

            if rank then
                local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                local distance = (myRoot and root) and (myRoot.Position - root.Position).Magnitude or math.huge
                table.insert(found, { player = player, rank = rank, distance = distance, matched = matched })
            end
        end
    end

    table.sort(found, function(a, b)
        if a.rank ~= b.rank then
            return a.rank < b.rank
        end
        if a.distance ~= b.distance then
            return a.distance < b.distance
        end
        return string.lower(a.player.Name) < string.lower(b.player.Name)
    end)

    return found
end

-- State of the list under the bar.
local suggestions: { any } = {}
local selected = 0
local navigated = false -- the person moved with the arrow keys, so Enter takes the marked entry
local headerText = ""

local function splitInput(text: string)
    local left = string.match(text, "^%s*(.*)$")
    local word, rest = string.match(left, "^(%S*)(.*)$")
    return word, rest
end

local function buildSuggestions(text: string)
    local kind = selectedKind()
    local commands = commandsFor(kind)
    local list = {}
    local word, rest = splitInput(text)
    local lowerWord = string.lower((string.gsub(word, "!+$", "")))

    if rest == "" then
        -- Still typing the command word.
        headerText = "COMMANDS"

        local matches = {}

        if lowerWord == "" then
            for _, name in QUICK do
                local entry = commands.byLower[name]
                if entry then
                    table.insert(matches, entry)
                end
            end
        else
            for _, entry in commands.list do
                if string.sub(entry.lower, 1, #lowerWord) == lowerWord then
                    table.insert(matches, entry)
                end
            end
            if #matches == 0 then
                for _, entry in commands.list do
                    if string.find(entry.lower, lowerWord, 1, true) then
                        table.insert(matches, entry)
                    end
                end
            end

            table.sort(matches, function(a, b)
                local ra = a.lower == lowerWord and 0 or (PRIORITY[a.lower] or 100)
                local rb = b.lower == lowerWord and 0 or (PRIORITY[b.lower] or 100)
                if ra ~= rb then
                    return ra < rb
                end
                return a.lower < b.lower
            end)
        end

        for index = 1, math.min(#matches, MAX_COMMAND_ROWS) do
            local entry = matches[index]
            local matchedLength = (string.sub(entry.lower, 1, #lowerWord) == lowerWord) and #lowerWord or 0
            local fill = entry.name .. ((entry.takesArgs or entry.takesPlayer) and " " or "")

            table.insert(list, {
                kind = "command",
                fill = fill,
                title = colored(string.sub(entry.name, 1, matchedLength), C.accent) .. colored(string.sub(entry.name, matchedLength + 1), C.text),
                detail = (entry.args ~= "" and (colored(entry.args, C.dim) .. "  ") or "") .. colored(entry.desc, C.muted),
                height = COMMAND_ROW,
            })
        end

        return list
    end

    -- The command word is done: what does the command take?
    local command = commands.byLower[lowerWord]

    if not command then
        headerText = "UNKNOWN COMMAND"
        return list
    end

    local flags = command.flags

    if string.find(flags, "e", 1, true) then
        headerText = "EMOTES"

        local token = string.lower(trim(rest))
        local entries = {}

        for _, emote in commands.emotes do
            if type(emote) == "table" and type(emote.n) == "string" then
                table.insert(entries, { name = emote.n, id = tostring(emote.id or ""), kind = emote.k == "emote" and "catalog emote" or "animation", blue = true })
            end
        end
        table.insert(entries, { name = "default", id = "", kind = "the emote from the loader settings", blue = false })
        table.insert(entries, { name = "off", id = "", kind = "stop the emote", blue = false })

        for _, entry in entries do
            local lowerName = string.lower(entry.name)
            if token == "" or string.sub(lowerName, 1, #token) == token or (entry.id ~= "" and string.sub(entry.id, 1, #token) == token) then
                if #list < MAX_ROWS then
                    local matchedLength = string.sub(lowerName, 1, #token) == token and #token or 0
                    local base = entry.blue and C.blue or C.text
                    table.insert(list, {
                        kind = "emote",
                        fill = word .. " " .. entry.name,
                        title = colored(string.sub(entry.name, 1, matchedLength), C.accent) .. colored(string.sub(entry.name, matchedLength + 1), base),
                        side = colored(entry.id ~= "" and entry.id or "", C.dim),
                        detail = colored(entry.kind, C.muted),
                        height = EMOTE_ROW,
                    })
                end
            end
        end

        if #list == 0 then
            table.insert(list, {
                kind = "hint",
                title = colored("Enter", C.accent),
                detail = colored("sends it; a number is taken as the id of a catalog emote", C.muted),
                height = EMOTE_ROW,
            })
        end

        return list
    end

    if string.find(flags, "h", 1, true) then
        headerText = "HELP"

        local token = string.lower(trim(rest))
        local choices = { "sniper", "stand" }

        for _, entry in commands.list do
            table.insert(choices, entry.name)
        end

        for _, name in choices do
            if #list < MAX_COMMAND_ROWS and (token == "" or string.sub(string.lower(name), 1, #token) == token) then
                table.insert(list, {
                    kind = "command",
                    fill = word .. " " .. name,
                    title = colored(name, C.text),
                    detail = "",
                    height = COMMAND_ROW,
                })
            end
        end

        return list
    end

    if command.takesPlayer or string.find(flags, "p", 1, true) then
        headerText = "PLAYERS"

        local before, token = string.match(rest, "^(.*[%s,])([^%s,]*)$")
        if not before then
            before, token = "", rest
        end

        local myRoot = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

        for _, match in playerMatches(token) do
            if #list >= MAX_PLAYER_ROWS then
                break
            end

            local player = match.player
            local name = player.Name
            local display = player.DisplayName
            local distance = match.distance

            local title
            if display ~= name then
                title = colored(display, C.text) .. "  " .. colored("@" .. name, C.muted)
            else
                title = colored(string.sub(name, 1, match.matched), C.accent) .. colored(string.sub(name, match.matched + 1), C.text)
            end

            table.insert(list, {
                kind = "player",
                fill = word .. before .. name,
                title = title,
                detail = "",
                side = (myRoot and distance < math.huge) and colored(string.format("%d studs", math.floor(distance + 0.5)), C.dim) or "",
                userId = player.UserId,
                initial = string.upper(string.sub(name, 1, 1)),
                height = PLAYER_ROW,
            })
        end

        if #list == 0 then
            headerText = "PLAYERS"
            table.insert(list, {
                kind = "hint",
                title = colored("nobody", C.muted),
                detail = colored("no player in the server matches '" .. token .. "'", C.dim),
                height = EMOTE_ROW,
            })
        end

        return list
    end

    -- A command with other arguments: show what it wants.
    headerText = string.upper(command.name)
    if command.args ~= "" or command.desc ~= "" then
        table.insert(list, {
            kind = "hint",
            title = colored(command.args ~= "" and command.args or "no arguments", C.accent),
            detail = colored(command.desc, C.muted),
            height = COMMAND_ROW,
        })
    end

    return list
end

---- Rendering of the list and the bar -------------------------------------------------

local function placeToast()
    local top = BAR_TOP + BAR_HEIGHT + GAP
    local bottom = top

    if dropdown.Visible then
        bottom = math.max(bottom, top + dropdown.Size.Y.Offset + GAP)
    end
    if helpFrame.Visible then
        bottom = math.max(bottom, top + helpFrame.Size.Y.Offset + GAP)
    end

    toastLabel.Position = UDim2.new(0.5, 0, 0, bottom)
end

local function paintSelection()
    for index, row in rowPool do
        local active = suggestions[index] ~= nil and index == selected
        row.frame.BackgroundTransparency = active and 0 or 1
        row.marker.Visible = active
    end
end

local function renderGhost()
    local text = textBox.Text
    local top = suggestions[navigated and selected or 1]

    if top and top.fill and text ~= "" and #top.fill > #text and string.lower(string.sub(top.fill, 1, #text)) == string.lower(text) then
        ghostLabel.Text = '<font transparency="1">' .. escapeRich(text) .. "</font>" .. colored(string.sub(top.fill, #text + 1), C.dim)
    else
        ghostLabel.Text = ""
    end
end

local function renderList()
    local y = HEADER_HEIGHT

    for index = 1, MAX_ROWS do
        local row = rowPool[index]
        local entry = suggestions[index]

        if entry then
            local height = entry.height
            local isPlayer = entry.kind == "player"

            row.frame.Visible = true
            row.frame.Position = UDim2.fromOffset(6, y)
            row.frame.Size = UDim2.new(1, -12, 0, height)

            row.title.Text = entry.title or ""
            row.detail.Text = entry.detail or ""
            row.side.Text = entry.side or ""
            row.side.Visible = (entry.side or "") ~= ""

            if isPlayer then
                row.initial.Visible = true
                row.initial.Text = entry.initial or ""
                row.initial.Position = UDim2.fromOffset(8, (height - 30) / 2)
                row.avatar.Visible = true
                row.avatar.Position = UDim2.fromOffset(8, (height - 30) / 2)

                local image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(entry.userId) .. "&w=48&h=48"
                if row.avatar.Image ~= image then
                    row.avatar.Image = image
                end

                row.title.Position = UDim2.fromOffset(48, 0)
                row.title.Size = UDim2.new(1, -168, 1, 0)
                row.detail.Visible = false
            else
                row.initial.Visible = false
                row.avatar.Visible = false

                row.title.Position = UDim2.fromOffset(12, 0)
                row.detail.Visible = true

                if entry.kind == "command" then
                    row.title.Size = UDim2.fromOffset(118, height)
                    row.detail.Position = UDim2.fromOffset(136, 0)
                    row.detail.Size = UDim2.new(1, -146, 1, 0)
                elseif entry.kind == "emote" then
                    row.title.Size = UDim2.fromOffset(150, height)
                    row.detail.Position = UDim2.fromOffset(168, 0)
                    row.detail.Size = UDim2.new(1, -290, 1, 0)
                else
                    row.title.Size = UDim2.fromOffset(140, height)
                    row.detail.Position = UDim2.fromOffset(158, 0)
                    row.detail.Size = UDim2.new(1, -168, 1, 0)
                end
            end

            y += height + 2
        else
            row.frame.Visible = false
            row.avatar.Visible = false
        end
    end

    headerLabel.Text = headerText
    dropdown.Size = UDim2.fromOffset(BAR_WIDTH, y + 6)
    dropdown.Visible = isOpen and #suggestions > 0
    paintSelection()
    renderGhost()
    placeToast()
end

local function refresh()
    if not isOpen then
        suggestions = {}
        selected = 0
        navigated = false
        dropdown.Visible = false
        ghostLabel.Text = ""
        placeToast()
        return
    end

    local ok, result = pcall(buildSuggestions, textBox.Text)
    suggestions = ok and result or {}

    if #suggestions == 0 then
        selected = 0
    elseif selected < 1 or selected > #suggestions then
        selected = 1
    end

    if #suggestions == 0 or navigated and selected > #suggestions then
        navigated = false
    end

    renderList()
end

---- Toasts ------------------------------------------------------------------------------

local toasts = {}

local function renderToasts()
    local now = os.clock()
    local lines = {}
    for index = #toasts, 1, -1 do
        if toasts[index].expires <= now then
            table.remove(toasts, index)
        end
    end
    for _, toast in toasts do
        table.insert(lines, toast.rich)
    end
    toastLabel.Text = table.concat(lines, "\n")
    toastLabel.Visible = #lines > 0
end

local function addToast(text: string)
    if #text > 200 then
        text = string.sub(text, 1, 197) .. "..."
    end
    table.insert(toasts, { rich = replyRich(text), expires = os.clock() + TOAST_SECONDS })
    while #toasts > TOAST_LINES do
        table.remove(toasts, 1)
    end
    renderToasts()
end

---- Help ----------------------------------------------------------------------------------

local helpOpen = false

local function closeHelp()
    helpOpen = false
    helpFrame.Visible = false
    placeToast()
end

local function clearHelpLines()
    for _, child in helpScroll:GetChildren() do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end
end

local function helpLine(order: number, richText: string, height: number?)
    make("TextLabel", {
        Text = richText,
        RichText = true,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = order,
        Size = UDim2.new(1, -4, 0, height or 0),
        AutomaticSize = height and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
        ZIndex = 10,
    }, helpScroll)
end

local function emoteNamesRich(emotes): string
    local names = {}
    for _, emote in emotes do
        if type(emote) == "table" and type(emote.n) == "string" then
            table.insert(names, colored(emote.n, C.blue))
        end
    end
    if #names == 0 then
        return ""
    end
    return table.concat(names, colored(", ", C.dim))
end

local function commandHelpLine(entry, emotes): string
    local text = colored(entry.name, C.text)
    if entry.args ~= "" then
        text ..= " " .. colored(entry.args, C.dim)
    end
    if entry.desc ~= "" then
        text ..= "  " .. colored(entry.desc, C.muted)
    end
    if string.find(entry.flags, "e", 1, true) then
        local names = emoteNamesRich(emotes)
        if names ~= "" then
            text ..= "\n" .. colored("Choices: ", C.dim) .. names
        end
    end
    return text
end

local function showHelp(argument: string)
    local kind = selectedKind()
    local wanted = string.lower(trim(argument))
    wanted = string.gsub(wanted, "!+$", "")

    if wanted == "sniper" or wanted == "stand" then
        kind = wanted
        wanted = ""
    end

    local commands = commandsFor(kind)

    clearHelpLines()
    helpOpen = true
    helpFrame.Visible = true

    local order = 0
    local function nextOrder()
        order += 1
        return order
    end

    if wanted ~= "" then
        local entry = commands.byLower[wanted]

        helpTitle.Text = colored("HELP", C.accent) .. colored("  " .. wanted, C.text)

        if entry then
            helpLine(nextOrder(), commandHelpLine(entry, commands.emotes))
            helpLine(nextOrder(), colored("Category: " .. entry.cat, C.dim))
        else
            helpLine(nextOrder(), colored("No command called " .. wanted .. " in the " .. kind .. " list. Type help for all of them.", C.muted))
        end
    else
        helpTitle.Text = colored("HELP", C.accent) .. colored("  " .. kind .. " commands", C.text)

        local groups = {}
        local firstSeen = {}

        for _, entry in commands.list do
            local group = groups[entry.cat]
            if not group then
                group = {}
                groups[entry.cat] = group
                table.insert(firstSeen, entry.cat)
            end
            table.insert(group, entry)
        end

        -- A fixed order of the groups ("Other" and "Help" last); table.sort is not stable, so it is not used here.
        local categories = {}
        local placed = {}
        for _, name in CATEGORY_ORDER do
            if groups[name] then
                table.insert(categories, name)
                placed[name] = true
            end
        end
        for _, name in firstSeen do
            if not placed[name] and name ~= "Other" and name ~= "Help" then
                table.insert(categories, name)
                placed[name] = true
            end
        end
        for _, name in { "Other", "Help" } do
            if groups[name] then
                table.insert(categories, name)
            end
        end

        for _, category in categories do
            helpLine(nextOrder(), colored(string.upper(category), C.accent), 26)
            for _, entry in groups[category] do
                helpLine(nextOrder(), commandHelpLine(entry, commands.emotes))
            end
        end

        if not loadCatalog(kind).present then
            helpLine(nextOrder(), colored("No " .. kind .. " bot has published its list yet; this is the general list.", C.dim))
        end
    end

    helpScroll.CanvasPosition = Vector2.zero
    placeToast()
end

track(helpClose.MouseButton1Click:Connect(closeHelp))

---- Sending ----------------------------------------------------------------------------------

local function submit(rawText: string)
    local text = trim(rawText)
    if text == "" then
        return
    end

    -- help is answered here and never reaches the bots.
    local word, rest = splitInput(text)
    if string.lower((string.gsub(word, "!+$", ""))) == "help" then
        showHelp(rest)
        return
    end

    if not busReady() then
        addToast("This executor has no file functions, so the bar cannot reach the bots.")
        return
    end

    local okWrite, err = pcall(function()
        if not isfolder(BUS_DIR) then
            makefolder(BUS_DIR)
        end

        -- The bots place themselves by the owner's position: give them the current one with the command.
        writePose()
        lastPoseWrite = os.clock()
        poseFileWritten = true

        lastId = math.max(lastId + 1, DateTime.now().UnixTimestampMillis)
        table.insert(queue, { id = tostring(lastId), ts = os.time(), text = text })
        while #queue > QUEUE_SIZE do
            table.remove(queue, 1)
        end

        writefile(CMD_FILE, HttpService:JSONEncode({ v = 1, owner = ownerKey, cmds = queue }))
    end)

    if not okWrite then
        addToast("Could not write the command file: " .. tostring(err))
        return
    end

    scanBots()
    local online = botsOnline
    if online == 0 then
        addToast("sent, but no bot is online: " .. text)
    else
        addToast("-> " .. online .. (online == 1 and " bot: " or " bots: ") .. text)
    end
end

-- Show new bot replies. Files that already existed when the bar started are
-- only used as a baseline, so old replies are not replayed.
local seenReply = {}
local baselined = false

local function pollReplies()
    for _, bot in readBots() do
        local key = bot.bot .. "/" .. tostring(bot.kind)
        local count = tonumber(bot.n) or 0
        if seenReply[key] == nil then
            seenReply[key] = baselined and 0 or count
        end

        -- A bot that was restarted counts its replies from 1 again.
        if count < seenReply[key] then
            seenReply[key] = 0
        end

        if count > seenReply[key] and type(bot.msgs) == "table" then
            for _, message in bot.msgs do
                local number = tonumber(message.n) or 0
                if number > seenReply[key] and type(message.t) == "string" then
                    addToast(bot.bot .. ": " .. message.t)
                end
            end
            seenReply[key] = count
        end
    end
    baselined = true
end

local function updateBadge()
    local kind = selectedKind()
    if botsOnline == 0 then
        badgeLabel.Text = colored("no bots", C.dim)
    else
        badgeLabel.Text = colored(tostring(botsOnline), C.accent) .. colored(" " .. kind, C.muted)
    end
end

task.spawn(function()
    while alive do
        pcall(scanBots)
        pcall(pollReplies)
        pcall(renderToasts)
        pcall(updateBadge)
        task.wait(POLL_INTERVAL)
    end
end)

---- Bar open/close ------------------------------------------------------------------------------

local function close()
    if not isOpen then
        return
    end

    isOpen = false
    stripOpenKey = false
    navigated = false
    holder.Visible = false
    refresh()

    if UserInputService:GetFocusedTextBox() == textBox then
        textBox:ReleaseFocus()
    end
end

local function open()
    if isOpen then
        return
    end

    if helpOpen then
        closeHelp()
    end

    isOpen = true
    textBox.Text = ""
    holder.Visible = true

    pcall(scanBots)
    pcall(updateBadge)

    if busReady() then
        textBox.PlaceholderText = "type a command, Tab completes, help lists them"
    else
        textBox.PlaceholderText = "no file functions in this executor"
    end

    -- The key that opened the bar can land in the box on some executors;
    -- strip a leading ';' on the first change after opening.
    stripOpenKey = true

    refresh()

    task.defer(function()
        if isOpen then
            textBox:CaptureFocus()
            task.delay(0.2, function()
                stripOpenKey = false
            end)
        end
    end)
end

local function focusBox()
    if isOpen and UserInputService:GetFocusedTextBox() ~= textBox then
        textBox:CaptureFocus()
    end
    textBox.CursorPosition = #textBox.Text + 1
end

-- Puts a suggestion into the box. The bar stays open so the next part can be picked.
-- With deferFocus the box gets the focus back a moment later (needed right after Enter took it away).
local function accept(index: number, deferFocus: boolean?): boolean
    local entry = suggestions[index]
    if not entry or not entry.fill then
        return false
    end

    navigated = false
    selected = 1
    textBox.Text = entry.fill

    if deferFocus then
        task.defer(focusBox)
    else
        focusBox()
    end

    return true
end

local function mouseOverBar(): boolean
    local position = UserInputService:GetMouseLocation()

    for _, object in { holder, dropdown } do
        if object.Visible then
            local corner = object.AbsolutePosition
            local size = object.AbsoluteSize
            if position.X >= corner.X and position.X <= corner.X + size.X and position.Y >= corner.Y and position.Y <= corner.Y + size.Y then
                return true
            end
        end
    end

    return false
end

for index, row in rowPool do
    track(row.button.MouseEnter:Connect(function()
        if suggestions[index] and suggestions[index].fill then
            selected = index
            paintSelection()
        end
    end))

    track(row.button.MouseButton1Click:Connect(function()
        accept(index)
    end))
end

track(textBox:GetPropertyChangedSignal("Text"):Connect(function()
    local text = textBox.Text

    if string.find(text, "\t", 1, true) then
        textBox.Text = (string.gsub(text, "\t", ""))
        return
    end

    if stripOpenKey and string.sub(text, 1, 1) == ";" then
        stripOpenKey = false
        textBox.Text = string.sub(text, 2)
        return
    end

    navigated = false
    selected = 1
    refresh()
end))

-- Enter sends the text and closes the bar, unless an entry was marked with the arrow keys: then it is taken instead.
-- Esc or clicking away closes it without sending (FocusLost reports enterPressed = false for both).
track(textBox.FocusLost:Connect(function(enterPressed: boolean)
    local text = textBox.Text

    if isOpen and enterPressed and navigated and suggestions[selected] and suggestions[selected].fill then
        accept(selected, true)
        return
    end

    -- Clicking a row takes the focus from the box for a moment: the bar stays.
    if isOpen and not enterPressed and mouseOverBar() then
        task.defer(focusBox)
        return
    end

    close()
    if enterPressed then
        submit(text)
    end
end))

track(UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
    local key = input.KeyCode

    if isOpen and UserInputService:GetFocusedTextBox() == textBox then
        if key == Enum.KeyCode.Tab then
            if #suggestions > 0 then
                accept(selected >= 1 and selected or 1)
            end
            return
        elseif key == Enum.KeyCode.Down or key == Enum.KeyCode.Up then
            if #suggestions > 0 then
                local step = key == Enum.KeyCode.Down and 1 or -1
                selected = ((selected - 1 + step) % #suggestions) + 1
                navigated = true
                paintSelection()
                renderGhost()
            end
            return
        end
    end

    if key == Enum.KeyCode.Escape then
        if isOpen then
            close()
            return
        elseif helpOpen then
            closeHelp()
            return
        end
    end

    if gameProcessed then
        return
    end

    if key == OPEN_KEY and UserInputService:GetFocusedTextBox() == nil then
        open()
    end
end))

-- Single unload path, stored for re-execution and manual removal.
local function unload()
    alive = false

    for _, connection in connections do
        pcall(function()
            connection:Disconnect()
        end)
    end
    table.clear(connections)

    if screenGui then
        screenGui:Destroy()
    end

    pcall(function()
        if busReady() and isfile(POSE_FILE) then
            delfile(POSE_FILE)
        end
    end)

    if genv[GLOBAL_KEY] == unload then
        genv[GLOBAL_KEY] = nil
    end
    genv[API_KEY] = nil
end

genv[GLOBAL_KEY] = unload

-- For automated checks: the same steps a person takes, without the keyboard.
genv[API_KEY] = {
    open = open,
    close = close,
    help = showHelp,
    closeHelp = closeHelp,
    setText = function(text: string)
        if not isOpen then
            open()
        end
        textBox.Text = text
    end,
    accept = accept,
    suggestions = function()
        return suggestions
    end,
}

pcall(scanBots)
pcall(updateBadge)
