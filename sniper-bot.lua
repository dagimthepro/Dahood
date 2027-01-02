-- discord.gg/syncrypt

-- Main account: load the ; command bar instead of running the bot.
do
	local owner = getgenv().Owner

	if type(owner) == "string" and string.lower(game:GetService("Players").LocalPlayer.Name) == string.lower(owner) then
		local barUrl = getgenv().DahoodBarUrl or "https://raw.githubusercontent.com/dagimthepro/Dahood/main/command-bar.lua"
		local ok, err = pcall(function()
			loadstring(game:HttpGet(barUrl))()
		end)

		if not ok then
			warn("[command bar] could not load: " .. tostring(err))
			game:GetService("StarterGui"):SetCore("SendNotification", {
				Title = "Command bar",
				Text = "Could not load the bar: " .. tostring(err),
				Duration = 15
			})
		end

		return
	end
end

if getgenv()._ ~= "Join discord.gg/msgabv2t9Q | discord.gg/stando to get latest update ok bai | If you pay for this script you get scammed, this script is completely free ok" then
	game:GetService("Players").LocalPlayer:Kick("Invalid Data, You have been disconnected.")

	return
end

-- Handler replaces getgenv().Connections when it loads, so connections made by an earlier run of this script
-- would stay alive and run twice. Hand the previous table to the loader wrapper and disconnect it afterwards.
local lib = (function(previousConnections)
	local handler = loadstring(game:HttpGet("https://raw.githubusercontent.com/XK5NG/XK5NG.github.io/main/Handler"))()

	local function disconnect(connection)
		if typeof(connection) == "RBXScriptConnection" then
			if connection.Connected then
				connection:Disconnect()
			end
		elseif type(connection) == "table" then
			if type(connection.Disconnect) == "function" then
				if connection.Connected then
					connection:Disconnect()
				end
			else
				for _, inner in ipairs(connection) do
					disconnect(inner)
				end
			end
		end
	end

	if type(previousConnections) == "table" and previousConnections ~= getgenv().Connections then
		for _, connection in pairs(previousConnections) do
			disconnect(connection)
		end
	end

	return handler
end)(getgenv().Connections)
local lib2 = loadstring(game:HttpGet("https://i.e-z.host/p/raw/pscpu7q8bg"))()
local lib3 = loadstring(game:HttpGet("https://raw.githubusercontent.com/XK5NG/XK5NG.github.io/main/Promo"))()
local lib4 = loadstring(game:HttpGet("https://i.e-z.host/p/raw/86bljewyrf"))()
local lib5 = loadstring(game:HttpGet("https://i.e-z.host/p/raw/frpqujuqjo"))()
local lib6 = loadstring(game:HttpGet("https://i.e-z.host/p/raw/b1faveyein"))()

-- The remote kick gate was removed here (see CHANGES.md).

local Owner = getgenv().Owner
local Whitelist = getgenv().Whitelist
local Guns = getgenv().Configuration.Guns
local Strafe = getgenv().Configuration.Strafe
local Void = getgenv().Configuration.Void
local CFrame_ = getgenv().Configuration.CFrame
local Lerp = getgenv().Configuration.Lerp
local Prediction = getgenv().Configuration.Prediction
local Multiplier = getgenv().Configuration.Multiplier
local TimesAmmo = getgenv().Configuration.TimesAmmo
local SpareAmmo = getgenv().Configuration.SpareAmmo
local ForceAmmo = getgenv().Configuration.ForceAmmo
local InstantRespawn = getgenv().Configuration.InstantRespawn
local Cooldown = getgenv().Configuration.Cooldown
local StompHeight = getgenv().Configuration.StompHeight
local RandomStompOffset = getgenv().Configuration.RandomStompOffset
local CSync = getgenv().Configuration.CSync
local TimeBeforeVoid = getgenv().Configuration.TimeBeforeVoid
local ReloadBeforeStomp = getgenv().Configuration.ReloadBeforeStomp
local FakePositionRefreshing = getgenv().Configuration.FakePositionRefreshing
local FakePositionRefreshTime = getgenv().Configuration.FakePositionRefreshTime
local FakePositionTime = getgenv().Configuration.FakePositionTime
local FreezeDelay = getgenv().Configuration.FreezeDelay
local RefreshDelay = getgenv().Configuration.RefreshDelay
local DoubleBarrelTime = getgenv().Configuration.DoubleBarrelTime
local CustomAnimationPlay = getgenv().Configuration.CustomAnimationPlay
local CustomAnimation = getgenv().Configuration.CustomAnimation
local CustomAnimationSpeed = getgenv().Configuration.CustomAnimationSpeed
local AuraRange = getgenv().Configuration.AuraRange
local SpamChat = getgenv().Configuration.SpamChat
local Delay = getgenv().Configuration.Delay
local OnKilled = getgenv().Configuration.OnKilled
local Message = getgenv().Configuration.Message
local SummonPrefix = getgenv().Configuration.SummonPrefix
local VoidingPrefix = getgenv().Configuration.VoidingPrefix
local AutoMod = getgenv().Configuration.AutoMod
local CrewID = getgenv().Configuration.CrewID
local VoidView = getgenv().Configuration.VoidView
local AntiStomp = getgenv().Configuration.AntiStomp
local LowGraphic = getgenv().Configuration.LowGraphic
local HideScreen = getgenv().Configuration.HideScreen
local CustomPrefix = getgenv().Configuration.CustomPrefix
local Fpscap = getgenv().Configuration.Fpscap

-- Settings for the formation, the follow mode, the idle emote and the Block rate. Each one is optional, so a
-- Configuration table from an older loader still works.
local Dh = {
	SpreadPrefix = getgenv().Configuration.SpreadPrefix or "SS",
	-- Nobody stands in front of the person: the bots stand in rows behind them. Radius is how far behind the first
	-- row is, Spacing the gap between neighbours (sideways and from row to row), Columns how many stand side by side.
	Radius = tonumber(getgenv().Configuration.FormationRadius) or 6,
	Spacing = tonumber(getgenv().Configuration.FormationSpacing) or 5,
	Columns = math.max(1, math.floor(tonumber(getgenv().Configuration.FormationColumns) or 2)),
	-- How quickly a following bot closes the gap to its place, per second. 7 matches the stand's BodyPosition spring
	-- (P 3500, D 500 settles like a 1/7 s lag).
	Smoothing = tonumber(getgenv().Configuration.FollowSmoothing) or 7,
	-- Seconds a following bot aims ahead of a moving person. A bot that closes 7 parts in 7 of the gap each second
	-- trails by 1/7 s of the person's movement; aiming that far ahead cancels it (measured trail before: 0.14 s).
	-- nil is filled in below with 1 / Smoothing; 0 switches the lead off.
	Lead = tonumber(getgenv().Configuration.FollowLead),
	-- The bar writes the owner's real position into dahood_bus/owner_pose.txt while a bot follows; with this on the
	-- bots read it instead of waiting for Roblox to replicate the owner to them (measured: 0.36 s late).
	Pose = getgenv().Configuration.FollowPose ~= false,
	-- The original Real Time loop fired the Block remote twice on every frame. With five clients that flooded the
	-- server's queue for the busiest bots (a "Data Ping" of 130 s was measured). Now one pair per BlockInterval
	-- seconds at most; 0 brings back the original every-frame behaviour.
	BlockInterval = tonumber(getgenv().Configuration.BlockInterval) or 0.05,
	BlockAt = 0,
	-- Kick protection (the block after the services, and CHANGES.md "Kicks"). FireGovernor sends the gun, stomp and shop
	-- remotes at the game's own pace instead of once per frame; false brings back the original. The intervals are seconds,
	-- 0 = every call. BuyGiveUp: seconds a shop purchase may take before it is paused for a minute (0 = never give up, and
	-- no cash check). StaffAttribute: leave when a player gets the admin panel attribute. Blackbox: the flight recorder.
	FireGovernor = getgenv().Configuration.FireGovernor ~= false,
	StompInterval = math.max(tonumber(getgenv().Configuration.StompInterval) or 0.25, 0),
	ClickInterval = math.max(tonumber(getgenv().Configuration.BuyClickInterval) or 0.25, 0),
	BuyGiveUp = math.max(tonumber(getgenv().Configuration.BuyGiveUp) or 12, 0),
	StaffAttribute = getgenv().Configuration.StaffAttribute ~= false,
	Blackbox = getgenv().Configuration.Blackbox ~= false,
	FollowEmote = getgenv().Configuration.FollowEmote,
	-- false after the exit command: the game hooks below then pass everything through untouched.
	Active = true,
	Exiting = false,
}

if Dh.FollowEmote == nil then
	Dh.FollowEmote = 131108940793568
end

if Dh.Lead == nil then
	Dh.Lead = 1 / math.max(Dh.Smoothing, 0.5)
else
	Dh.Lead = math.max(Dh.Lead, 0)
end

local protectgui_ = protectgui or syn and syn.protect_gui or function()
end
local Players = lib:CloneRef("Players")
local RunService = lib:CloneRef("RunService")
local Workspace = lib:CloneRef("Workspace")

lib:CloneRef("Lighting")

local CoreGui = lib:CloneRef("CoreGui")
local VirtualUser = lib:CloneRef("VirtualUser")
local TeleportService = lib:CloneRef("TeleportService")

lib:CloneRef("UserInputService")

local TweenService = lib:CloneRef("TweenService")
local TextChatService = lib:CloneRef("TextChatService")
local ReplicatedStorage = lib:CloneRef("ReplicatedStorage")
local MarketplaceService = lib:CloneRef("MarketplaceService")
local HttpService = lib:CloneRef("HttpService")
local StarterGui = lib:CloneRef("StarterGui")
local LocalPlayer = Players.LocalPlayer
local MainEvent = ReplicatedStorage.MainEvent
local CurrentCamera = Workspace.CurrentCamera

if LocalPlayer.Name == Owner then
	StarterGui:SetCore("SendNotification", {
		Title = "Failed to execute.",
		Text = "Please execute on alt and not yourself. ",
		Duration = 30
	})

	return
end

-- <dahood kick protection>
-- Kick protection ------------------------------------------------------------------------------------------------------
-- The game's server kicked some bots at random times ("You have been kicked from the game", error 267; the client logs
-- it as "Server Kick Message"). The server's rules cannot be read from here, so these helpers do two things: the bot sends
-- what the game's own client would send, and it records what it did, so the next kick can be explained (CHANGES.md,
-- "Kicks").
--
-- What the bot sent that the game's own client never does (measured on the game's scripts):
--   ShootGun  one call per frame for every tool, about 117 a second. The game's client waits ShootingCooldown + 0.0095 s,
--             and a burst gun (it has a ToleranceCooldown value, like the AUG) fires 3 rounds and then waits that long.
--   Stomp     one call per frame. The game's client waits 0.4 s and more between two.
--   Shop      one click per frame for as long as a purchase does not go through (no timeout, no check of the cash).
-- Switches in the loader: FireGovernor, StompInterval, BuyClickInterval, BuyGiveUp, StaffAttribute, Blackbox.

Dh.Gates = {}
Dh.Counts = {}
Dh.GunState = setmetatable({}, { __mode = "k" })
Dh.BuyRetryAt = {}
Dh.Samples = {}
Dh.Events = {}
Dh.Frames = 0
Dh.StartedAt = os.time()
Dh.GunGap = 0.0095 -- what the game's own gun scripts add to ShootingCooldown
Dh.GunMargin = 0.01 -- how much slower than the game's client the bot stays
Dh.GunDefaultCooldown = 0.1 -- for a tool that has no ShootingCooldown value
Dh.BurstRounds = 3 -- rounds of one burst (the game's burst script fires up to 3)
Dh.BuyRetrySeconds = 60
Dh.SampleLimit = 150
Dh.EventLimit = 80
Dh.StaffAttributes = { "AdminPanelAllowed", "AdminPanel" }

-- True at most once per `interval` seconds for each key.
Dh.Gate = function(key, interval, now)
	now = now or os.clock()

	local last = Dh.Gates[key]

	if last and now - last < interval then
		return false
	end

	Dh.Gates[key] = now

	return true
end

Dh.Count = function(name, amount)
	Dh.Counts[name] = (Dh.Counts[name] or 0) + (amount or 1)
end

-- A whole number for the file: NaN and infinity would make the JSON encoder fail.
Dh.Round = function(number)
	if type(number) ~= "number" or number ~= number or number == math.huge or number == -math.huge then
		return 0
	end

	return math.floor(number + 0.5)
end

Dh.Event = function(kind, text)
	if not Dh.Blackbox then
		return
	end

	local events = Dh.Events

	events[#events + 1] = { t = os.time(), k = kind, x = string.sub(tostring(text), 1, 160) }

	while #events > Dh.EventLimit do
		table.remove(events, 1)
	end
end

-- Guns -----------------------------------------------------------------------------------------------------------------
Dh.NumberOf = function(parent, name)
	local child = parent:FindFirstChild(name)

	if child and child:IsA("ValueBase") and type(child.Value) == "number" then
		return child.Value
	end

	return nil
end

-- A burst gun fires up to BurstRounds rounds `gap` apart, and its next burst begins `tolerance` seconds after the last
-- round (the later of the two readings of the game's script, so the bot is never faster than the game's client).
Dh.BurstAllowed = function(state, now, gap, tolerance)
	if state.count >= 1 and state.count < Dh.BurstRounds and now - state.last < tolerance then
		if now - state.last >= gap then
			state.count += 1
			state.last = now

			return true
		end

		return false
	end

	if state.count == 0 or now - state.last >= tolerance then
		state.count = 1
		state.last = now

		return true
	end

	return false
end

-- True when this tool may send another ShootGun now. ShootGun is called once per frame by every attack loop; this turns
-- that into the game's own cadence: ShootingCooldown + 0.0095 s between two rounds, bursts for the guns that have a
-- ToleranceCooldown, nothing while the clip is empty (the bot reloads on its own when Ammo reaches 0).
Dh.FireAllowed = function(tool, now)
	if not Dh.FireGovernor then
		Dh.Count("shoot")

		return true
	end

	now = now or os.clock()

	local state = Dh.GunState[tool]

	if not state then
		state = { last = -math.huge, count = 0 }
		Dh.GunState[tool] = state
	end

	local ammo = Dh.NumberOf(tool, "Ammo")

	if ammo and ammo <= 0 then
		Dh.Count("shootEmpty")

		return false
	end

	local gap = (Dh.NumberOf(tool, "ShootingCooldown") or Dh.GunDefaultCooldown) + Dh.GunGap + Dh.GunMargin
	local tolerance = Dh.NumberOf(tool, "ToleranceCooldown")
	local allowed

	if tolerance and tolerance > 0 then
		allowed = Dh.BurstAllowed(state, now, gap, tolerance)
	else
		allowed = now - state.last >= gap

		if allowed then
			state.last = now
		end
	end

	Dh.Count(allowed and "shoot" or "shootHeld")

	return allowed
end

-- FireAllowed inside a pcall. If the pacing itself ever fails on a tool, the bot fires that tool as before (and the black
-- box says so) instead of going silent.
Dh.SafeFire = function(tool)
	local ok, allowed = pcall(Dh.FireAllowed, tool)

	if ok then
		return allowed
	end

	Dh.Count("governorError")

	if Dh.Gate("governorError", 30) then
		Dh.Event("error", "FireAllowed: " .. tostring(allowed))
	end

	return true
end

-- The stomp remote at the game's pace instead of once per frame (0 = every call, like the original).
Dh.Stomp = function()
	if Dh.FireGovernor and not Dh.Gate("stomp", Dh.StompInterval) then
		Dh.Count("stompHeld")

		return
	end

	Dh.Count("stomp")
	MainEvent:FireServer("Stomp")
end

-- Shop ---------------------------------------------------------------------------------------------------------------
-- A click on a shop item at most once per Dh.ClickInterval.
Dh.Click = function(detector)
	if Dh.FireGovernor and not Dh.Gate("click", Dh.ClickInterval) then
		return
	end

	Dh.Count("click")
	fireclickdetector(detector)
end

-- The shop names carry the price ("[AUG] - $2261"). nil when a name has none.
Dh.PriceOf = function(name)
	local digits = string.match(tostring(name), "%$%s*([%d,]+)")

	if digits then
		return tonumber((string.gsub(digits, ",", "")))
	end

	return nil
end

Dh.Cash = function()
	local ok, cash = pcall(function()
		return LocalPlayer.DataFolder.Currency.Value
	end)

	if ok and type(cash) == "number" then
		return cash
	end

	return nil
end

-- true unless the name has a price and the bot's cash is known and below it.
Dh.CanAfford = function(name)
	local price = Dh.PriceOf(name)
	local cash = Dh.Cash()

	if price and cash and cash < price then
		return false, cash, price
	end

	return true, cash, price
end

-- false while the purchase of `key` is paused after it failed.
Dh.BuyAllowed = function(key)
	local at = Dh.BuyRetryAt[key]

	return at == nil or os.clock() >= at
end

Dh.BuyFailed = function(key, why)
	Dh.BuyRetryAt[key] = os.clock() + Dh.BuyRetrySeconds
	Dh.Event("buy", key .. ": " .. why)
	pcall(BotReply, LocalPlayer.Name .. ": could not buy " .. key .. " (" .. why .. "), trying again in " .. Dh.BuyRetrySeconds .. " s")
end

-- Before a buying loop: false when the bot cannot pay. The loop is skipped and the purchase tried again later.
Dh.BuyStart = function(key, itemName)
	if Dh.BuyGiveUp <= 0 then
		return true
	end

	local affordable, cash, price = Dh.CanAfford(itemName)

	if not affordable then
		Dh.BuyFailed(key, "not enough cash, has $" .. Dh.Round(cash) .. " of $" .. Dh.Round(price))

		return false
	end

	return true
end

-- The os.clock() time at which a buying loop gives up; nil when giving up is off.
Dh.BuyDeadline = function()
	if Dh.BuyGiveUp > 0 then
		return os.clock() + Dh.BuyGiveUp
	end

	return nil
end

-- For the `until` of a buying loop: true (and the purchase paused) once the deadline has passed.
Dh.BuyExpired = function(deadline, key)
	if deadline and os.clock() > deadline then
		Dh.BuyFailed(key, "no success after " .. Dh.BuyGiveUp .. " s")

		return true
	end

	return false
end

-- Staff ----------------------------------------------------------------------------------------------------------------
-- The admin role of the game's group is spelled "ADMlN" (a lowercase L, measured), so lowercase "admin" never matched it.
-- Letters that can stand in for an i are folded before the names are compared.
Dh.FoldRole = function(role)
	return (string.gsub(string.lower(tostring(role)), "[l1|]", "i"))
end

-- true when the player's rank in the group reaches the rule's minRank.
Dh.RankHit = function(player, groupId, rule)
	if not rule.minRank then
		return false
	end

	local ok, rank = pcall(player.GetRankInGroup, player, groupId)

	return ok and type(rank) == "number" and rank >= rule.minRank
end

-- The name of the replicated attribute that marks a player as allowed to open the game's admin panel, or nil.
Dh.StaffAttributeOf = function(player)
	for _, name in ipairs(Dh.StaffAttributes) do
		if player:GetAttribute(name) == true then
			return name
		end
	end

	return nil
end

Dh.StaffHit = function(player, reason)
	if not Dh.Active then
		return
	end

	Dh.Event("staff", player.Name .. " " .. reason)
	LocalPlayer:Kick(`a mod was on your game | triggered by: {player.DisplayName} (@{player.Name}) | id: {player.UserId} | reason: {reason}`)
end

-- Checks the attribute now and watches it, because the game sets it some time after the player has joined. true when
-- the player is staff already.
Dh.WatchStaff = function(player)
	if not Dh.StaffAttribute then
		return false
	end

	local current = Dh.StaffAttributeOf(player)

	if current then
		Dh.StaffHit(player, "attribute " .. current)

		return true
	end

	for _, name in ipairs(Dh.StaffAttributes) do
		lib:AddConnection("Dahood staff " .. player.UserId .. " " .. name, player:GetAttributeChangedSignal(name):Connect(function()
			if player:GetAttribute(name) == true then
				Dh.StaffHit(player, "attribute " .. name)
			end
		end))
	end

	return false
end

-- Black box ------------------------------------------------------------------------------------------------------------
-- The last Dh.SampleLimit seconds of what the bot sent (counts per second of ShootGun, Stomp, Block and shop clicks, and
-- how many calls the pacing held back), its frame rate, ping and position, and the events around them (commands,
-- statuses, players joining and leaving, staff hits). Written to dahood_bus/blackbox_<bot>.json every few seconds, and
-- once more when Roblox shows the disconnect prompt, with its message; a disconnect is also kept in
-- dahood_bus/kick_<bot>_<time>.json. Everything runs inside pcall: a failure here never reaches the bot.
Dh.Network = function()
	local ping, kbps

	pcall(function()
		local stats = game:GetService("Stats")

		ping = stats.Network.ServerStatsItem["Data Ping"]:GetValue()
		kbps = stats.DataSendKbps
	end)

	return ping, kbps
end

Dh.Sample = function()
	local now = os.clock()

	-- A second sample right after another would count no frames: skip it.
	if Dh.SampleAt and now - Dh.SampleAt < 0.2 then
		return
	end

	local elapsed = now - (Dh.SampleAt or now)
	local frames = Dh.Frames
	local sample = { t = os.time(), c = Dh.Counts }

	Dh.SampleAt = now
	Dh.Frames = 0
	Dh.Counts = {}

	if elapsed > 0 then
		sample.fps = Dh.Round(frames / elapsed)
	end

	local ping, kbps = Dh.Network()

	if ping then
		sample.ping = Dh.Round(ping)
	end

	if kbps then
		sample.kbps = Dh.Round(kbps * 10) / 10
	end

	local character = LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")

	if root then
		local position = root.Position

		sample.pos = { Dh.Round(position.X), Dh.Round(position.Y), Dh.Round(position.Z) }

		if Dh.LastPosition then
			local jump = (position - Dh.LastPosition).Magnitude

			if jump > 300 and Dh.Gate("jumpEvent", 15) then
				Dh.Event("jump", Dh.Round(jump) .. " studs in one second, now at " .. sample.pos[1] .. " " .. sample.pos[2] .. " " .. sample.pos[3])
			end
		end

		Dh.LastPosition = position
	end

	if Dh.LastStatus then
		sample.s = string.sub(Dh.LastStatus, 1, 60)
	end

	local samples = Dh.Samples

	samples[#samples + 1] = sample

	while #samples > Dh.SampleLimit do
		table.remove(samples, 1)
	end
end

-- The text Roblox shows in its disconnect prompt and the error code, as strings (nil when they cannot be read).
Dh.DisconnectInfo = function()
	local guiService = game:GetService("GuiService")
	local message, code

	pcall(function()
		message = guiService:GetErrorMessage()
	end)
	pcall(function()
		code = tostring(guiService:GetErrorCode())
	end)

	return message, code
end

-- true for the prompt of a lost connection or a kick. The error code decides when it could be read, the text otherwise.
Dh.IsDisconnect = function(message, code)
	if code then
		return string.find(code, "Disconnect", 1, true) ~= nil
	end

	local lower = string.lower(message or "")

	return string.find(lower, "kicked", 1, true) ~= nil or string.find(lower, "disconnected", 1, true) ~= nil or string.find(lower, "lost connection", 1, true) ~= nil
end

Dh.BlackboxSnapshot = function(ended, message)
	local admins = {}
	local players = Players:GetPlayers()

	for _, player in ipairs(players) do
		if player ~= LocalPlayer and Dh.StaffAttributeOf(player) then
			admins[#admins + 1] = player.Name
		end
	end

	local attributes

	if ended then
		attributes = {}

		pcall(function()
			for name, value in pairs(LocalPlayer:GetAttributes()) do
				local kind = type(value)

				if kind == "boolean" or kind == "number" or kind == "string" then
					attributes[name] = value
				end
			end
		end)
	end

	return {
		v = 1,
		bot = LocalPlayer.Name,
		job = game.JobId,
		place = game.PlaceId,
		started = Dh.StartedAt,
		written = os.time(),
		ended = ended,
		message = message,
		players = #players,
		admins = admins,
		attributes = attributes,
		settings = {
			governor = Dh.FireGovernor,
			stompInterval = Dh.StompInterval,
			clickInterval = Dh.ClickInterval,
			buyGiveUp = Dh.BuyGiveUp,
			blockInterval = Dh.BlockInterval,
			staffAttribute = Dh.StaffAttribute
		},
		samples = Dh.Samples,
		events = Dh.Events
	}
end

-- archive: also keep the file as dahood_bus/kick_<bot>_<time>.json (a disconnect).
Dh.BlackboxWrite = function(ended, message, archive)
	if not Dh.Blackbox then
		return
	end

	pcall(function()
		if not isfolder("dahood_bus") then
			makefolder("dahood_bus")
		end

		local text = game:GetService("HttpService"):JSONEncode(Dh.BlackboxSnapshot(ended, message))

		writefile("dahood_bus/blackbox_" .. string.lower(LocalPlayer.Name) .. ".json", text)

		if archive then
			writefile("dahood_bus/kick_" .. string.lower(LocalPlayer.Name) .. "_" .. os.time() .. ".json", text)
		end
	end)
end

-- One line for the bar about the newest disconnect file of this bot, or nil when there is none. The text of the
-- file is in `raw`; a kick shows what the bot sent in the last ten seconds before it.
Dh.KickSummary = function(raw)
	local ok, data = pcall(function()
		return game:GetService("HttpService"):JSONDecode(raw)
	end)

	if not ok or type(data) ~= "table" then
		return nil
	end

	local totals = {}
	local samples = type(data.samples) == "table" and data.samples or {}
	local first = math.max(1, #samples - 9)
	local seconds = 0

	for index = first, #samples do
		local sample = samples[index]

		if type(sample) == "table" then
			seconds += 1

			for name, count in pairs(type(sample.c) == "table" and sample.c or {}) do
				totals[name] = (totals[name] or 0) + (tonumber(count) or 0)
			end
		end
	end

	local parts = {}

	for _, name in ipairs({ "shoot", "stomp", "click" }) do
		parts[#parts + 1] = name .. " " .. (totals[name] or 0)
	end

	local minutes = math.floor(((tonumber(data.written) or 0) - (tonumber(data.started) or 0)) / 60)
	local admins = type(data.admins) == "table" and #data.admins or 0

	return tostring(data.message or "disconnected") .. " after " .. minutes .. " min; the last " .. seconds .. " s sent: " .. table.concat(parts, ", ") .. "; players " .. tostring(data.players) .. ", with the admin attribute " .. admins
end

-- The newest kick_<bot>_<time>.json of this bot as text, or nil.
Dh.LastKickFile = function()
	local prefix = "kick_" .. string.lower(LocalPlayer.Name) .. "_"
	local newest, newestTime = nil, -1

	local ok, files = pcall(listfiles, "dahood_bus")

	if not ok or type(files) ~= "table" then
		return nil
	end

	for _, path in ipairs(files) do
		local base = string.match(path, "[^/\\]+$") or path
		local escaped = (string.gsub(prefix, "%p", "%%%0"))
		local stamp = string.match(base, "^" .. escaped .. "(%d+)%.json$")

		if stamp and tonumber(stamp) > newestTime then
			newest, newestTime = path, tonumber(stamp)
		end
	end

	if newest then
		local okRead, raw = pcall(readfile, newest)

		if okRead then
			return raw, newestTime
		end
	end

	return nil
end

-- Reads Roblox's prompt text and handles a new one. Called when Roblox raises the prompt and, as a fallback, by the sampler
-- every second, so a disconnect is recorded even if the event never reaches the bot. The same text is handled once.
Dh.OnPrompt = function()
	local message, code = Dh.DisconnectInfo()

	if not message or message == "" then
		Dh.LastPrompt = nil

		return
	end

	local text = (code or "?") .. " | " .. message

	if text == Dh.LastPrompt then
		return
	end

	Dh.LastPrompt = text

	-- A failed teleport shows a message too, and the bot has to keep running after it: only a disconnect ends the session.
	if not Dh.IsDisconnect(message, code) then
		Dh.Event("prompt", text)

		return
	end

	pcall(Dh.Sample)
	Dh.Event("disconnect", text)
	Dh.BlackboxWrite("disconnect", text, true)
	pcall(DahoodBus.Quit)
end

Dh.StartBlackbox = function()
	if not Dh.Blackbox then
		return
	end

	Dh.StartedAt = os.time()
	Dh.Event("start", "bot loaded, " .. (Dh.FireGovernor and "pacing on" or "pacing off"))

	lib:AddConnection("Dahood Frames", RunService.Heartbeat:Connect(function()
		Dh.Frames += 1
	end))
	pcall(function()
		lib:AddConnection("Dahood Disconnect", game:GetService("GuiService").ErrorMessageChanged:Connect(function()
			Dh.OnPrompt()
		end))
	end)

	-- What the owner typed, as the bar sent it, so a kick can be matched to the command before it.
	if getgenv().ChatConnection then
		table.insert(getgenv().ChatConnection, DahoodBus.Listen(function(text)
			Dh.Event("cmd", tostring(text))
		end))
	end

	task.spawn(function()
		local sinceWrite = 0

		while DahoodBus.Alive() and Dh.Active do
			task.wait(1)
			pcall(Dh.Sample)
			pcall(Dh.OnPrompt)

			sinceWrite += 1

			if sinceWrite >= 5 then
				sinceWrite = 0
				Dh.BlackboxWrite()
			end
		end

		if Dh.Exiting then
			Dh.BlackboxWrite("exit", "exit command")
		end
	end)
end
-- </dahood kick protection>

local u66
local u67
local u68
local u69 = false
local u70 = false
local u71 = false
local t1 = {}
local t2 = {}
local u74 = false
local u75 = false
local u76 = false
local u77 = false
local u78 = false
local u79 = false
local u80 = false
local u81 = false

tick()

local n1 = 0
local u83 = false
local n2 = 0
local u85 = false
local n3 = 1

if not GunEquipCooldown then
end

local u87
local n4 = 0
local n5 = 1
local t3 = {}
local u91
local cFrame = CFrame.new()
local cFrame2 = CFrame.new()
local n6 = 0
local t4
local u96 = false
local now = tick()
local t5 = {}
local u99 = false
local t6 = {}
local n7 = 0
local u102 = false
local u103 = tick() + math.random(3, 7)
local n8 = 0
local n9 = 6
local n10 = 3
local n11 = 2147483648
local n12 = 5000000
local n13 = 3
local n14 = 7
local u111 = false
local n15 = 0
local n16 = 0
local n17 = 1
local u115 = false
local now2
local now3
local n18 = 30
local u119 = false
local u120
local connection
local t7 = {}
local u123 = false
local u124 = false
local UserId
local t8 = {}
local n19 = 0
local u128 = false
local t9 = {
	"AK47",
	"AR",
	"AUG",
	"DrumGun",
	"Flintlock",
	"Glock",
	"LMG",
	"P90",
	"Revolver",
	"Rifle",
	"SMG",
	"Silencer",
	"SilencerAR"
}

LocalPlayer.Character:WaitForChild("FULLY_LOADED_CHAR")
LocalPlayer:WaitForChild("Backpack")

if getgenv().ChatConnection ~= nil then
	for _, v in pairs(getgenv().ChatConnection) do
		if v.Disconnect then
			v:Disconnect()
		end
	end

	lib:Unload()
	table.clear(getgenv().ChatConnection)
end

getgenv().ChatConnection = {}
getgenv().MethodHooked = nil

local raycastParams = RaycastParams.new()

raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
raycastParams.FilterDescendantsInstances = { LocalPlayer.Character }

-- Values this script changes on the client are recorded once, so the exit command can put them back.
if type(getgenv().DahoodOriginals) ~= "table" then
	getgenv().DahoodOriginals = { FallenPartsDestroyHeight = Workspace.FallenPartsDestroyHeight, FFlags = {} }

	if getfflag then
		for _, flag in ipairs({ "S2PhysicsSenderRate", "NextGenReplicatorEnabledWrite4" }) do
			local okFlag, value = pcall(getfflag, flag)

			if okFlag and type(value) == "string" and value ~= "" then
				getgenv().DahoodOriginals.FFlags[flag] = value
			end
		end
	end
end

Workspace.FallenPartsDestroyHeight = (0/0)

if not isfolder("sniper bot") then
	makefolder("sniper bot")
end

if not isfile("sniper bot/whitelist.json") then
	writefile("sniper bot/whitelist.json", HttpService:JSONEncode(Whitelist))
end

local ScreenGui = Instance.new("ScreenGui")

ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = CoreGui

local TextLabel = Instance.new("TextLabel")

TextLabel.Size = UDim2.new(0, 300, 0, 100)
TextLabel.Position = UDim2.new(0.5, -150, 0.5, -50)
TextLabel.Text = "no target..."
TextLabel.Visible = false
TextLabel.ZIndex = 11
TextLabel.Font = Enum.Font.SourceSans
TextLabel.TextColor3 = Color3.new(1, 1, 1)
TextLabel.BackgroundTransparency = 1
TextLabel.TextScaled = false
TextLabel.TextSize = 15
TextLabel.Parent = ScreenGui

local Frame = Instance.new("Frame")

Frame.BackgroundColor3 = Color3.new(0, 0, 0)
Frame.Size = UDim2.new(1, 0, 1, 0)
Frame.Position = UDim2.new(0, 0, 0, 0)
Frame.Visible = false
Frame.Parent = ScreenGui
protectgui_(ScreenGui)

local t10 = {}

for _, player in pairs(Players:GetPlayers()) do
	if player.Name:lower() == Owner:lower() then
		u66 = player
	end
end

Raycasting = function(i, M)
	if not u68 or not u68.Character then
		return
	end

	local l = LocalPlayer.Character
	local Y = u68.Character

	if not l or not l:FindFirstChild("HumanoidRootPart") then
		return nil
	end

	local W = RaycastParams.new()

	W.FilterType = Enum.RaycastFilterType.Blacklist
	W.FilterDescendantsInstances = { l, Y }

	local Y = Workspace:Raycast(i, (M - i).Unit * (M - i).Magnitude, W)

	return Y and Y.Instance
end
Find_Item = function(p1)
	local v143 = p1:lower()
	local v144
	local huge = math.huge

	for _, child in pairs(Workspace.Ignored.Shop:GetChildren()) do
		if child.Name:lower():find(v143, 1, true) and child:FindFirstChild("Head") and child:FindFirstChildOfClass("ClickDetector") then
			local match = child.Name:match("%$(%d+)")
			local huge2 = tonumber(match) or math.huge

			if huge2 < huge then
				huge = huge2
				v144 = child
			end
		end
	end

	return v144
end
HighMediumArmor = Find_Item("[High-Medium Armor]")
NinjaMask = Find_Item("[Ninja Mask]")
OnCreateNotif = function(p2)
	local Frame2 = Instance.new("Frame")

	Frame2.Size = UDim2.new(0, 230, 0, 32)
	Frame2.AnchorPoint = Vector2.new(0.5, 1)
	Frame2.Position = UDim2.new(0.5, 0, 1, -150)
	Frame2.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
	Frame2.BackgroundTransparency = 1
	Frame2.BorderSizePixel = 0
	Frame2.ClipsDescendants = true
	Frame2.Visible = false
	Frame2.Parent = ScreenGui
	Instance.new("UICorner", Frame2).CornerRadius = UDim.new(1, 0)

	local UIStroke = Instance.new("UIStroke", Frame2)

	UIStroke.Thickness = 2
	UIStroke.Color = Color3.fromRGB(255, 255, 255)
	UIStroke.Transparency = 1

	local TextLabel2 = Instance.new("TextLabel", Frame2)

	TextLabel2.Size = UDim2.new(1, -10, 1, 0)
	TextLabel2.Position = UDim2.new(0, 5, 0, 0)
	TextLabel2.BackgroundTransparency = 1
	TextLabel2.TextColor3 = Color3.fromRGB(255, 255, 255)
	TextLabel2.Font = Enum.Font.Gotham
	TextLabel2.TextSize = 14
	TextLabel2.TextWrapped = true
	TextLabel2.TextYAlignment = Enum.TextYAlignment.Center
	TextLabel2.TextXAlignment = Enum.TextXAlignment.Center
	TextLabel2.Text = p2
	TextLabel2.TextTransparency = 1
	TextLabel2.ClipsDescendants = false

	return Frame2, UIStroke, TextLabel2
end
OnLapPosition = function()
	for k, v in pairs(t10) do
		TweenService:Create(v.Frame, TweenInfo.new(0.25, Enum.EasingStyle.Sine), {
			Position = UDim2.new(0.5, 0, 1, -150 - (k - 1) * 38)
		}):Play()
	end
end
Notify = function(p3, p4)
	local v155, v156, v157 = OnCreateNotif(p3)

	table.insert(t10, 1, {
		Frame = v155
	})
	OnLapPosition()
	v155.Position = UDim2.new(0.5, 0, 1, -170)
	v155.Size = UDim2.new(0, 210, 0, 28)
	v155.Visible = true
	TweenService:Create(v155, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 0.35,
		Size = UDim2.new(0, 230, 0, 32)
	}):Play()
	TweenService:Create(v156, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Transparency = 0.15
	}):Play()
	TweenService:Create(v157, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextTransparency = 0
	}):Play()
	task.delay(p4 or 2, function()
		TweenService:Create(v155, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1,
			Position = v155.Position + UDim2.new(0, 0, 0, 20),
			Size = UDim2.new(0, 210, 0, 28)
		}):Play()
		TweenService:Create(v156, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Transparency = 1
		}):Play()
		TweenService:Create(v157, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			TextTransparency = 1
		}):Play()
		task.delay(0.3, function()
			for i = #t10, 1, -1 do
				if t10[i].Frame == v155 then
					table.remove(t10, i)

					break
				end
			end

			v155:Destroy()
			OnLapPosition()
		end)
	end)
end

if u66 then
	Notify("Welcome, " .. u66.DisplayName, 5)
else
	Notify("Owner not found!, or the username invalid?", 30)
	Notify("Please check the user at \"getgenv().Owner\"", 30)
	Notify("And try execute again.", 30)
	Notify("Current Owner, " .. Owner, 30)
end

if not u66 then
	return
end

FetchBannedAccounts = function()
	local ok, result = pcall(function()
		return HttpService:JSONDecode((http_request or request)({
			Url = "https://raw.githubusercontent.com/XK5NG/XK5NG.github.io/refs/heads/main/Banned_Account.json",
			Method = "GET"
		}).Body)
	end)

	if ok then
		if result then
			t1 = result
			n8 = tick()
		end
	end
end
ReChat = function(i)
	BlockChat = false
	TextChatService.TextChannels.RBXGeneral:SendAsync(i)
	n2 = tick()
	BlockChat = true
end
Get_Player = function(i, a)
	if not i then
		return nil, "invalid"
	end

	local R = i:lower()
	local i = nil

	if R == "owner" then
		if a and LocalPlayer ~= u66 then
			return u66, nil
		else
			return nil, "invalid"
		end
	end

	for g, g in pairs(Players:GetPlayers()) do
		if g == LocalPlayer then
			continue
		end

		local W = (g == u66)

		if W and not a then
			continue
		end

		local y = (#R > 0 and g.Name:lower():sub(1, #R) == R)
		local a = (#R > 0 and g.DisplayName and g.DisplayName:lower():sub(1, #R) == R)

		if y or a then
			if not (W or g == LocalPlayer) then
				if not u91 and (table.find(Whitelist, g.UserId) or DhIsBot(g)) then
					return nil, "whitelist"
				elseif table.find(lib6, g.UserId) and not u128 and not u91 then
					return nil, "exclusive"
				end

				i = g

				break
			end
		end
	end

	return i, i and nil or "invalid"
end
GetPlayersInRange = function()
	local i = {}

	if not u66 or not u66.Character or not u66.Character:FindFirstChild("HumanoidRootPart") then
		return i
	end

	for R, R in pairs(Players:GetPlayers()) do
		if R ~= LocalPlayer and not DhIsProtected(R) and not table.find(t3, R.UserId) and not table.find(Whitelist, R.UserId) and not table.find(lib6, R.UserId) and R.Character and R.Character:FindFirstChild("HumanoidRootPart") and (not (R.Character:FindFirstChild("BodyEffects") and R.Character.BodyEffects:FindFirstChild("K.O") and R.Character.BodyEffects["K.O"].Value)) and not R.Character:FindFirstChild("GRABBING_CONSTRAINT") and (u66.Character.HumanoidRootPart.Position - R.Character.HumanoidRootPart.Position).Magnitude <= AuraRange and (not (R:FindFirstChild("DataFolder") and R.DataFolder:FindFirstChild("Information") and R.DataFolder.Information:FindFirstChild("Crew") and tonumber(R.DataFolder.Information.Crew.Value)) or tonumber(R.DataFolder.Information.Crew.Value) ~= CrewID) and not R.Character:FindFirstChildOfClass("ForceField") then
			table.insert(i, R)
		end
	end

	return i
end
Check = function(i)
	if not i or i == LocalPlayer or not i:IsA("Player") then
		return
	end

	if ModTable and ModTable[tostring(i.UserId)] then
		LocalPlayer:Kick(`a mod has joined your game | triggered by: {i.DisplayName} (@{i.Name}) | id: {i.UserId} | reason: matched`)

		return
	end

	-- AdminPanelAllowed is on every player and was false for all of them when measured. It is assumed to turn true for the
	-- game's admins (not seen yet), and it is watched because the game can set it after the join.
	local watched, isStaff = pcall(Dh.WatchStaff, i)

	if watched and isStaff then
		return
	end

	local Y = {}
	local W = true
	local M, l = pcall(i.IsInGroup, i, 10604500)

	if M and l then
		local M, l = pcall(i.GetRoleInGroup, i, 10604500)

		if M and l == "Roblox Verified" then
			W = false
		end
	end

	for M, l in pairs({ [10604500] = { name = "da hood verified", notifies = { "celebs", "roblox verified", "trades" } }, [17215700] = "stars staff", [8068202] = "da hood stars", [4698921] = { name = "da hood entertainment", minRank = 50, forbidden = { "owner", "admin", "devs", "monetization", "contributed", "moderators" } } }) do
		local O, y = pcall(i.IsInGroup, i, M)

		if O and y then
			local O, y = pcall(i.GetRoleInGroup, i, M)

			if O and y then
				if type(l) == "table" then
					if l.notifies and table.find(l.notifies, string.lower(y)) then
					end

					-- The admin role is spelled "ADMlN" in the group, so the name is folded first; the rank (50 and up) catches the rest.
					if l.forbidden and (table.find(l.forbidden, Dh.FoldRole(y)) or Dh.RankHit(i, M, l)) then
						table.insert(Y, `{l.name} - {y}`)
					end
				else
					table.insert(Y, `{l} - {y}`)
				end
			end
		end
	end

	if #Y > 0 and W then
		LocalPlayer:Kick(`a mod was on your game | triggered by: {i.DisplayName} (@{i.Name}) | id: {i.UserId} | reason: {table.concat(Y,"\x2C\u{20}")}`)
	end
end

local t11 = {}
local t12 = {}

Velocity = function(i)
	if i and i.Character and i.Character:FindFirstChild("HumanoidRootPart") then
		local Y = i.Character.HumanoidRootPart
		local W = tick()

		if not t12[i] then
			t12[i] = { LastPosition = Y.Position, LastTime = W, Smoothed = Vector3.zero }

			return Vector3.zero
		end

		local M = t12[i]
		local i = W - M.LastTime

		if i <= 0 then
			return M.Smoothed
		end

		local _ = (Y.Position - M.LastPosition) / i

		M.Smoothed = M.Smoothed:Lerp(_, 0.3)
		M.LastPosition = Y.Position
		M.LastTime = W

		return M.Smoothed
	end
end
ZeroVelocity = function(p5)
	if p5.Velocity.Magnitude > 0 then
		p5.Velocity = Vector3.zero
		p5.AssemblyLinearVelocity = Vector3.zero
		p5.AssemblyAngularVelocity = Vector3.zero
	elseif p5.AssemblyLinearVelocity.Magnitude > 0 then
		p5.Velocity = Vector3.zero
		p5.AssemblyLinearVelocity = Vector3.zero
		p5.AssemblyAngularVelocity = Vector3.zero

		return
	elseif p5.AssemblyAngularVelocity.Magnitude > 0 then
		p5.Velocity = Vector3.zero
		p5.AssemblyLinearVelocity = Vector3.zero
		p5.AssemblyAngularVelocity = Vector3.zero

		return
	end
end
IsWhitelisted = function(p6)
	return table.find(Whitelist, p6.UserId) ~= nil
end
-- Command bus, bot side. Commands typed into the owner's ; command bar arrive
-- through a file in the executor workspace (dahood_bus/cmd.json) instead of
-- Roblox chat. Replies go back through this bot's status file
-- (dahood_bus/bot_<name>_<kind>.json), which the bar shows. Same folder and
-- file format as command-bar.lua.
DahoodBus = (function(botKind)
	local HttpService = game:GetService("HttpService")
	local Players = game:GetService("Players")
	local genv = getgenv()

	local DIR = "dahood_bus"
	local CMD_FILE = DIR .. "/cmd.json"
	local POLL_INTERVAL = 0.1
	local HEARTBEAT_INTERVAL = 1
	local MAX_COMMAND_AGE = 30 -- seconds; a command older than this is dropped, not run late
	local MAX_REPLIES = 8

	local botName = Players.LocalPlayer.Name
	local botFile = DIR .. "/bot_" .. string.lower(botName) .. "_" .. botKind .. ".json"
	local tokenKey = "__DahoodBusToken_" .. botKind

	-- A newer copy of this bot replaces the older copy's poll loop.
	local token = {}
	genv[tokenKey] = token

	local bus = {}
	local listeners = {}
	local replies = {}
	local replyCount = 0
	local lastId = 0
	local started = false

	local function ownerKey()
		local owner = genv.Owner

		if type(owner) == "string" then
			return string.lower(owner)
		end
	end

	-- nil when the file is missing, half-written or not ours; the next poll retries.
	local function readCommandFile()
		if not isfile(CMD_FILE) then
			return nil
		end

		local okRead, raw = pcall(readfile, CMD_FILE)

		if not okRead then
			return nil
		end

		local okJson, data = pcall(function()
			return HttpService:JSONDecode(raw)
		end)

		if not okJson or type(data) ~= "table" or data.v ~= 1 or type(data.cmds) ~= "table" then
			return nil
		end

		return data
	end

	-- Small switches this bot shows the bar through its status file (f.pose: "write my owner position file").
	local flags = {}

	local function writeStatus()
		-- A copy that was replaced or has exited must not rewrite the status file.
		if genv[tokenKey] ~= token then
			return
		end

		pcall(function()
			if not isfolder(DIR) then
				makefolder(DIR)
			end

			writefile(botFile, HttpService:JSONEncode({
				v = 1,
				bot = botName,
				kind = botKind,
				owner = ownerKey(),
				t = os.time(),
				n = replyCount,
				msgs = replies,
				f = flags
			}))
		end)
	end

	local function poll()
		local data = readCommandFile()

		if not data or data.owner ~= ownerKey() then
			return
		end

		for _, command in ipairs(data.cmds) do
			local id = tonumber(command.id)

			if id and id > lastId and type(command.text) == "string" then
				lastId = id

				if os.time() - (tonumber(command.ts) or 0) <= MAX_COMMAND_AGE then
					for _, listener in ipairs(table.clone(listeners)) do
						if listener.Connected then
							task.spawn(listener.fn, command.text)
						end
					end
				end
			end
		end
	end

	local function start()
		started = true

		-- Commands already in the file when this bot starts belong to an earlier session.
		local data = readCommandFile()

		if data then
			for _, command in ipairs(data.cmds) do
				lastId = math.max(lastId, tonumber(command.id) or 0)
			end
		end

		task.spawn(function()
			local nextBeat = 0

			while genv[tokenKey] == token do
				pcall(poll)

				if os.clock() >= nextBeat then
					nextBeat = os.clock() + HEARTBEAT_INTERVAL
					writeStatus()
				end

				task.wait(POLL_INTERVAL)
			end
		end)
	end

	-- fn(text) runs for every command the owner sends. The returned object has
	-- :Disconnect() and .Connected, like a signal connection.
	function bus.Listen(fn)
		local listener = { fn = fn, Connected = true }

		function listener:Disconnect()
			self.Connected = false

			local index = table.find(listeners, self)

			if index then
				table.remove(listeners, index)
			end
		end

		table.insert(listeners, listener)

		if not started then
			start()
		end

		return listener
	end

	-- A reply for the owner's bar (this replaces saying it in chat).
	function bus.Reply(text)
		replyCount += 1
		table.insert(replies, { n = replyCount, t = tostring(text) })

		while #replies > MAX_REPLIES do
			table.remove(replies, 1)
		end

		writeStatus()
	end

	-- True when the text the owner typed names the registered command. A command registered as "Summon!" also
	-- answers to "summon": the trailing "!" is optional when typing. Any case on both sides.
	function bus.Matches(typed, name)
		typed = string.lower(typed)
		name = string.lower(name)

		if typed == name then
			return true
		end

		return #name > 1 and string.sub(name, -1) == "!" and typed == string.sub(name, 1, -2)
	end

	-- Sets one of the switches above; the status file is rewritten at once when the value changes.
	function bus.Flag(key, value)
		if flags[key] ~= value then
			flags[key] = value

			if started then
				writeStatus()
			end
		end
	end

	-- True while this copy of the bot is the newest one (a re-execution or the exit command replaces the token).
	function bus.Alive()
		return genv[tokenKey] == token
	end

	-- The other bots of this owner of the given kind ("sniper" or "stand") that report in through the bus folder
	-- right now (fresh status file), as { name = ..., flags = <the switches they show, see bus.Flag> }.
	local function scanPeers(kind)
		local peers = {}

		if type(listfiles) ~= "function" or not isfolder(DIR) then
			return peers
		end

		local mine = ownerKey()
		local okList, files = pcall(listfiles, DIR)

		if not okList or type(files) ~= "table" then
			return peers
		end

		for _, path in ipairs(files) do
			local base = string.match(path, "[^/\\]+$") or path

			if string.match(base, "^bot_.+_" .. kind .. "%.json$") then
				local okRead, raw = pcall(readfile, path)
				local okJson, data = false, nil

				if okRead then
					okJson, data = pcall(function()
						return HttpService:JSONDecode(raw)
					end)
				end

				if okJson and type(data) == "table" and data.owner == mine and data.kind == kind
					and type(data.bot) == "string" and data.bot ~= botName
					and math.abs(os.time() - (tonumber(data.t) or 0)) <= 6 then
					table.insert(peers, { name = data.bot, flags = type(data.f) == "table" and data.f or {} })
				end
			end
		end

		return peers
	end

	-- Names of those bots. Used for the circle formation and for the bots' own whitelist.
	function bus.Peers(kind)
		local names = {}

		for _, peer in ipairs(scanPeers(kind)) do
			table.insert(names, peer.name)
		end

		return names
	end

	-- The same bots with their switches: the sentry asks who can take a job right now (f.sr).
	function bus.PeerFlags(kind)
		return scanPeers(kind)
	end

	-- Sentry claims: one small file per offender, dahood_bus/sentry_<user id>.json, written by the bot that takes the
	-- offender. "hb" is renewed every second while it works on the job, "done" marks a finished job. Times are unix
	-- milliseconds, the same clock on every client of this computer.
	local function claimPath(userId)
		return DIR .. "/sentry_" .. tostring(userId) .. ".json"
	end

	-- Every claim of this owner that can be read, as { o = offender user id, name, bot, t, hb, done }.
	function bus.Claims()
		local claims = {}

		if type(listfiles) ~= "function" or not isfolder(DIR) then
			return claims
		end

		local mine = ownerKey()
		local okList, files = pcall(listfiles, DIR)

		if not okList or type(files) ~= "table" then
			return claims
		end

		for _, path in ipairs(files) do
			local base = string.match(path, "[^/\\]+$") or path

			if string.match(base, "^sentry_%d+%.json$") then
				local okRead, raw = pcall(readfile, path)
				local okJson, data = false, nil

				if okRead then
					okJson, data = pcall(function()
						return HttpService:JSONDecode(raw)
					end)
				end

				if okJson and type(data) == "table" and data.v == 1 and data.owner == mine and type(data.o) == "number"
					and type(data.bot) == "string" and type(data.hb) == "number" then
					table.insert(claims, {
						o = data.o,
						name = tostring(data.name),
						bot = data.bot,
						t = tonumber(data.t) or data.hb,
						hb = data.hb,
						done = data.done == true
					})
				end
			end
		end

		return claims
	end

	-- Writes this bot's claim on an offender: { o, name, t, hb, done }. false when the file could not be written.
	function bus.ClaimWrite(claim)
		return (pcall(function()
			if not isfolder(DIR) then
				makefolder(DIR)
			end

			writefile(claimPath(claim.o), HttpService:JSONEncode({
				v = 1,
				owner = ownerKey(),
				o = claim.o,
				name = claim.name,
				bot = botName,
				t = claim.t,
				hb = claim.hb,
				done = claim.done == true or nil
			}))
		end))
	end

	function bus.ClaimDrop(userId)
		pcall(function()
			local path = claimPath(userId)

			if isfile(path) then
				delfile(path)
			end
		end)
	end

	-- Ends this bot's poll loop and removes its status file, so the bar stops counting it. Yields briefly, so call it
	-- from its own thread.
	function bus.Quit()
		if genv[tokenKey] == token then
			genv[tokenKey] = nil
		end

		task.wait(0.4)

		pcall(function()
			if isfile(botFile) then
				delfile(botFile)
			end
		end)
	end

	-- The command list this bot publishes for the bar (autofill and help): dahood_bus/cmds_<kind>.json.
	-- Every registration calls bus.Note; the file is written once the registrations are done.
	local catalog = {}
	local catalogSeen = {}

	-- commandType: "basic" (no arguments), "target" (player names) or "args" (anything else).
	-- takesPlayer marks an "args" command that also accepts a player name.
	function bus.Note(commandType, name, takesPlayer)
		local key = commandType .. ":" .. string.lower(name)

		if catalogSeen[key] then
			return
		end

		catalogSeen[key] = true
		table.insert(catalog, { n = name, k = commandType, p = (commandType == "target" or takesPlayer == true) or nil })
	end

	-- Set by the bot: returns the emotes it accepts as a list of { n = name, id = "...", k = "emote" or "anim" }.
	bus.Emotes = nil

	function bus.PublishCatalog()
		pcall(function()
			if not isfolder(DIR) then
				makefolder(DIR)
			end

			writefile(DIR .. "/cmds_" .. botKind .. ".json", HttpService:JSONEncode({
				v = 1,
				kind = botKind,
				t = os.time(),
				cmds = catalog,
				emotes = type(bus.Emotes) == "function" and bus.Emotes() or nil
			}))
		end)
	end

	return bus
end)("sniper")

BotReply = DahoodBus.Reply

-- Bots of this owner ---------------------------------------------------------------------------------------------
-- The other bots (sniper and stand accounts that report through the bus folder) are known by name from their status
-- files. They are protected like the owner: the aura, the attack commands and the sentry leave them alone, and
-- both whitelists always contain them.

-- Lowercase names of the other bots.
DhBotNames = {}
-- Every sniper bot's name, this one included, sorted: all bots agree on who stands where on the ring.
DhRoster = { LocalPlayer.Name }

DhRefreshBots = function()
	local names = {}
	local roster = { LocalPlayer.Name }

	for _, name in ipairs(DahoodBus.Peers("sniper")) do
		names[string.lower(name)] = true
		table.insert(roster, name)
	end

	for _, name in ipairs(DahoodBus.Peers("stand")) do
		names[string.lower(name)] = true
	end

	table.sort(roster, function(a, b)
		return string.lower(a) < string.lower(b)
	end)

	DhBotNames = names
	DhRoster = roster
end

DhIsBot = function(player)
	return player ~= nil and player ~= LocalPlayer and DhBotNames[string.lower(player.Name)] == true
end

-- The owner, this bot and every other bot.
DhIsProtected = function(player)
	return player ~= nil and (player == u66 or player == LocalPlayer or DhIsBot(player))
end

-- Puts the owner and the bots on the normal whitelist and on the aura whitelist, by user id.
DhSyncWhitelists = function()
	local ids = {}

	if u66 then
		table.insert(ids, u66.UserId)
	end

	for _, player in ipairs(Players:GetPlayers()) do
		if DhIsBot(player) then
			table.insert(ids, player.UserId)
		end
	end

	for _, id in ipairs(ids) do
		if not table.find(Whitelist, id) then
			table.insert(Whitelist, id)
		end

		if not table.find(t3, id) then
			table.insert(t3, id)
		end
	end
end

task.spawn(function()
	while DahoodBus.Alive() do
		pcall(DhRefreshBots)
		pcall(DhSyncWhitelists)
		task.wait(1)
	end
end)

-- The owner's real position, read from the file the bar writes (see Dh.Pose). Roblox shows the owner to a bot about
-- 0.36 s late (timestamps compared across five clients on one computer); the file, written on the owner's client
-- about 30 times a second while a bot follows, is a few milliseconds old. Returns the position carried forward by the
-- age of the sample, the look direction and the flat velocity; nil when the file is missing, not the owner's or older
-- than 0.4 s, and the caller then falls back to the character Roblox replicates.
-- File format, one line: <owner name in lower case>|<unix milliseconds>|x|y|z|lookX|lookZ|E
DhPose = { path = "dahood_bus/owner_pose.txt", readAt = 0, stamp = 0, position = nil, look = nil, velocity = Vector3.zero }

DhOwnerPose = function()
	local pose = DhPose

	if not Dh.Pose or typeof(readfile) ~= "function" then
		return nil
	end

	local clock = os.clock()

	-- The file changes 30 times a second; looking at it more often than every 12 ms gains nothing.
	if clock - pose.readAt >= 0.012 then
		pose.readAt = clock

		local ok, text = pcall(readfile, pose.path)
		local name, stamp, x, y, z, lookX, lookZ

		if ok and type(text) == "string" then
			name, stamp, x, y, z, lookX, lookZ = string.match(text, "^([^|]+)|(%d+)|(%-?[%d%.]+)|(%-?[%d%.]+)|(%-?[%d%.]+)|(%-?[%d%.]+)|(%-?[%d%.]+)|E")
		end

		stamp, x, y, z, lookX, lookZ = tonumber(stamp), tonumber(x), tonumber(y), tonumber(z), tonumber(lookX), tonumber(lookZ)

		-- A half-written file does not match the pattern and is skipped; the next read gets the next sample.
		if name and stamp and x and y and z and lookX and lookZ and name == string.lower(tostring(getgenv().Owner))
			and stamp > pose.stamp and math.abs(x) < 1e6 and math.abs(y) < 1e6 and math.abs(z) < 1e6 then
			local position = Vector3.new(x, y, z)

			if pose.position and pose.stamp > 0 then
				local dt = (stamp - pose.stamp) / 1000

				if dt >= 0.004 and dt <= 0.3 then
					local flat = Vector3.new(position.X - pose.position.X, 0, position.Z - pose.position.Z) / dt

					-- A jump of the owner (a teleport) is no speed to aim ahead with.
					if flat.Magnitude > 200 then
						flat = Vector3.zero
					end

					pose.velocity = pose.velocity:Lerp(flat, 1 - math.exp(-dt / 0.05))
				else
					pose.velocity = Vector3.zero
				end
			end

			pose.position = position
			pose.look = Vector3.new(lookX, 0, lookZ)
			pose.stamp = stamp
		end
	end

	if not pose.position then
		return nil
	end

	local age = (DateTime.now().UnixTimestampMillis - pose.stamp) / 1000

	if age > 0.4 or age < -0.3 then
		return nil
	end

	return pose.position + pose.velocity * math.max(age, 0), pose.look, pose.velocity
end

-- Where this bot stands behind `center` (a player). Nobody stands in front: the bots take rows behind the person,
-- Dh.Columns side by side (two by default), every further row Dh.Spacing studs behind the one before. With four
-- bots that is two at the back left and right, and two more behind those. The bot looks the way the person looks.
-- Only the person's heading is used, never their tilt. position and look replace the character's own when given
-- (the owner's real position from DhOwnerPose).
DhSlotCFrame = function(center, position, look)
	if not position then
		local root = center and center.Character and center.Character:FindFirstChild("HumanoidRootPart")

		if not root then
			return nil
		end

		position = root.Position
		look = root.CFrame.LookVector
	end

	local index = 0

	for position, name in ipairs(DhRoster) do
		if name == LocalPlayer.Name then
			index = position - 1

			break
		end
	end

	-- A roster that does not list this bot yet (the status files are not read) counts as this bot alone.
	local count = math.max(#DhRoster, index + 1)
	local columns = math.min(Dh.Columns, count)
	local row = math.floor(index / columns)
	local column = index % columns
	local inRow = math.min(columns, count - row * columns)
	local side = (column - (inRow - 1) / 2) * Dh.Spacing
	local back = Dh.Radius + row * Dh.Spacing
	local yaw = math.atan2(-look.X, -look.Z)
	local frame = CFrame.new(position) * CFrame.Angles(0, yaw, 0)

	return CFrame.new((frame * CFrame.new(side, 0, back)).Position) * CFrame.Angles(0, yaw, 0)
end

-- The place behind `person`. The owner's comes from the pose file while it is fresh.
DhSlotFor = function(person)
	if person == u66 then
		local position, look = DhOwnerPose()

		if position then
			return DhSlotCFrame(person, position, look)
		end
	end

	return DhSlotCFrame(person)
end

-- Follow mode (the ss command): the bots take their rows behind the owner, or behind the player named, glide along
-- with them and do the chosen emote all the time.
DhFollow = { on = false, who = nil }

-- Emotes. What the bots do all the time after ss and after the emote command: a catalog emote, which the Roblox
-- client plays with Humanoid:PlayEmoteAndGetAnimTrackById (measured on all four test bots: id 131108940793568, named
-- "xaviersobased" in the catalog, returns the track of animation 113330127557317, 2.97 s, looped), or one of the
-- looping animations of the Floss! ... Griddy! commands, which the Real Time loop keeps playing through u87.
-- current is the chosen emote ({ kind = "emote" or "anim", id, name }), keep says the bot must stay on it.
DhEmote = { track = nil, humanoid = nil, locked = nil, pending = false, failures = 0, failedAt = 0, reported = nil, keep = false, current = nil, checkAt = 0, names = {} }

-- The same ids as the Floss! ... Griddy! commands.
DhEmoteAnims = {
	{ "floss", "10714340543" },
	{ "inv", "112119483472206" },
	{ "haunt", "109671265276628" },
	{ "float", "115030690266962" },
	{ "coin", "126089616698248" },
	{ "zen", "84142882991840" },
	{ "lay", "91029375774220" },
	{ "beat", "122639636262924" },
	{ "griddy", "121966805049108" },
}

-- Braces mark the part of a bar reply that is an emote name (the bar shows it in blue), so none may be in the name.
DhEmoteClean = function(name)
	return (string.gsub(tostring(name), "[{}]", ""))
end

DhEmoteLabel = function(kind, id)
	local known = DhEmote.names[tostring(id)]

	if known then
		return known
	end

	return (kind == "anim" and "animation " or "emote ") .. tostring(id)
end

-- The catalog name of an emote id ("xaviersobased" for the default one), fetched once.
DhEmoteLookup = function(id)
	local key = tostring(id)

	if DhEmote.names[key] ~= nil then
		return
	end

	DhEmote.names[key] = false

	task.spawn(function()
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(tonumber(id))
		end)

		if ok and type(info) == "table" and type(info.Name) == "string" and info.Name ~= "" then
			DhEmote.names[key] = DhEmoteClean(info.Name)

			if DhEmote.current and tostring(DhEmote.current.id) == key and DhEmote.current.kind == "emote" then
				DhEmote.current.name = DhEmote.names[key]
			end

			if DhEmoteNamesChanged then
				DhEmoteNamesChanged()
			end
		else
			DhEmote.names[key] = nil
		end
	end)
end

-- The emote ss uses when none was chosen: the FollowEmote setting (false = none).
DhEmoteDefault = function()
	if not Dh.FollowEmote then
		return nil
	end

	return { kind = "emote", id = tonumber(Dh.FollowEmote), name = DhEmoteLabel("emote", Dh.FollowEmote), default = true }
end

-- Every emote that has a name: the default one, the named animations, Custom when the setting has an animation.
DhEmoteChoices = function()
	local list = {}
	local default = DhEmoteDefault()

	if default then
		table.insert(list, default)
	end

	for _, pair in ipairs(DhEmoteAnims) do
		table.insert(list, { kind = "anim", id = pair[2], name = pair[1] })
	end

	if CustomAnimation then
		table.insert(list, { kind = "anim", id = tostring(CustomAnimation), name = "custom" })
	end

	return list
end

DahoodBus.Emotes = function()
	local list = {}

	for _, choice in ipairs(DhEmoteChoices()) do
		table.insert(list, { n = DhEmoteClean(choice.name), id = tostring(choice.id), k = choice.kind })
	end

	return list
end

-- Set when the catalog has been published once; after that a name that arrives late (the catalog name of the default
-- emote is fetched from Roblox) is published again.
DhCatalogReady = false

DhEmoteNamesChanged = function()
	if DhCatalogReady then
		DahoodBus.PublishCatalog()
	end
end

-- "griddy", "xavier" (the start of a name), "131108940793568" (a catalog emote id), "anim 121966805049108" (a raw
-- animation id), "default". nil when nothing fits.
DhEmoteFind = function(text)
	local wanted = string.lower((string.gsub(text, "^%s*(.-)%s*$", "%1")))

	if wanted == "" then
		return nil
	end

	local rawAnimation = string.match(wanted, "^anim%s+(%d+)$")

	if rawAnimation then
		return { kind = "anim", id = rawAnimation, name = "animation " .. rawAnimation }
	end

	if string.match(wanted, "^%d+$") then
		DhEmoteLookup(wanted)

		return { kind = "emote", id = tonumber(wanted), name = DhEmoteLabel("emote", wanted) }
	end

	local choices = DhEmoteChoices()

	if wanted == "default" or wanted == "reset" then
		return DhEmoteDefault()
	end

	for _, choice in ipairs(choices) do
		if string.lower(choice.name) == wanted then
			return choice
		end
	end

	for _, choice in ipairs(choices) do
		if string.sub(string.lower(choice.name), 1, #wanted) == wanted then
			return choice
		end
	end

	return nil
end

-- Stops what the emote started: the catalog emote's track, or the looping animation it put into u87.
DhEmoteOff = function()
	local track = DhEmote.track

	DhEmote.track = nil

	if track then
		pcall(function()
			track:Stop(0.15)
		end)
	end

	local current = DhEmote.current

	if current and current.kind == "anim" and u87 == current.id then
		local id = u87

		u87 = nil
		pcall(AnimStop, id)
	end
end

-- Falling (the bot glides off a ledge) or climbing (it brushes a truss) makes the game's animate script swap the emote
-- for its fall or climb animation, and Humanoid:PlayEmote fails for as long as the state lasts (measured on two bots:
-- Climbing, then Freefall for 0.9 s, and the emote stayed away). While a catalog emote is kept, those two states are
-- switched off on the bot's humanoid; this gives them back.
DhEmoteUnlock = function()
	local locked = DhEmote.locked

	DhEmote.locked = nil

	if locked and locked.Parent then
		pcall(function()
			locked:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
			locked:SetStateEnabled(Enum.HumanoidStateType.Climbing, true)
		end)
	end
end

-- Any other command ends the emote (like it ends the follow mode); the emote command and ss start it again.
DhEmoteStop = function()
	DhEmote.keep = false
	DhEmoteOff()
	DhEmoteUnlock()
end

-- Makes `entry` the emote and keeps the bot on it.
DhEmoteSet = function(entry)
	DhEmoteOff()

	DhEmote.current = entry
	DhEmote.keep = true
	DhEmote.failures = 0

	if entry.kind == "anim" then
		-- The Real Time loop plays u87 on a loop and plays it again whenever it stops.
		u87 = entry.id
	elseif entry.kind == "emote" then
		DhEmoteLookup(entry.id)
	end
end

-- ss: stay on the chosen emote, or on the default one.
DhEmoteStart = function()
	local current = DhEmote.current or DhEmoteDefault()

	if current then
		DhEmoteSet(current)
	end
end

DhFollowEmoteOn = function(humanoid)
	local current = DhEmote.current

	if DhEmote.track or DhEmote.pending or not current or current.kind ~= "emote" then
		return
	end

	-- After three failures in a row it waits two seconds and tries again.
	if DhEmote.failures >= 3 then
		if os.clock() - DhEmote.failedAt < 2 then
			return
		end

		DhEmote.failures = 0
	end

	DhEmote.pending = true

	task.spawn(function()
		local ok, played, track = pcall(function()
			return humanoid:PlayEmoteAndGetAnimTrackById(tonumber(current.id))
		end)

		DhEmote.pending = false

		if ok and played and typeof(track) == "Instance" and track:IsA("AnimationTrack") then
			-- Above the tool animation the game plays while a gun is equipped (the Stepped loop sets that one to Action3).
			track.Priority = Enum.AnimationPriority.Action4
			DhEmote.track = track
			DhEmote.humanoid = humanoid
			DhEmote.failures = 0
		else
			-- Only a refusal while the humanoid stands counts. While it falls, climbs or gets up, the call is simply
			-- made again at the next tick.
			local state = humanoid.Parent and humanoid:GetState()

			if state == Enum.HumanoidStateType.Running or state == Enum.HumanoidStateType.RunningNoPhysics
				or state == Enum.HumanoidStateType.Landed or state == Enum.HumanoidStateType.None then
				DhEmote.failures += 1
				DhEmote.failedAt = os.clock()

				if DhEmote.failures == 3 and DhEmote.reported ~= tostring(current.id) then
					DhEmote.reported = tostring(current.id)
					BotReply("emote: " .. tostring(current.id) .. " does not play on " .. LocalPlayer.Name)
				end
			end
		end
	end)
end

DhFollowStop = function()
	DhFollow.on = false
	DhFollow.who = nil
	DhEmoteStop()
	DahoodBus.Flag("pose", nil)
end

-- Finds a player by the start of their name or display name (an exact name wins). Never this bot.
DhFindPlayer = function(text)
	local wanted = string.lower(text)

	if wanted == "" then
		return nil
	end

	if wanted == "owner" or wanted == "me" then
		return u66
	end

	local partial

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			local name = string.lower(player.Name)
			local display = string.lower(player.DisplayName)

			if name == wanted or display == wanted then
				return player
			end

			if not partial and (string.sub(name, 1, #wanted) == wanted or string.sub(display, 1, #wanted) == wanted) then
				partial = player
			end
		end
	end

	return partial
end

-- Loop stomp (the ls command) and the sentry's work list.
DhLS = false
DhSentry = { on = false, stomp = false, active = false, polledAt = 0, queue = {}, last = {}, pending = {} }

-- Some answers are the same on every bot. Only the first bot of the roster says them, so the bar shows one line.
DhLeadReply = function(text)
	if DhRoster[1] == LocalPlayer.Name then
		BotReply(text)
	end
end

-- Commands come from the owner's ; bar through DahoodBus, not TextChatService.
BusMessage = {}

function BusMessage:Connect(fn)
	return DahoodBus.Listen(function(text)
		if u66 then
			fn({ Text = text, TextSource = { UserId = u66.UserId } })
		end
	end)
end

Create = function(i, l, O)
	l = l or function()
	end
	DahoodBus.Note("basic", i)
	table.insert(getgenv().ChatConnection, BusMessage:Connect(function(Y)
		if u66 and Y.TextSource then
			local y = Players:GetPlayerByUserId(Y.TextSource.UserId)

			if not y then
				return
			end

			local M = (Y.TextSource.UserId == u66.UserId)
			local _ = IsWhitelisted(y)
			local a = t1[y.Name:lower()] == true

			if not (M or _ or a) then
				return
			end

			if O and not (M or a) then
				return
			end

			if DahoodBus.Matches(Y.Text, i) then
				local ok, err = pcall(l, y)

				if not ok then
					warn(err)
					BotReply("error in " .. i .. ": " .. tostring(err))
				end
			end
		end
	end))
end
-- Target commands that manage lists instead of attacking. Their names are not targets and may be whitelisted players.
DhListCommands = { whitelist = true, unwhitelist = true, auraw = true, unauraw = true, unaurar = true }
-- Target commands that do something useful when no name is typed.
DhEmptyListCommands = { auraw = true }
CreateTargetAbility = function(i, R, g)
	R = R or function()
	end
	DahoodBus.Note("target", i)
	table.insert(getgenv().ChatConnection, BusMessage:Connect(function(_)
		if u66 and _.TextSource then
			local g = Players:GetPlayerByUserId(_.TextSource.UserId)

			if not g then
				return
			end

			local y = (_.TextSource.UserId == u66.UserId)
			local D = IsWhitelisted(g)
			local V = t1[g.Name:lower()] == true

			if not (y or D or V) then
				return
			end

			local l = _.Text:split(" ")
			local _ = CustomPrefix == "!" and (i .. "!") or (CustomPrefix .. i)

			-- "K! name" and plain "k name" both work.
			if l[1]:lower() == _:lower() or l[1]:lower() == i:lower() then
				local _ = table.concat(l, " ", 2)

				-- No name typed: nothing to aim at, so stay silent. This also keeps "s" (summon) from answering for the
				-- stomp command when both use the letter S. A few commands take an empty list on purpose.
				if not _:match("%S") then
					if DhEmptyListCommands[i:lower()] then
						local ok, err = pcall(R, {}, g)

						if not ok then
							warn(err)
							BotReply("error in " .. i .. ": " .. tostring(err))
						end
					end

					return
				end

				local W = _:split(",")
				local _, l = {}, {}

				u91 = DhListCommands[i:lower()] == true

				for i = 1, #W do
					local a = W[i]:gsub("^%s*(.-)%s*$", "%1")
					local i = V and not D and not y
					local W, y = Get_Player(a, i)

					if W and W ~= LocalPlayer then
						table.insert(_, W)
					elseif y == "invalid" or W == u66 then
						table.insert(l, a)
					elseif y == "whitelist" then
						BotReply("Can't attack whitelist member(s).")
					elseif y == "exclusive" then
						BotReply("Can't attack exclusive member(s).")
					end
				end

				if #_ > 0 then
					-- The whitelist commands name players too, but they are not targets: they must not replace the
					-- list the attack loops are working through.
					if not u91 then
						u67 = _
					end

					local ok, err = pcall(R, _, g)

					if not ok then
						warn(err)
						BotReply("error in " .. i .. ": " .. tostring(err))
					end
				end

				if #l > 0 then
					local i = {}

					for _, _ in pairs(l) do
						table.insert(i, _)
					end

					if #i > 0 then
						BotReply("Invalid Target(s): " .. table.concat(i, ", "))
					end
				end
			end
		end
	end))
end
CreateThings = function(i, l, O, takesPlayer)
	l = l or function()
	end

	if type(i) == "table" then
		for _, name in ipairs(i) do
			DahoodBus.Note("args", name, takesPlayer)
		end
	else
		DahoodBus.Note("args", i, takesPlayer)
	end

	table.insert(getgenv().ChatConnection, BusMessage:Connect(function(W)
		if u66 and W.TextSource then
			local y = Players:GetPlayerByUserId(W.TextSource.UserId)

			if not y then
				return
			end

			local Y = (W.TextSource.UserId == u66.UserId)
			local _ = IsWhitelisted(y)
			local a = t1[y.Name:lower()] == true

			if not (Y or _ or a) then
				return
			end

			if O and not (Y or a) then
				return
			end

			local _ = W.Text:split(" ")
			local Y = _[1]:lower()
			local W = false

			if type(i) == "table" then
				for M, M in pairs(i) do
					if DahoodBus.Matches(Y, M) then
						W = true

						break
					end
				end
			else
				if DahoodBus.Matches(Y, i) then
					W = true
				end
			end

			if W then
				local i = {}

				for Y, W in pairs(_) do
					if Y > 1 then
						table.insert(i, W)
					end
				end

				local ok, err = pcall(l, i, y)

				if not ok then
					warn(err)
					BotReply("error in " .. Y .. ": " .. tostring(err))
				end
			end
		end
	end))
end
Reset = function()
	lib:ChangeState(15)
end
Stop = function()
	if u99 then
		u99 = false
	end

	if u74 then
		u74 = false
	end

	if u124 then
		u124 = false
	end

	if u123 then
		u123 = false
	end

	if u83 then
		u83 = false
	end

	if u79 then
		u79 = false
	end

	if u75 then
		u75 = false
	end

	if u76 then
		u76 = false
	end

	if u77 then
		u77 = false
	end

	if u78 then
		u78 = false
	end

	if u81 then
		u81 = false
	end

	if DhFollow.on then
		DhFollowStop()
	end

	-- The emote command keeps a bot on its emote without the follow mode: any other command ends that too.
	if DhEmote.keep then
		DhEmoteStop()
	end

	DhLS = false

	-- Every other command ends the sentry's work too, and the bar is told which offenders were dropped; the claims this
	-- bot holds go back to the other bots.
	if DhSentryClear then
		pcall(DhSentryClear, "a command took the bot")
	else
		table.clear(DhSentry.queue)
	end

	if u68 and u67 then
		u68 = nil
		table.clear(u67)
	end
end
MoveTo = function(i)
	if not (LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character:FindFirstChild("Head") and LocalPlayer.Character:FindFirstChild("LowerTorso") and LocalPlayer.Character:FindFirstChild("BodyEffects") and LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") and LocalPlayer.Character:FindFirstChild("FULLY_LOADED_CHAR")) or (lib:Is_KO(LocalPlayer) and lib:Is_KO(LocalPlayer).Value) then
		return
	end

	local W

	if typeof(i) == "Vector3" then
		W = CFrame.new(i)
	elseif typeof(i) == "CFrame" then
		W = i
	else
		error("MoveTo: Expected Vector3 or CFrame")
	end

	if CSync then
		task.spawn(function()
			pcall(function()
				task.wait()

				if t2[2] then
					return
				end

				t2[2] = true

				local M = LocalPlayer.Character.HumanoidRootPart

				t2[1] = M.CFrame
				M.CFrame = i
				RunService.RenderStepped:Wait()
				M.CFrame = t2[1]
			end)
		end)
	else
		LocalPlayer.Character:FindFirstChild("HumanoidRootPart").CFrame = W
	end
end
ShootGun = function(i)
	if not (LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character:FindFirstChild("Head") and LocalPlayer.Character:FindFirstChild("LowerTorso") and LocalPlayer.Character:FindFirstChild("BodyEffects") and LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") and LocalPlayer.Character:FindFirstChild("FULLY_LOADED_CHAR")) or (lib:Is_KO(LocalPlayer) and lib:Is_KO(LocalPlayer).Value) then
		return
	end

	local W = LocalPlayer.Character:GetChildren()

	if not (u124 or u123) then
		if i and i:FindFirstChild("Head") then
			for _ = 1, #W do
				local l = W[_]

				-- One ShootGun per frame and tool was far above what the game's own client sends. The governor lets a tool
				-- fire at its own cadence, and the raycast scan below only runs when it does.
				if not (l:IsA("Tool") and l:FindFirstChild("Handle") and Dh.SafeFire(l)) then
					continue
				end

				task.spawn(function()
					if l:IsA("Tool") and l:FindFirstChild("Handle") then
						if tick() - n6 < 0.01 and t4 then
							MainEvent:FireServer("ShootGun", l.Handle, t4[1], t4[2], i.Head, Vector3.new(0, 0, -1.0))
						else
							local _ = false

							for W = 0, 20, 6 do
								for a = 0, math.pi * 2, math.rad(15) do
									local R = LocalPlayer.Character.Head.Position + Vector3.new(math.cos(a) * W, math.random(1, 3), math.sin(a) * W)
									local W = i.Head.Position + Vector3.new(0, -1.0, 0)

									if not Raycasting(R, W) then
										t4 = { R, W }
										n6 = tick()
										MainEvent:FireServer("ShootGun", l.Handle, R, W, i.Head, Vector3.new(0, 0, -1.0))
										_ = true

										break
									end

									for a = 0, 20, 3 do
										local g = W + Vector3.new(0, a, 0)

										if (g - W).Magnitude <= 25 and not Raycasting(R, g) then
											t4 = { R, g }
											n6 = tick()
											MainEvent:FireServer("ShootGun", l.Handle, R, g, i.Head, Vector3.new(0, 0, -1.0))
											_ = true

											break
										end
									end

									if _ then
										break
									end
								end

								if _ then
									break
								end
							end

							if not _ then
								local _ = i.Head.Position

								t4 = { LocalPlayer.Character.Head.Position + Vector3.new(math.random(1, 3), math.random(1, 3), math.random(1, 3)), _ }
								n6 = tick()
								MainEvent:FireServer("ShootGun", l.Handle, LocalPlayer.Character.Head.Position + Vector3.new(math.random(1, 3), math.random(1, 3), math.random(1, 3)), _, i.Head, Vector3.new(0, 0, -1.0))
							end
						end
					end
				end)
			end
		end
	end
end
GetValidAnim = function(p7)
	local ok, result = pcall(function()
		return MarketplaceService:GetProductInfo(p7)
	end)

	if ok and result and result.AssetTypeId == 24 then
		return p7
	end
end
TrackStop = function()
	local v241 = lib:Humanoid(LocalPlayer)

	for _, v in pairs(v241:GetPlayingAnimationTracks()) do
		v:Stop()
	end
end
AnimPlay = function(p8, p9, p10, p11)
	if not lib:Humanoid(LocalPlayer) or not lib:Humanoid(LocalPlayer).Parent then
		return
	end

	local v244 = lib:Humanoid(LocalPlayer)

	for _, v in pairs(v244:GetPlayingAnimationTracks()) do
		if v.Animation then
			if v.Animation.AnimationId:match("rbxassetid://" .. p8) then
				v:Stop()
			end
		end
	end

	local Animation = Instance.new("Animation", Workspace)

	Animation.AnimationId = "rbxassetid://" .. p8
	Playing = lib:Humanoid(LocalPlayer):LoadAnimation(Animation)
	Playing.Name = "Ignored"
	Playing.Priority = Enum.AnimationPriority.Action4
	Playing:Play(tonumber(p11) or nil)
	Playing:AdjustSpeed(tonumber(p9) or 1)

	if tonumber(p10) then
		Playing.TimePosition = p10
	end

	Animation:Destroy()
end
AnimStop = function(p12, p13)
	if not lib:Humanoid(LocalPlayer) or not lib:Humanoid(LocalPlayer).Parent then
		return
	end

	local v248 = lib:Humanoid(LocalPlayer)

	for _, v in pairs(v248:GetPlayingAnimationTracks()) do
		if v.Animation then
			if v.Animation.AnimationId:match("rbxassetid://" .. p12) then
				v:Stop(p13 or nil)
			end
		end
	end
end
AnimLoop = function(p14)
	if LocalPlayer and LocalPlayer.Character then
		if LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
			if LocalPlayer.Character:FindFirstChild("Humanoid") then
				if LocalPlayer.Character:FindFirstChild("Head") then
					if LocalPlayer.Character:FindFirstChild("LowerTorso") then
						if LocalPlayer.Character:FindFirstChild("BodyEffects") then
							if LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") then
								if LocalPlayer.Character:FindFirstChild("FULLY_LOADED_CHAR") and (not lib:Is_KO(LocalPlayer) or not lib:Is_KO(LocalPlayer).Value) then
									local v251 = tostring(p14)

									if not v251 then
										return
									end

									if u87 and u87 ~= v251 then
										AnimStop(u87)
									end

									if u87 ~= v251 or not lib:IsAnimPlaying(v251) then
										u87 = v251

										if v251 == tostring(CustomAnimation) then
											AnimPlay(v251, CustomAnimationSpeed)
										else
											AnimPlay(v251)
										end
									end

									return
								end
							end
						end
					end
				end
			end
		end
	end
end
StopAllAnims = function()
	if LocalPlayer and LocalPlayer.Character then
		if LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
			if LocalPlayer.Character:FindFirstChild("Humanoid") then
				if LocalPlayer.Character:FindFirstChild("Head") then
					if LocalPlayer.Character:FindFirstChild("LowerTorso") then
						if LocalPlayer.Character:FindFirstChild("BodyEffects") then
							if LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") then
								if LocalPlayer.Character:FindFirstChild("FULLY_LOADED_CHAR") and (not lib:Is_KO(LocalPlayer) or not lib:Is_KO(LocalPlayer).Value) then
									repeat
										task.wait()
										u87 = nil
										AnimStop("10714340543")
										AnimStop("112119483472206")
										AnimStop("109671265276628")
										AnimStop("115030690266962")
										AnimStop("126089616698248")
										AnimStop("84142882991840")
										AnimStop("91029375774220")
										AnimStop("122639636262924")
										AnimStop("121966805049108")
									until u87 == nil

									return
								end
							end
						end
					end
				end
			end
		end
	end
end
UpdateGunsHolder = function()
	table.clear(t5)

	for i, i in pairs(Guns) do
		table.insert(t5, { Gun = lib:Find_Item(i, false), Ammo = lib:Find_Item(i, true) })
	end
end
IsNaN = function(p15)
	return p15 ~= p15
end
Pullback = function(i)
	local l = i.Position

	if IsNaN(l.X) or IsNaN(l.Y) or IsNaN(l.Z) or math.abs(l.X) >= n11 or math.abs(l.Y) >= n11 or math.abs(l.Z) >= n11 then
		local _ = Vector3.new(math.random(-n12, n12), math.random(500, 2000), math.random(-n12, n12))

		u111 = true
		n15 = tick()

		return CFrame.new(_)
	end

	return i
end
Status = function(p16)
	if TextLabel.Visible then
		TextLabel.Text = p16
	end

	-- For the black box: the text the bot shows now, and a note when it changes (at most two a second).
	if Dh.Blackbox then
		local text = tostring(p16)

		if text ~= Dh.LastStatus then
			Dh.LastStatus = text

			if Dh.Gate("statusEvent", 0.4) then
				Dh.Event("status", text)
			end
		end
	end
end
BringingTarget = function(i)
	u68 = u67[1]

	if not (LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character:FindFirstChild("Head") and LocalPlayer.Character:FindFirstChild("LowerTorso") and LocalPlayer.Character:FindFirstChild("BodyEffects") and LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") and LocalPlayer.Character:FindFirstChild("FULLY_LOADED_CHAR") and u68 and u68.Character and u68.Character:FindFirstChild("HumanoidRootPart") and u68.Character:FindFirstChild("Humanoid") and i and i.Character and i.Character:FindFirstChild("HumanoidRootPart") and i.Character:FindFirstChild("Humanoid")) or (lib:Is_KO(LocalPlayer) and lib:Is_KO(LocalPlayer).Value) then
		return
	end

	task.spawn(function()
		repeat
			task.wait()

			if u68 and u68.Character and u68.Character:FindFirstChild("HumanoidRootPart") and u68.Character:FindFirstChild("Humanoid") and lib:Is_KO(u68) and lib:Is_KO(u68).Value then
				MoveTo(CFrame.new(u68.Character.UpperTorso.Position) * CFrame.new(math.random(-RandomStompOffset, RandomStompOffset), StompHeight, math.random(-RandomStompOffset, RandomStompOffset)))
			end
		until (u68 and u68.Character and u68.Character:FindFirstChild("HumanoidRootPart") and u68.Character:FindFirstChild("Humanoid") and u68.Character:FindFirstChild("GRABBING_CONSTRAINT")) or not (u68 and lib:Is_KO(u68) and lib:Is_KO(u68).Value) or not u75

		if i and i.Character and i.Character:FindFirstChild("HumanoidRootPart") then
			Summon(i)
		end

		task.wait(0.5)
		MainEvent:FireServer("Grabbing")

		repeat
			task.wait()
		until (u68 and u68.Character and not u68.Character:FindFirstChild("GRABBING_CONSTRAINT")) or not u75

		if u68 and u68.Character and not u68.Character:FindFirstChild("GRABBING_CONSTRAINT") then
			task.wait(TimeBeforeVoid)
			Stop()

			if not u99 then
				u99 = true
			end
		end
	end)
	task.spawn(function()
		repeat
			task.wait()
			task.wait(0.26)
			MainEvent:FireServer("Grabbing")
			task.wait(0.26)
		until (u68 and u68.Character and u68.Character:FindFirstChild("HumanoidRootPart") and u68.Character:FindFirstChild("Humanoid") and u68.Character:FindFirstChild("GRABBING_CONSTRAINT")) or not (u68 and lib:Is_KO(u68) and lib:Is_KO(u68).Value) or not u75

		if i and i.Character and i.Character:FindFirstChild("HumanoidRootPart") then
			Summon(i)
		end

		task.wait(0.5)
		MainEvent:FireServer("Grabbing")

		repeat
			task.wait()
		until (u68 and u68.Character and not u68.Character:FindFirstChild("GRABBING_CONSTRAINT")) or not u75

		if u68 and u68.Character and not u68.Character:FindFirstChild("GRABBING_CONSTRAINT") then
			task.wait(TimeBeforeVoid)
			Stop()

			if not u99 then
				u99 = true
			end
		end
	end)
end
Bring = function(i)
	u75 = true
	u68 = u67[1]

	if not (LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character:FindFirstChild("Head") and LocalPlayer.Character:FindFirstChild("LowerTorso") and LocalPlayer.Character:FindFirstChild("BodyEffects") and LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") and LocalPlayer.Character:FindFirstChild("FULLY_LOADED_CHAR") and u68 and u68.Character and u68.Character:FindFirstChild("HumanoidRootPart") and u68.Character:FindFirstChild("Humanoid") and i and i.Character and i.Character:FindFirstChild("HumanoidRootPart") and i.Character:FindFirstChild("Humanoid")) or (lib:Is_KO(LocalPlayer) and lib:Is_KO(LocalPlayer).Value) then
		return
	end

	if not u68.Character:FindFirstChildOfClass("ForceField") then
		if lib:Is_KO(u68) and lib:Is_KO(u68).Value and not u123 and not u124 then
			task.wait(1)
			BringingTarget(i)
		else
			repeat
				RunService.Heartbeat:Wait()
				MoveTo(cFrame)
				ShootGun(u68.Character)
			until (u68 and lib:Is_KO(u68) and lib:Is_KO(u68).Value) or not u75

			task.wait(1)
			BringingTarget(i)
		end
	else
		if not u99 then
			u99 = true
		end
	end
end
Summon = function(i)
	if i and i.Character and i.Character:FindFirstChild("HumanoidRootPart") and i.Character:FindFirstChild("Humanoid") and not u119 then
		u119 = true

		local owner = i

		pcall(DhRefreshBots)

		repeat
			RunService.Heartbeat:Wait()

			if u99 then
				u99 = false
			end

			-- Own place behind the person, found again on every pass (the person may move while the bot is busy
			-- reloading or buying).
			local slot = DhSlotFor(owner)
			local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

			if slot and root then
				root.CFrame = slot
			end

			task.wait(0.1)
		until not (u99 or u124 or u123)

		u119 = false
	end
end

for _, v in pairs(lib2) do
	if (not LocalPlayer or not LocalPlayer.UserId or not string.find(v, LocalPlayer.UserId)) and (not u66 or not u66.UserId or not string.find(v, u66.UserId)) then
		continue
	end

	local BodyPosition = Instance.new("BodyPosition", LocalPlayer.Character.HumanoidRootPart)

	BodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	BodyPosition.P = 3500
	BodyPosition.D = 5001
	task.wait(0.5)

	while true do
	end
end

DhDisabledIdled = {}

if getconnections then
	for _, v in getconnections(LocalPlayer.Idled) do
		v:Disable()
		table.insert(DhDisabledIdled, v)
	end
else
	LocalPlayer.Idled:Connect(function()
		VirtualUser:Button2Down(Vector2.new(0, 0), CurrentCamera.CFrame)
		task.wait(1)
		VirtualUser:Button2Up(Vector2.new(0, 0), CurrentCamera.CFrame)
	end)
end

if HideScreen then
	Frame.Visible = true
	TextLabel.Visible = true
	RunService:Set3dRenderingEnabled(false)
end

if Fpscap then
	if getfpscap and type(getgenv().DahoodOriginals) == "table" and getgenv().DahoodOriginals.Fpscap == nil then
		getgenv().DahoodOriginals.Fpscap = getfpscap()
	end

	setfpscap(Fpscap)
end

Create(SummonPrefix, function(p17)
	Stop()
	Summon(p17)
end)
Create(VoidingPrefix, function()
	Stop()

	if not u99 then
		u99 = true
	end
end)

-- ss: the bots take their rows behind the owner, or behind the player named, and walk with them.
CreateThings(Dh.SpreadPrefix, function(p_args)
	Stop()

	local wanted = table.concat(p_args, " "):gsub("^%s*(.-)%s*$", "%1")
	local person

	if wanted ~= "" then
		person = DhFindPlayer(wanted)

		if not person then
			BotReply(Dh.SpreadPrefix .. ": nobody called " .. wanted)

			return
		end

		if DhIsBot(person) then
			BotReply(Dh.SpreadPrefix .. ": " .. person.Name .. " is one of the bots")

			return
		end

		if person == u66 then
			person = nil
		end
	end

	DhFollow.who = person

	-- The emote starts with the command and never stops while the bot follows (the keeper loop plays it).
	DhEmoteStart()
	Summon(person or u66)

	-- Summon returns once the bot is in place; from here the follow loop keeps it on the ring.
	DhFollow.on = true

	-- Tells the bar to write the owner's position file (the bar looks at this flag in the status file).
	DahoodBus.Flag("pose", true)
end, false, true)

-- emote <name or id>: the emote the bots stay on. It is the emote of ss and works without it too, and it stays the
-- chosen one for later ss commands. Names: the catalog name of the default emote, floss, inv, haunt, float, coin, zen,
-- lay, beat, griddy; or the id of any catalog emote; "anim <id>" plays a plain animation id; "default" goes back to
-- the FollowEmote setting; "off" ends the emote; no argument lists the choices. In the replies the emote names sit in
-- braces, which the bar shows in blue.
CreateThings("Emote!", function(p_args)
	local wanted = table.concat(p_args, " "):gsub("^%s*(.-)%s*$", "%1")
	local lowered = string.lower(wanted)

	if lowered == "" then
		local names = {}

		for _, choice in ipairs(DhEmoteChoices()) do
			table.insert(names, "{" .. DhEmoteClean(choice.name) .. "}")
		end

		local now = DhEmote.keep and DhEmote.current and ("{" .. DhEmoteClean(DhEmote.current.name) .. "}") or "none"

		DhLeadReply("emote: now " .. now .. "; choices " .. table.concat(names, ", ") .. " or a catalog emote id; emote off stops it")

		return
	end

	if lowered == "off" or lowered == "stop" or lowered == "none" then
		DhEmoteStop()
		DhLeadReply("emote: off")

		return
	end

	local entry = DhEmoteFind(wanted)

	if not entry then
		DhLeadReply("emote: no emote called " .. wanted .. " (emote alone lists the choices)")

		return
	end

	DhEmoteSet(entry)
	DhLeadReply("emote: {" .. DhEmoteClean(entry.name) .. "}")
end, false, false)
Create("Exit!", function()
	DhExit()
end, true)

-- The last disconnect of this bot, from the file the black box keeps when Roblox shows the disconnect prompt
-- (Dh.LastKickFile, Dh.KickSummary).
Create("Kicks!", function()
	local raw, stamp = Dh.LastKickFile()

	if not raw then
		BotReply(LocalPlayer.Name .. ": no disconnect recorded yet")

		return
	end

	BotReply(LocalPlayer.Name .. ", " .. os.date("%m-%d %H:%M", stamp) .. ": " .. (Dh.KickSummary(raw) or "the disconnect file could not be read"))
end, true)

local u265 = false
local n20 = 0

Create("Fp!", function()
	setfflag("NextGenReplicatorEnabledWrite4", "true")

	if not u265 then
		u265 = true
		lib:ChangeState(15)
	end

	setfflag("NextGenReplicatorEnabledWrite4", "false")
	task.wait(0.1)
	setfflag("NextGenReplicatorEnabledWrite4", "true")
	lib:AddConnection("Respawn", LocalPlayer.CharacterAdded:Connect(function()
		n20 += 1

		if n20 >= 2 then
			u265 = false
			n20 = 0
		end
	end))
end, true)
Create("UnFp!", function()
	setfflag("NextGenReplicatorEnabledWrite4", "false")
	lib:Disconnect("Respawn", true)
end, true)
Create("Stop!", function()
	Stop()
end, true)
Create("Bind!", function()
	AntiStomp = true
end)
Create("UnBind!", function()
	AntiStomp = false
end)
Create("Void!", function()
	VoidView = true
end)
Create("UnVoid!", function()
	VoidView = false
end)
Create("Crew!", function()
	MainEvent:FireServer("JoinCrew", CrewID)
	task.wait(1)
	LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("MainScreenGui"):WaitForChild("Crew"):WaitForChild("Current").Visible = false
	LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("MainScreenGui"):WaitForChild("Crew"):WaitForChild("CurrentButton").Visible = false
	LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("MainScreenGui"):WaitForChild("Crew"):WaitForChild("TopButton").Visible = false
end)
Create("Uncrew!", function()
	MainEvent:FireServer("LeaveCrew")
end)
Create("ShowSc!", function()
	Frame.Visible = false
	TextLabel.Visible = false
	RunService:Set3dRenderingEnabled(true)
end)
Create("HideSc!", function()
	Frame.Visible = true
	TextLabel.Visible = true
	RunService:Set3dRenderingEnabled(false)
end)
Create("Rj!", function()
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId)
end, true)
Create("Leave!", function()
	LocalPlayer:Kick("Leave")
	game:Shutdown()
end, true)
Create("Floss!", function()
	TrackStop()
	u87 = "10714340543"
end)
Create("Inv!", function()
	TrackStop()
	u87 = "112119483472206"
end)
Create("Haunt!", function()
	TrackStop()
	u87 = "109671265276628"
end)
Create("Float!", function()
	TrackStop()
	u87 = "115030690266962"
end)
Create("Coin!", function()
	TrackStop()
	u87 = "126089616698248"
end)
Create("Zen!", function()
	TrackStop()
	u87 = "84142882991840"
end)
Create("Lay!", function()
	TrackStop()
	u87 = "91029375774220"
end)
Create("Beat!", function()
	TrackStop()
	u87 = "122639636262924"
end)
Create("Griddy!", function()
	TrackStop()
	u87 = "121966805049108"
end)
Create("Custom!", function()
	TrackStop()
	u87 = CustomAnimation
end)
Create("StopAnim!", function()
	-- Ends the emote mode as well, or the keeper would start the emote again.
	DhEmoteStop()
	TrackStop()
	StopAllAnims()
end)
Create("Re!", function()
	Stop()
	Reset()
end)
Create("ForceExclusive!", function()
end, true)
Create("DisableExclusive!", function()
end, true)
Create("Sentry!", function()
	DhSentry.on = true
	DhSentry.stomp = false
	DhLeadReply(DhSentryOnText(false))
end, true)
Create("Sentrys!", function()
	DhSentry.on = true
	DhSentry.stomp = true
	DhLeadReply(DhSentryOnText(true))
end, true)
Create("UnSentry!", function()
	DhSentry.on = false
	DhSentryClear()
	table.clear(DhSentry.last)
	DhSentry.active = false

	if u68 and not (u76 or u75 or u74 or u77 or u78) then
		u68 = nil
	end

	DhLeadReply("Sentry off.")
end, true)
Create("Aura!", function()
	u79 = true
end, true)
Create("UnAura!", function()
	u79 = false
end, true)
Create("GList!", function()
	if #Guns > 0 then
		BotReply("Gun list: " .. table.concat(Guns, ", "))
	else
		BotReply("Gun list is empty.")
	end
end, true)
CreateThings({
	"AGun!",
	"G!",
	"AG!"
}, function(p18)
	if p18[1] then
		local t13 = {}
		local t14 = {}
		local t15 = {}
		local parts = table.concat(p18, " "):split(",")

		for _, part in pairs(parts) do
			local v273 = part:gsub("^%s*(.-)%s*$", "%1")
			local v274

			v273:lower()

			for _, v in pairs(t9) do
				if v:lower():sub(1, #v273) == v273:lower() then
					v274 = v

					break
				end
			end

			if not v274 then
				table.insert(t15, v273)
			elseif not lib:Find_Item(v274, false) or not table.find(t9, v274) then
				table.insert(t15, v273)
			elseif table.find(Guns, v274) then
				table.insert(t14, v274)
			else
				table.insert(Guns, v274)
				table.insert(t13, v274)
			end
		end

		if #t13 > 0 then
			BotReply("Added gun(s): " .. table.concat(t13, ", "))
			UpdateGunsHolder()
		end

		if #t14 > 0 then
			BotReply("Already on table: " .. table.concat(t14, ", "))
		end

		if #t15 > 0 then
			for _, v in pairs(t15) do
				BotReply(v .. " isn't a gun")
			end
		end
	end
end, true)
CreateThings({
	"RGun!",
	"R!",
	"RG!"
}, function(p19)
	if p19[1] then
		local t16 = {}
		local t17 = {}
		local parts = table.concat(p19, " "):split(",")

		if p19[1]:lower() == "all" then
			if LocalPlayer and LocalPlayer.Character and LocalPlayer.Backpack and lib:Humanoid(LocalPlayer) then
				if LocalPlayer.Character:FindFirstChildWhichIsA("Tool") then
					lib:Humanoid(LocalPlayer):UnequipTools()
				end
			end

			for _, Gun in pairs(Guns) do
				table.insert(t16, Gun)
			end

			table.clear(Guns)
		else
			for _, part in pairs(parts) do
				local v286 = part:gsub("^%s*(.-)%s*$", "%1")
				local v287

				v286:lower()

				for _, v in pairs(t9) do
					if v:lower():sub(1, #v286) == v286:lower() then
						v287 = v

						break
					end
				end

				if not v287 then
					table.insert(t17, v286)
				elseif lib:Find_Item(v287, false) then
					local v290 = table.find(Guns, v287)

					if v290 then
						table.remove(Guns, v290)
						table.insert(t16, v287)
					else
						BotReply(v287 .. " isn't on the table")
					end
				else
					table.insert(t17, v286)
				end
			end
		end

		if #t16 > 0 then
			BotReply("Removed gun(s): " .. table.concat(t16, ", "))
			UpdateGunsHolder()
		end

		if #t17 > 0 then
			for _, v in pairs(t17) do
				BotReply(v .. " isn't a gun")
			end
		end
	end
end, true)
CreateThings("SO!", function(p20)
	if p20[1] then
		local v293 = tonumber(p20[1])

		if v293 then
			StompHeight = v293
		end
	end
end, true)
CreateThings("RSO!", function(p21)
	if p21[1] then
		local v294 = tonumber(p21[1])

		if v294 then
			RandomStompOffset = v294
		end
	end
end, true)
CreateThings("Dist!", function(p22)
	if p22[1] then
		local v295 = tonumber(p22[1])

		if v295 then
			AuraRange = v295
		end
	end
end, true)
CreateThings("Pred!", function(p23)
	if p23[1] then
		local v296 = tonumber(p23[1])

		if v296 then
			Prediction = v296
		end
	end
end, true)
CreateThings("Mult!", function(p24)
	if p24[1] then
		local v297 = tonumber(p24[1])

		if v297 then
			Multiplier = v297
		end
	end
end, true)
CreateThings("Time!", function(p25)
	if p25[1] then
		local v298 = tonumber(p25[1])

		if v298 then
			TimeBeforeVoid = v298
		end
	end
end, true)
Create("SWhitelist!", function()
	writefile("sniper bot/whitelist.json", HttpService:JSONEncode(Whitelist))
	BotReply("Whitelist saved.")
end, true)
Create("RWhitelist!", function()
	Whitelist = {}
	writefile("sniper bot/whitelist.json", HttpService:JSONEncode(Whitelist))
	BotReply("Whitelist rewritten (cleared).")
end, true)
Create("DWhitelist!", function()
	if isfile("sniper bot/whitelist.json") then
		delfile("sniper bot/whitelist.json")
	end

	Whitelist = {}
	BotReply("Whitelist file deleted and table cleared.")
end, true)
Create("LWhitelist!", function()
	if isfile("sniper bot/whitelist.json") then
		Whitelist = HttpService:JSONDecode(readfile("sniper bot/whitelist.json"))
		BotReply("Whitelist loaded.")
	else
		BotReply("No whitelist file found.")
	end
end, true)
Create("ClearList!", function()
	if not u68 or not u67 then
		BotReply("No List Found.")

		return
	end

	u68 = nil
	table.clear(u67)
	BotReply("List Cleared.")
end, true)
Create("ClearAuraW!", function()
	if not t3 or type(t3) ~= "table" or #t3 == 0 then
		BotReply("Whitelist is empty.")

		return
	end

	table.clear(t3)
	BotReply("Whitelist cleared.")
end, true)
Create("ClearWhitelist!", function()
	if not Whitelist or type(Whitelist) ~= "table" or #Whitelist == 0 then
		BotReply("Whitelist is empty.")

		return
	end

	table.clear(Whitelist)
	BotReply("Whitelist cleared.")
end, true)
CreateTargetAbility("AuraW", function(p26)
	local t18 = {}
	local t19 = {}

	-- No name typed: the aura whitelist takes everyone who is inside the aura right now.
	if #p26 == 0 then
		p26 = GetPlayersInRange()

		if #p26 == 0 then
			DhLeadReply("Nobody is inside the aura.")

			return
		end
	end

	for _, v in pairs(p26) do
		if table.find(t3, v.UserId) then
			table.insert(t19, v.Name)
		else
			table.insert(t3, v.UserId)
			table.insert(t18, v.Name)
		end
	end

	local t20 = {}

	if #t18 > 0 then
		table.insert(t20, "+ Added to whitelist: " .. table.concat(t18, ", "))
	end

	if #t19 > 0 then
		table.insert(t20, "Already whitelisted: " .. table.concat(t19, ", "))
	end

	if #t20 > 0 then
		BotReply(table.concat(t20, " | "))
	end
end, true)
DhUnAuraWhitelist = function(p27)
	local t21 = {}
	local t22 = {}

	for _, v in pairs(p27) do
		local v308 = table.find(t3, v.UserId)

		if v308 then
			table.remove(t3, v308)
			table.insert(t21, v.Name)
		else
			table.insert(t22, v.Name)
		end
	end

	local t23 = {}

	if #t21 > 0 then
		table.insert(t23, "- Removed to whitelist: " .. table.concat(t21, ", "))
	end

	if #t22 > 0 then
		table.insert(t23, "Not whitelisted: " .. table.concat(t22, ", "))
	end

	if #t23 > 0 then
		BotReply(table.concat(t23, " | "))
	end
end
CreateTargetAbility("UnAuraR", DhUnAuraWhitelist, true)
CreateTargetAbility("UnAuraW", DhUnAuraWhitelist, true)
CreateTargetAbility("Whitelist", function(p28)
	local t24 = {}
	local t25 = {}

	for _, v in pairs(p28) do
		if table.find(Whitelist, v.UserId) then
			table.insert(t25, v.Name)
		else
			table.insert(Whitelist, v.UserId)
			table.insert(t24, v.Name)
		end
	end

	local t26 = {}

	if #t24 > 0 then
		table.insert(t26, "+ Added to whitelist: " .. table.concat(t24, ", "))
	end

	if #t25 > 0 then
		table.insert(t26, "Already whitelisted: " .. table.concat(t25, ", "))
	end

	if #t26 > 0 then
		BotReply(table.concat(t26, " | "))
	end
end, true)
CreateTargetAbility("Unwhitelist", function(p29)
	local t27 = {}
	local t28 = {}

	for _, v in pairs(p29) do
		local v319 = table.find(Whitelist, v.UserId)

		if v319 then
			table.remove(Whitelist, v319)
			table.insert(t27, v.Name)
		else
			table.insert(t28, v.Name)
		end
	end

	local t29 = {}

	if #t27 > 0 then
		table.insert(t29, "- Removed to whitelist: " .. table.concat(t27, ", "))
	end

	if #t28 > 0 then
		table.insert(t29, "Not whitelisted: " .. table.concat(t28, ", "))
	end

	if #t29 > 0 then
		BotReply(table.concat(t29, " | "))
	end
end, true)
CreateTargetAbility("K", function()
	Stop()
	u74 = true
end)
CreateTargetAbility("B", function(p30, p31)
	Bring(p31)
end)
CreateTargetAbility("S", function()
	Stop()
	u76 = true
end)
CreateTargetAbility("A", function()
	Stop()
	u77 = true
end)
CreateTargetAbility("L", function()
	Stop()
	u78 = true
end)
CreateTargetAbility("LS", function()
	Stop()
	DhLS = true
	u76 = true
end)
lib:AddConnection("Knock", RunService.Heartbeat:Connect(function()
	if not u74 then
		return
	end

	if not (LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character:FindFirstChild("Head") and LocalPlayer.Character:FindFirstChild("LowerTorso") and LocalPlayer.Character:FindFirstChild("BodyEffects") and LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") and LocalPlayer.Character:FindFirstChild("FULLY_LOADED_CHAR")) or (lib:Is_KO(LocalPlayer) and lib:Is_KO(LocalPlayer).Value) then
		return
	end

	if not u120 then
		u120 = true
		Players.PlayerRemoving:Connect(function(i)
			for W = #u67, 1, -1.0 do
				if u67[W] == i then
					t7[i.Name] = true
					table.remove(u67, W)

					if n3 > #u67 then
						n3 = 1
					end
				end
			end
		end)
		Players.PlayerAdded:Connect(function(i)
			if t7[i.Name] then
				i.CharacterAdded:Wait()
				i.Character:WaitForChild("FULLY_LOADED_CHAR")
				table.insert(u67, i)
				t7[i.Name] = nil
			end
		end)
	end

	if type(u67) == "table" and #u67 > 0 then
		if n3 > #u67 then
			n3 = 1
		end

		u68 = u67[n3]

		if u68 and u68.Character and u68.Character:FindFirstChild("HumanoidRootPart") and u68.Character:FindFirstChild("Humanoid") and u68.Character:FindFirstChild("UpperTorso") and u68.Character:FindFirstChild("LowerTorso") and u68.Character:FindFirstChild("Head") then
			local i = u68.Character.Head.Position
			local W = Vector3.new(i.X + math.random(-1000000.0, 1000000), i.Y + math.random(-1000000.0, 1000000), i.Z + math.random(-1000000.0, 1000000))

			if #u67 > 1 then
				if not now3 then
					now3 = tick()
				end

				if tick() - now3 > n18 then
					n3 += 1

					if n3 > #u67 then
						n3 = 1
					end

					now3 = tick()

					return
				end
			end

			if not connection then
				connection = u68.CharacterAdded:Connect(function()
					if #u67 > 1 then
						n3 += 1

						if n3 > #u67 then
							n3 = 1
						end

						now3 = tick()
					end
				end)
			end

			if not u68.Character:FindFirstChild("HumanoidRootPart") or not u68.Character:FindFirstChild("Head") or not u68.Character:FindFirstChild("Humanoid") then
				if not u99 then
					u99 = true
				end

				return
			end

			if #u67 > 1 then
				if not u68 or not u68.Character or (lib:Is_KO(u68) and lib:Is_KO(u68).Value or lib:Is_Dead(u68) and lib:Is_Dead(u68).Value or u68.Character:FindFirstChild("GRABBING_CONSTRAINT")) then
					table.remove(u67, n3)

					if n3 > #u67 then
						n3 = 1
					end

					now3 = tick()

					return
				end
			end

			if not u123 then
				if not u68.Character:FindFirstChildOfClass("ForceField") then
					if not u68.Character:FindFirstChild("GRABBING_CONSTRAINT") then
						if not u124 then
							if lib:Is_KO(u68) and not lib:Is_KO(u68).Value and lib:Is_Dead(u68) and not lib:Is_Dead(u68).Value then
								if u99 then
									u99 = false
								end

								MoveTo(cFrame)
								ShootGun(u68.Character)
								Status("killing " .. u68.Name .. "...")
							else
								table.remove(u67, n3)

								if n3 > #u67 then
									n3 = 1
								end

								if #u67 == 0 then
									Stop()

									if not u99 then
										u99 = true
									end
								end
							end
						end
					else
						if not u99 then
							u99 = true
						end
					end
				else
					if not u99 then
						u99 = true
					end
				end
			end
		end
	end
end))
lib:AddConnection("Stomp", RunService.Heartbeat:Connect(function()
	if not u76 then
		return
	end

	if not (LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character:FindFirstChild("Head") and LocalPlayer.Character:FindFirstChild("LowerTorso") and LocalPlayer.Character:FindFirstChild("BodyEffects") and LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") and LocalPlayer.Character:FindFirstChild("FULLY_LOADED_CHAR")) or (lib:Is_KO(LocalPlayer) and lib:Is_KO(LocalPlayer).Value) then
		return
	end

	if not u120 then
		u120 = true
		Players.PlayerRemoving:Connect(function(i)
			for I = #u67, 1, -1.0 do
				if u67[I] == i then
					t7[i.Name] = true
					table.remove(u67, I)

					if n3 > #u67 then
						n3 = 1
					end
				end
			end
		end)
		Players.PlayerAdded:Connect(function(i)
			if t7[i.Name] then
				i.CharacterAdded:Wait()
				i.Character:WaitForChild("FULLY_LOADED_CHAR")
				table.insert(u67, i)
				t7[i.Name] = nil
			end
		end)
	end

	if type(u67) == "table" and #u67 > 0 then
		if n3 > #u67 then
			n3 = 1
		end

		u68 = u67[n3]

		if u68 and u68.Character and u68.Character:FindFirstChild("HumanoidRootPart") and u68.Character:FindFirstChild("Humanoid") and u68.Character:FindFirstChild("UpperTorso") and u68.Character:FindFirstChild("LowerTorso") and u68.Character:FindFirstChild("Head") then
			local i = u68.Character.Head.Position
			local M = Vector3.new(i.X + math.random(-1000000.0, 1000000), i.Y + math.random(-1000000.0, 1000000), i.Z + math.random(-1000000.0, 1000000))

			if #u67 > 1 then
				if not now3 then
					now3 = tick()
				end

				if tick() - now3 > n18 then
					n3 += 1

					if n3 > #u67 then
						n3 = 1
					end

					now3 = tick()

					return
				end
			end

			if not connection then
				connection = u68.CharacterAdded:Connect(function()
					if #u67 > 1 then
						n3 += 1

						if n3 > #u67 then
							n3 = 1
						end

						now3 = tick()
					end
				end)
			end

			if not u68.Character:FindFirstChild("HumanoidRootPart") or not u68.Character:FindFirstChild("Head") or not u68.Character:FindFirstChild("Humanoid") then
				if not u99 then
					u99 = true
				end

				return
			end

			if #u67 > 1 then
				if not u68 or not u68.Character or (lib:Is_Dead(u68) and lib:Is_Dead(u68).Value) or u68.Character:FindFirstChild("GRABBING_CONSTRAINT") then
					n3 += 1

					if n3 > #u67 then
						n3 = 1
					end

					now3 = tick()

					return
				end
			end

			if not u123 then
				if not u68.Character:FindFirstChildOfClass("ForceField") then
					if not u68.Character:FindFirstChild("GRABBING_CONSTRAINT") then
						if lib:Is_KO(u68) and not lib:Is_KO(u68).Value then
							if not u124 then
								if u99 then
									u99 = false
								end

								MoveTo(cFrame)
								ShootGun(u68.Character)
								Status("killing " .. u68.Name .. "...")
							end
						elseif lib:Is_KO(u68) and lib:Is_KO(u68).Value and lib:Is_Dead(u68) and not lib:Is_Dead(u68).Value then
							if not ReloadBeforeStomp then
								if not u70 then
									u70 = true
								end

								if u99 then
									u99 = false
								end

								MoveTo(CFrame.new(u68.Character.UpperTorso.Position) * CFrame.new(math.random(-RandomStompOffset, RandomStompOffset), StompHeight, math.random(-RandomStompOffset, RandomStompOffset)))
								Dh.Stomp()
								Status("stomping " .. u68.Name .. "...")
								lib:AddConnection("Test Stomp", RunService.Heartbeat:Connect(function()
									if lib:Is_Dead(u68) and lib:Is_Dead(u68).Value then
										u70 = false
										lib:Disconnect("Test Stomp", true)
									end
								end))
							else
								if not u124 then
									if tick() > n19 then
										if u99 then
											u99 = false
										end

										MoveTo(CFrame.new(u68.Character.UpperTorso.Position) * CFrame.new(math.random(-RandomStompOffset, RandomStompOffset), StompHeight, math.random(-RandomStompOffset, RandomStompOffset)))
										Status("stomping " .. u68.Name .. "...")
									end
								end
							end
						elseif DhLS then
							-- ls: this target is dead. Wait in the void. When they are back and up, the bot shoots
							-- them down again and stomps them again, for as long as ls is on.
							if not u99 then
								u99 = true
							end
						else
							table.remove(u67, n3)

							if n3 > #u67 then
								n3 = 1
							end

							if #u67 == 0 then
								Stop()

								if not u99 then
									u99 = true
								end
							end
						end
					else
						if not u99 then
							u99 = true
						end
					end
				else
					if not u99 then
						u99 = true
					end
				end
			else
				if not u99 then
					u99 = true
				end
			end
		else
			-- ls: the target has no character right now (respawning or gone): wait in the void.
			if DhLS and not u99 then
				u99 = true
			end
		end
	end
end))
lib:AddConnection("Auto Kill", RunService.Heartbeat:Connect(function()
	if not u77 then
		return
	end

	if not (LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character:FindFirstChild("Head") and LocalPlayer.Character:FindFirstChild("LowerTorso") and LocalPlayer.Character:FindFirstChild("BodyEffects") and LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") and LocalPlayer.Character:FindFirstChild("FULLY_LOADED_CHAR")) or (lib:Is_KO(LocalPlayer) and lib:Is_KO(LocalPlayer).Value) then
		return
	end

	if not u120 then
		u120 = true
		Players.PlayerRemoving:Connect(function(i)
			for V = #u67, 1, -1.0 do
				if u67[V] == i then
					t7[i.Name] = true
					table.remove(u67, V)

					if n3 > #u67 then
						n3 = 1
					end
				end
			end
		end)
		Players.PlayerAdded:Connect(function(i)
			if t7[i.Name] then
				i.CharacterAdded:Wait()
				i.Character:WaitForChild("FULLY_LOADED_CHAR")
				table.insert(u67, i)
				t7[i.Name] = nil
			end
		end)
	end

	if type(u67) == "table" and #u67 > 0 then
		if n3 > #u67 then
			n3 = 1
		end

		u68 = u67[n3]

		if u68 and u68.Character and u68.Character:FindFirstChild("HumanoidRootPart") and u68.Character:FindFirstChild("Humanoid") and u68.Character:FindFirstChild("UpperTorso") and u68.Character:FindFirstChild("LowerTorso") and u68.Character:FindFirstChild("Head") then
			local i = u68.Character.Head.Position
			local Y = Vector3.new(i.X + math.random(-1000000.0, 1000000), i.Y + math.random(-1000000.0, 1000000), i.Z + math.random(-1000000.0, 1000000))

			if #u67 > 1 then
				if not now3 then
					now3 = tick()
				end

				if tick() - now3 > n18 then
					n3 += 1

					if n3 > #u67 then
						n3 = 1
					end

					now3 = tick()

					return
				end
			end

			if not connection then
				connection = u68.CharacterAdded:Connect(function()
					if #u67 > 1 then
						n3 += 1

						if n3 > #u67 then
							n3 = 1
						end

						now3 = tick()
					end
				end)
			end

			if not u68.Character:FindFirstChild("HumanoidRootPart") or not u68.Character:FindFirstChild("Head") or not u68.Character:FindFirstChild("Humanoid") then
				if not u99 then
					u99 = true
				end

				return
			end

			if #u67 > 1 then
				if not u68 or not u68.Character or (lib:Is_Dead(u68) and lib:Is_Dead(u68).Value) or u68.Character:FindFirstChild("GRABBING_CONSTRAINT") then
					n3 += 1

					if n3 > #u67 then
						n3 = 1
					end

					now3 = tick()

					return
				end
			end

			if not u123 then
				if not u68.Character:FindFirstChildOfClass("ForceField") then
					if not u68.Character:FindFirstChild("GRABBING_CONSTRAINT") then
						if lib:Is_KO(u68) and not lib:Is_KO(u68).Value then
							if not u124 then
								if u99 then
									u99 = false
								end

								MoveTo(cFrame)
								ShootGun(u68.Character)
								Status("killing " .. u68.Name .. "...")
							end
						elseif lib:Is_KO(u68) and lib:Is_KO(u68).Value and lib:Is_Dead(u68) and not lib:Is_Dead(u68).Value then
							if not ReloadBeforeStomp then
								if not u70 then
									u70 = true
								end

								if u99 then
									u99 = false
								end

								MoveTo(CFrame.new(u68.Character.UpperTorso.Position) * CFrame.new(math.random(-RandomStompOffset, RandomStompOffset), StompHeight, math.random(-RandomStompOffset, RandomStompOffset)))
								Dh.Stomp()
								Status("stomping " .. u68.Name .. "...")
								lib:AddConnection("Test Stomp", RunService.Heartbeat:Connect(function()
									if lib:Is_Dead(u68) and lib:Is_Dead(u68).Value then
										u70 = false
										lib:Disconnect("Test Stomp", true)
									end
								end))
							else
								if not u124 then
									if tick() > n19 then
										if u99 then
											u99 = false
										end

										MoveTo(CFrame.new(u68.Character.UpperTorso.Position) * CFrame.new(math.random(-RandomStompOffset, RandomStompOffset), StompHeight, math.random(-RandomStompOffset, RandomStompOffset)))
										Status("stomping " .. u68.Name .. "...")
									end
								end
							end
						else
							if not u99 then
								u99 = true
							end
						end
					else
						if not u99 then
							u99 = true
						end
					end
				else
					if not u99 then
						u99 = true
					end
				end
			end
		end
	end
end))
lib:AddConnection("Gun Loop", RunService.Heartbeat:Connect(function()
	if not u78 then
		return
	end

	if not (LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character:FindFirstChild("Head") and LocalPlayer.Character:FindFirstChild("LowerTorso") and LocalPlayer.Character:FindFirstChild("BodyEffects") and LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") and LocalPlayer.Character:FindFirstChild("FULLY_LOADED_CHAR")) or (lib:Is_KO(LocalPlayer) and lib:Is_KO(LocalPlayer).Value) then
		return
	end

	if not u120 then
		u120 = true
		Players.PlayerRemoving:Connect(function(i)
			for M = #u67, 1, -1.0 do
				if u67[M] == i then
					t7[i.Name] = true
					table.remove(u67, M)

					if n3 > #u67 then
						n3 = 1
					end
				end
			end
		end)
		Players.PlayerAdded:Connect(function(i)
			if t7[i.Name] then
				i.CharacterAdded:Wait()
				i.Character:WaitForChild("FULLY_LOADED_CHAR")
				table.insert(u67, i)
				t7[i.Name] = nil
			end
		end)
	end

	if type(u67) == "table" and #u67 > 0 then
		if n3 > #u67 then
			n3 = 1
		end

		u68 = u67[n3]

		if u68 and u68.Character and u68.Character:FindFirstChild("HumanoidRootPart") and u68.Character:FindFirstChild("Humanoid") and u68.Character:FindFirstChild("UpperTorso") and u68.Character:FindFirstChild("LowerTorso") and u68.Character:FindFirstChild("Head") then
			local i = u68.Character.Head.Position
			local M = Vector3.new(i.X + math.random(-1000000.0, 1000000), i.Y + math.random(-1000000.0, 1000000), i.Z + math.random(-1000000.0, 1000000))

			if #u67 > 1 then
				if not now3 then
					now3 = tick()
				end

				if tick() - now3 > n18 then
					n3 += 1

					if n3 > #u67 then
						n3 = 1
					end

					now3 = tick()

					return
				end
			end

			if not connection then
				connection = u68.CharacterAdded:Connect(function()
					if #u67 > 1 then
						n3 += 1

						if n3 > #u67 then
							n3 = 1
						end

						now3 = tick()
					end
				end)
			end

			if not u68.Character:FindFirstChild("HumanoidRootPart") or not u68.Character:FindFirstChild("Head") or not u68.Character:FindFirstChild("Humanoid") then
				if not u99 then
					u99 = true
				end

				return
			end

			if #u67 > 1 then
				if not u68 or not u68.Character or (lib:Is_Dead(u68) and lib:Is_Dead(u68).Value) or u68.Character:FindFirstChild("GRABBING_CONSTRAINT") then
					n3 += 1

					if n3 > #u67 then
						n3 = 1
					end

					now3 = tick()

					return
				end
			end

			if not u123 then
				if not u68.Character:FindFirstChildOfClass("ForceField") then
					if not u68.Character:FindFirstChild("GRABBING_CONSTRAINT") then
						if not u124 then
							if lib:Is_KO(u68) and not lib:Is_KO(u68).Value and lib:Is_Dead(u68) and not lib:Is_Dead(u68).Value then
								if u99 then
									u99 = false
								end

								MoveTo(cFrame)
								ShootGun(u68.Character)
								Status("killing " .. u68.Name .. "...")
							else
								-- Knocked out or dead: go to the void, or to another target in the list that is still up.
								-- This loop runs again when they get up and the bot comes back for the next round.
								if #u67 > 1 then
									for step = 1, #u67 - 1 do
										local index = (n3 + step - 1) % #u67 + 1
										local other = u67[index]

										if other and lib:Is_KO(other) and not lib:Is_KO(other).Value and lib:Is_Dead(other) and not lib:Is_Dead(other).Value then
											n3 = index
											now3 = tick()

											break
										end
									end
								end

								if not u99 then
									u99 = true
								end
							end
						end
					else
						if not u99 then
							u99 = true
						end
					end
				else
					if not u99 then
						u99 = true
					end
				end
			end
		else
			-- The target has no character right now (respawning or gone): wait in the void.
			if not u99 then
				u99 = true
			end
		end
	end
end))
-- Follow (ss): keeps the bot on its place behind the owner, or the player named. It moves the way the stand does:
-- each frame it closes part of the gap to its place, so it glides smoothly along with the person and never walks
-- at the slow speed of a blocking player. Further away than 30 studs it jumps. The emote is the emote keeper's job
-- (below), so the bot does it while it glides as well as while it stands.
lib:AddConnection("Follow", RunService.Heartbeat:Connect(function(dt)
	local follow = DhFollow

	-- The sentry's work, the aura's volley, buying and reloading take the bot away; this loop brings it back after.
	if not follow.on or u123 or u124 or DhSentry.active or (u79 and u83) or not DhBotReady() then
		return
	end

	local person = follow.who or u66
	local character = LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")

	-- The owner's real position from the pose file while it is fresh (and the speed to aim ahead with), Roblox's copy
	-- of the person otherwise.
	local slot, lead

	if person == u66 then
		local position, look, velocity = DhOwnerPose()

		if position then
			slot = DhSlotCFrame(person, position, look)
			lead = velocity * Dh.Lead

			-- However fast the owner goes, never aim further ahead than the first row's distance.
			if lead.Magnitude > Dh.Radius then
				lead = lead.Unit * Dh.Radius
			end
		end
	end

	slot = slot or DhSlotCFrame(person)

	if not (root and slot) then
		return
	end

	-- Leaving the void, or anywhere a finished job left the bot, is this loop's business while it is on.
	if u99 then
		u99 = false
	end

	-- Height: on level ground the bot keeps its own (its humanoid holds it on the floor); a big difference in height
	-- (stairs, a roof, a jump) is followed.
	local rootPosition = root.Position
	local height = math.abs(slot.Position.Y - rootPosition.Y) < 4 and rootPosition.Y or slot.Position.Y
	local target = Vector3.new(slot.Position.X, height, slot.Position.Z) + (lead or Vector3.zero)

	if (target - rootPosition).Magnitude > 30 then
		root.CFrame = slot
	else
		local alpha = 1 - math.exp(-Dh.Smoothing * math.min(dt, 0.1))

		root.CFrame = root.CFrame:Lerp(CFrame.new(target) * slot.Rotation, alpha)
	end
end))

-- The emote keeper: while the bot is meant to be on an emote (after ss or the emote command) it makes sure the emote
-- is playing, all the time, and starts it again when it stopped (it ended, the bot respawned, something replaced it).
lib:AddConnection("Emote", RunService.Heartbeat:Connect(function()
	local emote = DhEmote

	if not emote.keep or not emote.current or not Dh.Active then
		return
	end

	local now = os.clock()

	if now - emote.checkAt < 0.25 then
		return
	end

	emote.checkAt = now

	-- The sentry's work, the aura's volley, buying and reloading have the bot for the moment.
	if u123 or u124 or DhSentry.active or (u79 and u83) or not DhBotReady() then
		return
	end

	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if not humanoid or humanoid.Health <= 0 then
		emote.track = nil

		return
	end

	if emote.current.kind ~= "emote" then
		return
	end

	if emote.locked ~= humanoid then
		DhEmoteUnlock()
		emote.locked = humanoid

		pcall(function()
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Freefall, false)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
		end)
	end

	-- An animation picked with Floss! and the like, or Custom, has the last word over a catalog emote.
	if CustomAnimationPlay or u87 ~= nil then
		DhEmoteOff()

		return
	end

	-- An emote that does not loop ends by itself, and a respawn brings a new humanoid: it is played again. (An
	-- animation track has no parent, so IsPlaying and the humanoid it was started on are all there is to look at.)
	if emote.track and (emote.humanoid ~= humanoid or not emote.track.IsPlaying) then
		emote.track = nil
	end

	DhFollowEmoteOn(humanoid)
end))
lib:AddConnection("Aura", RunService.Heartbeat:Connect(function()
	if not u79 then
		return
	end

	if u83 then
		return
	end

	if not (LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character:FindFirstChild("Head") and LocalPlayer.Character:FindFirstChild("LowerTorso") and LocalPlayer.Character:FindFirstChild("BodyEffects") and LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") and LocalPlayer.Character:FindFirstChild("FULLY_LOADED_CHAR")) or (lib:Is_KO(LocalPlayer) and lib:Is_KO(LocalPlayer).Value) then
		return
	end

	u83 = true
	task.spawn(function()
		local i = GetPlayersInRange()

		for M, M in pairs(i) do
			u68 = M

			if u68 and u68.Character and u68.Character:FindFirstChild("Head") and u68.Character:FindFirstChild("HumanoidRootPart") and u68.Character:FindFirstChild("Humanoid") and not u68.Character:FindFirstChild("GRABBING_CONSTRAINT") and u68.Character:FindFirstChild("BodyEffects") and u68.Character.BodyEffects:FindFirstChild("K.O") and not u68.Character.BodyEffects["K.O"].Value and not u123 and not u124 and not u68.Character:FindFirstChildOfClass("ForceField") then
				if u99 then
					u99 = false
				end

				MoveTo(cFrame)
				ShootGun(u68.Character)
			end
		end

		if not u99 and not DhFollow.on then
			u99 = true
		end

		u83 = false
	end)
end))
-- Sentry -----------------------------------------------------------------------------------------------------------
-- Watches the owner, every bot and everyone on the whitelist. When one of them loses health or armor, the player in
-- their LastDamager value is the offender and the bots knock that player out (sentry), or knock them out and stomp
-- them (sentrys). Someone who kills a protected player is knocked out and stomped in both modes. Offenders wait in a
-- queue in the order they showed up and the bot works through it, so a second offender is never dropped. With several
-- bots online each offender is taken by one bot only (see "Several bots, one bot per offender" below).

-- What the sentry reads about a protected player: their character, health, armor, knocked out, dead and the last
-- damager. nil when the character is not loaded.
DhSentryRead = function(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local effects = character and character:FindFirstChild("BodyEffects")

	if not humanoid or not effects then
		return nil
	end

	local armor = effects:FindFirstChild("Armor")
	local knockedOut = effects:FindFirstChild("K.O")
	local dead = effects:FindFirstChild("SDeath")
	local damager = effects:FindFirstChild("LastDamager")

	return {
		character = character,
		health = humanoid.Health,
		armor = armor and armor.Value or 0,
		ko = knockedOut and knockedOut.Value or false,
		dead = dead and dead.Value or false,
		damager = damager and damager.Value or nil
	}
end

-- "death" when a protected player has just died, "hit" when they lost health or armor or were just knocked out,
-- nil otherwise. `previous` and `current` are DhSentryRead results; a different character (respawn) is no event.
DhSentryClassify = function(previous, current)
	if not previous or not current or previous.character ~= current.character then
		return nil
	end

	if current.dead and not previous.dead then
		return "death"
	end

	if current.health < previous.health - 0.01 or current.armor < previous.armor or (current.ko and not previous.ko) then
		return "hit"
	end

	return nil
end

-- The player to blame for a hit on `victim`, or nil. LastDamager stays set after the damage is over, so a value that
-- did not change since the last look only counts while that player is close or busy attacking: a fall or a reset
-- must not send the bots after someone who hit the victim ten minutes ago.
DhSentryOffender = function(victim, previous, current)
	local damager = current.damager

	if typeof(damager) ~= "Instance" then
		return nil
	end

	local offender = damager:IsA("Player") and damager or Players:GetPlayerFromCharacter(damager)

	if not offender or DhIsProtected(offender) or table.find(Whitelist, offender.UserId) then
		return nil
	end

	if damager ~= previous.damager then
		return offender
	end

	local character = offender.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local victimRoot = current.character:FindFirstChild("HumanoidRootPart")

	if root and victimRoot and (root.Position - victimRoot.Position).Magnitude <= 150 then
		return offender
	end

	local effects = character and character:FindFirstChild("BodyEffects")

	if effects then
		local attacking = effects:FindFirstChild("Attacking")
		local firing = effects:FindFirstChild("GunFiring")

		if (attacking and attacking.Value) or (firing and firing.Value) then
			return offender
		end
	end

	return nil
end

-- Adds an offender to the end of the queue, or upgrades and renews the one already waiting.
DhSentryAdd = function(offender, escalate)
	for _, job in ipairs(DhSentry.queue) do
		if job.player == offender then
			job.escalate = job.escalate or escalate
			job.deadline = os.clock() + 45

			return false
		end
	end

	table.insert(DhSentry.queue, { player = offender, escalate = escalate, deadline = os.clock() + 45 })

	return true
end

-- Several bots, one bot per offender -------------------------------------------------------------------------------
-- Every sniper bot watches everyone and sees the same hits. Without a rule they would all go after the same offender,
-- get in each other's way, and only then turn to the next one. With more than one bot online an offender is taken by
-- ONE bot: one that can act right now, with the fewest jobs; among equals the turn moves with the offender's user id,
-- so two offenders start with two different bots. The other bots stand down and only step in when the bot that took
-- the offender stops working on it (it left, is knocked out, or got a command).
--
-- The bot that takes an offender writes dahood_bus/sentry_<offender user id>.json and renews it once a second. A bot
-- that can take jobs shows f.sr in its status file. Everything is read from those files, no bot asks another bot. The
-- best bot takes the offender in the moment the hit is seen; the next one would take it 0.4 s later if it is still
-- unclaimed, and so on. When the files cannot be read or written, a bot works on its own, as a single bot always did.

DhNowMs = function()
	return DateTime.now().UnixTimestampMillis
end

-- Which server this bot is in. A bot in another server cannot take an offender of this one, so the readiness switch
-- f.sr carries this id and only bots with the same id count as free.
DhServerKey = (function()
	local okId, id = pcall(function()
		return game.JobId
	end)

	return (okId and type(id) == "string" and id ~= "") and id or "local"
end)()

-- Can this bot start on a sentry job now? Not while a command has it, it is buying or reloading, or it is knocked out.
DhSentryCanAct = function()
	return not (u76 or u75 or u74 or u77 or u78 or u123 or u124) and DhBotReady()
end

-- The order in which the bots should take an offender: bots that can act first, fewer jobs first, and among equals
-- the turn moves with the offender's user id. `bots` is a list of { name, ready, load }. Returns the names, best first.
-- Pure: every bot works out the same list from the same input.
DhSentryOrder = function(bots, userId)
	local list = {}

	for _, bot in ipairs(bots) do
		table.insert(list, { name = bot.name, ready = bot.ready and true or false, load = bot.load or 0 })
	end

	table.sort(list, function(a, b)
		return string.lower(a.name) < string.lower(b.name)
	end)

	local shift = #list > 0 and userId % #list or 0

	for index, bot in ipairs(list) do
		bot.turn = (index - 1 - shift) % #list
	end

	table.sort(list, function(a, b)
		if a.ready ~= b.ready then
			return a.ready
		end

		if a.load ~= b.load then
			return a.load < b.load
		end

		return a.turn < b.turn
	end)

	local names = {}

	for _, bot in ipairs(list) do
		table.insert(names, bot.name)
	end

	return names
end

-- The bots that can take jobs and who holds which claim, read from the bus folder at most four times a second.
-- cluster.ok is false when the files cannot be read; the caller then works alone. A bot shows f.sr = <server id>
-- in its status file while its sentry is on and it can start a job (see the Sentry heartbeat).
DhSentryCluster = function(force)
	local sentry = DhSentry
	local clock = os.clock()
	local cached = sentry.cluster

	if not force and cached and clock - cached.at < 0.25 then
		return cached
	end

	local cluster = { at = clock, ok = false, bots = {}, claims = {}, stamp = DhNowMs() }

	sentry.cluster = cluster

	local okPeers, peers = pcall(DahoodBus.PeerFlags, "sniper")
	local okClaims, claims = pcall(DahoodBus.Claims)

	if not (okPeers and okClaims and type(peers) == "table" and type(claims) == "table") then
		return cluster
	end

	cluster.ok = true

	local online = { [LocalPlayer.Name] = true }

	for _, peer in ipairs(peers) do
		online[peer.name] = true
	end

	local load = {}

	for _, claim in ipairs(claims) do
		local age = cluster.stamp - claim.hb

		if claim.done then
			-- A finished job stays for a minute so that the bots that only watched it forget it too.
			if age <= 60000 then
				cluster.claims[claim.o] = claim
			else
				pcall(DahoodBus.ClaimDrop, claim.o)
			end
		elseif age <= 4000 and online[claim.bot] then
			cluster.claims[claim.o] = claim
			load[claim.bot] = (load[claim.bot] or 0) + 1
		elseif age > 120000 then
			-- Left behind by a bot that is gone.
			pcall(DahoodBus.ClaimDrop, claim.o)
		end
	end

	table.insert(cluster.bots, { name = LocalPlayer.Name, ready = (sentry.on and DhSentryCanAct()) and true or false, load = load[LocalPlayer.Name] or 0 })

	for _, peer in ipairs(peers) do
		table.insert(cluster.bots, { name = peer.name, ready = peer.flags.sr == DhServerKey, load = load[peer.name] or 0 })
	end

	return cluster
end

-- Gives a claim of this bot back: a "done" mark when the job is finished (the bots that only watched forget the
-- offender), or the file is deleted so that another bot can take over.
DhSentryRelease = function(job, finished)
	if not job.claimed then
		return
	end

	job.claimed = false

	if finished then
		local stamp = DhNowMs()

		if not DahoodBus.ClaimWrite({ o = job.player.UserId, name = job.player.Name, t = job.claimedAt or stamp, hb = stamp, done = true }) then
			pcall(DahoodBus.ClaimDrop, job.player.UserId)
		end
	else
		pcall(DahoodBus.ClaimDrop, job.player.UserId)
	end
end

-- Says something about a job. The bot that holds the claim answers for it; a bot that works without a claim (alone,
-- or because the files cannot be used) lets the first bot of the roster answer, so the bar shows one line.
DhSentryNote = function(job, text)
	if job.claimed then
		BotReply(text)
	else
		DhLeadReply(text)
	end
end

-- Ends all of this bot's sentry work: the queue, the jobs it only watches and the claims it holds. `reason` is told
-- to the bar for every job of the queue that was cut short.
DhSentryClear = function(reason)
	local sentry = DhSentry

	for _, job in ipairs(sentry.queue) do
		if reason then
			pcall(DhSentryNote, job, "Sentry: dropped " .. job.player.Name .. " (" .. reason .. ")")
		end

		pcall(DhSentryRelease, job, false)
	end

	table.clear(sentry.queue)
	table.clear(sentry.pending)
	sentry.cluster = nil
	sentry.blockedSince = nil
end

-- Takes a finished or dropped job out of the queue, gives its claim back as "done" and says how it ended.
DhSentryFinish = function(job, text)
	local index = table.find(DhSentry.queue, job)

	if index then
		table.remove(DhSentry.queue, index)
	end

	if job.announce then
		pcall(DhSentryNote, job, job.announce)
		job.announce = nil
	end

	if text then
		pcall(DhSentryNote, job, text)
	end

	pcall(DhSentryRelease, job, true)
end

-- Puts a job into this bot's queue and says so. `coordinated` is true when a claim file was written for it.
DhSentryTake = function(pending, coordinated)
	local sentry = DhSentry

	sentry.cluster = nil

	if not DhSentryAdd(pending.player, pending.escalate) then
		return
	end

	local job = sentry.queue[#sentry.queue]

	job.claimed = coordinated
	job.claimedAt = pending.claimedAt
	job.text = pending.text
	job.deadline = pending.deadline or job.deadline

	local text = pending.text .. (coordinated and (" - " .. LocalPlayer.Name .. " takes it") or "") .. (#sentry.queue > 1 and " (queued)" or "")

	if coordinated then
		-- Said when the claim has held for a moment: two bots that claimed in the same instant sort it out within a
		-- quarter of a second, and only the one that keeps the offender announces it.
		job.announce = text
		job.announceAt = os.clock() + 0.35
	else
		DhSentryNote(job, text)
	end
end

-- This bot takes an offender: writes the claim (when the bots coordinate) and queues the job.
DhSentryClaim = function(pending, coordinated)
	local written = false

	if coordinated then
		pending.claimedAt = DhNowMs()
		written = DahoodBus.ClaimWrite({ o = pending.player.UserId, name = pending.player.Name, t = pending.claimedAt, hb = pending.claimedAt })
	end

	DhSentryTake(pending, written)
end

-- A hit was seen: one job per offender. A bot that is alone queues it at once; with several bots online the job is
-- offered to the claim rules (DhSentryTick) and exactly one bot takes it.
DhSentryOffer = function(offender, escalate, victim, kind)
	local sentry = DhSentry
	local clock = os.clock()

	for _, list in ipairs({ sentry.queue, sentry.pending }) do
		for _, job in ipairs(list) do
			if job.player == offender then
				job.escalate = job.escalate or escalate
				job.deadline = clock + 45

				return
			end
		end
	end

	local pending = {
		player = offender,
		escalate = escalate,
		text = "Sentry: " .. offender.Name .. " " .. (kind == "death" and "killed " or "hurt ") .. victim.Name,
		since = clock,
		sinceMs = DhNowMs(),
		deadline = clock + 45
	}

	if #DhRoster <= 1 then
		DhSentryTake(pending, false)

		return
	end

	table.insert(sentry.pending, pending)
	pcall(DhSentryTick, true)
end

-- Four times a second: keeps this bot's claims alive, hands them back when the bot cannot act, and decides for every
-- offered job whether this bot takes it now.
DhSentryTick = function(force)
	local sentry = DhSentry
	local clock = os.clock()

	-- Nothing to coordinate: no offered job and no job with a claim (a bot that works alone never reads the bus here).
	local coordinating = #sentry.pending > 0

	for _, job in ipairs(sentry.queue) do
		if job.claimed then
			coordinating = true

			break
		end
	end

	if not coordinating then
		sentry.blockedSince = nil

		return
	end

	if not force and clock - (sentry.tickedAt or 0) < 0.25 then
		return
	end

	sentry.tickedAt = clock

	local me = LocalPlayer.Name
	local cluster = DhSentryCluster(force)
	local stamp = cluster.stamp
	local canAct = DhSentryCanAct()

	if canAct then
		sentry.blockedSince = nil
	elseif not sentry.blockedSince then
		sentry.blockedSince = clock
	end

	-- A bot that cannot act for two seconds hands its claims back, so that a bot that can takes the offenders over.
	local handBack = sentry.blockedSince ~= nil and clock - sentry.blockedSince > 2

	-- This bot's own claimed jobs. The claim file is the truth: when another bot's name stands in it, that bot took
	-- the offender (two bots that claimed in the same moment end up with the one that wrote last), and this bot
	-- stands down. A claim that is not there (or not readable) is written again.
	for index = #sentry.queue, 1, -1 do
		local job = sentry.queue[index]

		if job.claimed then
			local claim = cluster.ok and cluster.claims[job.player.UserId] or nil
			local lost = claim ~= nil and not claim.done and claim.bot ~= me
			local finished = claim ~= nil and claim.done and claim.bot ~= me and claim.hb >= (job.claimedAt or 0)

			if finished then
				-- Another bot got the same offender knocked out first.
				table.remove(sentry.queue, index)
			elseif lost or handBack then
				if not lost then
					pcall(DhSentryRelease, job, false)
				end

				job.claimed = false
				table.remove(sentry.queue, index)
				table.insert(sentry.pending, {
					player = job.player,
					escalate = job.escalate,
					text = job.text or ("Sentry: " .. job.player.Name),
					since = clock,
					sinceMs = stamp,
					deadline = job.deadline,
					claimedBy = lost and claim.bot or nil,
					seenClaim = lost or nil
				})
			else
				if job.announce and clock >= job.announceAt then
					local text = job.announce

					job.announce = nil
					BotReply(text)
				end

				if cluster.ok and clock - (job.beatAt or 0) >= 1 then
					job.beatAt = clock
					DahoodBus.ClaimWrite({ o = job.player.UserId, name = job.player.Name, t = job.claimedAt, hb = stamp })
				end
			end
		end
	end

	-- The offered jobs: another bot has it, it is finished, or this bot takes it when its turn has come.
	for index = #sentry.pending, 1, -1 do
		local pending = sentry.pending[index]
		local offender = pending.player

		if clock > pending.deadline or offender.Parent == nil then
			table.remove(sentry.pending, index)

			if not pending.seenClaim then
				DhLeadReply("Sentry: dropped " .. offender.Name .. " (" .. (offender.Parent == nil and "left the game" or "no bot was free for 45 s") .. ")")
			end
		else
			local claim = cluster.ok and cluster.claims[offender.UserId] or nil

			if claim and claim.done and claim.hb >= pending.sinceMs then
				-- Another bot finished this offender after the hit was seen.
				table.remove(sentry.pending, index)
			elseif claim and not claim.done and claim.bot ~= me then
				pending.claimedBy = claim.bot
				pending.seenClaim = true
			else
				if pending.claimedBy then
					-- The bot that had it let go: the turns start again now.
					pending.claimedBy = nil
					pending.since = clock
					pending.sinceMs = stamp
				end

				local wanted = false

				if not cluster.ok then
					wanted = true
				elseif canAct then
					local ready = {}

					for _, bot in ipairs(cluster.bots) do
						ready[bot.name] = bot.ready
					end

					local rank = 0

					for _, name in ipairs(DhSentryOrder(cluster.bots, offender.UserId)) do
						if ready[name] then
							rank += 1
						end

						if name == me then
							break
						end
					end

					wanted = stamp - pending.sinceMs >= (rank - 1) * 400
				end

				if wanted then
					table.remove(sentry.pending, index)
					DhSentryClaim(pending, cluster.ok)
				end
			end
		end
	end
end

-- The whitelisted players that are in the server now, by name (the owner and the bots are always guarded). The sentry
-- guards only this bot's normal whitelist, not the aura whitelist; each bot keeps its own list.
DhSentryGuarded = function()
	local names = {}

	for _, player in ipairs(Players:GetPlayers()) do
		if not DhIsProtected(player) and table.find(Whitelist, player.UserId) then
			table.insert(names, player.Name)
		end
	end

	table.sort(names, function(a, b)
		return string.lower(a) < string.lower(b)
	end)

	return names
end

-- The line the bar shows when the sentry is switched on.
DhSentryOnText = function(stomp)
	local guarded = DhSentryGuarded()

	return "Sentry on: whoever hurts the owner, a bot or a whitelisted player ("
		.. (#guarded > 0 and table.concat(guarded, ", ") or "none in this server on " .. LocalPlayer.Name .. "'s whitelist")
		.. ") is knocked out" .. (stomp and " and stomped." or ".")
end

-- One look at every protected player. New offenders go into the queue.
DhSentryWatch = function()
	local sentry = DhSentry
	local seen = {}

	for _, player in ipairs(Players:GetPlayers()) do
		if DhIsProtected(player) or table.find(Whitelist, player.UserId) then
			seen[player] = true

			local current = DhSentryRead(player)
			local previous = sentry.last[player]

			sentry.last[player] = current

			local kind = previous and current and DhSentryClassify(previous, current)

			if kind then
				local offender = DhSentryOffender(player, previous, current)

				if offender then
					DhSentryOffer(offender, sentry.stomp or kind == "death", player, kind)
				end
			end
		end
	end

	for player in pairs(sentry.last) do
		if not seen[player] then
			sentry.last[player] = nil
		end
	end
end

DhBotReady = function()
	local character = LocalPlayer.Character

	return character ~= nil
		and character:FindFirstChild("HumanoidRootPart") ~= nil
		and character:FindFirstChild("Humanoid") ~= nil
		and character:FindFirstChild("Head") ~= nil
		and character:FindFirstChild("LowerTorso") ~= nil
		and character:FindFirstChild("BodyEffects") ~= nil
		and character.BodyEffects:FindFirstChild("Armor") ~= nil
		and character:FindFirstChild("FULLY_LOADED_CHAR") ~= nil
		and not (lib:Is_KO(LocalPlayer) and lib:Is_KO(LocalPlayer).Value)
end

-- Works on the first offender in the queue: shoot until knocked out, then stomp when the job asks for it. Every job
-- ends with one line to the bar that says how: knocked out, stomped, dead, or dropped and why.
DhSentryAct = function()
	local sentry = DhSentry
	local job = sentry.queue[1]

	if not job then
		if sentry.active then
			sentry.active = false

			if not (u76 or u75 or u74 or u77 or u78) then
				u68 = nil
			end

			-- Done: back into the void, unless the bot is following someone (that loop brings it back to the ring).
			if not DhFollow.on and not u99 then
				u99 = true
			end
		end

		return
	end

	-- Another command has the bot, or it is buying or reloading: the queue waits. A bot that waits for more than a few
	-- seconds says why once, and after two seconds (see DhSentryTick) it hands a claimed job to a bot that is free.
	if not DhSentryCanAct() then
		local clock = os.clock()

		job.blockedAt = job.blockedAt or clock

		if not job.noteBusy and clock - job.blockedAt > 4 then
			job.noteBusy = true

			local reason = (u76 or u75 or u74 or u77 or u78) and "a command has the bot"
				or (u123 or u124) and "it is buying or reloading"
				or "it is knocked out or has no character"

			pcall(DhSentryNote, job, "Sentry: " .. LocalPlayer.Name .. " cannot start on " .. job.player.Name .. " yet, " .. reason)
		end

		return
	end

	job.blockedAt = nil

	local offender = job.player
	-- Players is a CloneRef here, so "offender.Parent == Players" is never true: a player that left has no parent.
	local left = offender.Parent == nil
	local character = not left and offender.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local torso = character and character:FindFirstChild("UpperTorso")

	if left or os.clock() > job.deadline or not (root and torso and character:FindFirstChild("Head") and character:FindFirstChild("Humanoid")) then
		DhSentryFinish(job, "Sentry: dropped " .. offender.Name .. " (" .. (left and "left the game" or os.clock() > job.deadline and "no new hit for 45 s" or "no character") .. ")")

		return
	end

	sentry.active = true
	u68 = offender

	local knockedOut = lib:Is_KO(offender) and lib:Is_KO(offender).Value
	local dead = lib:Is_Dead(offender) and lib:Is_Dead(offender).Value

	if dead then
		DhSentryFinish(job, "Sentry: " .. offender.Name .. (job.stomped and " stomped" or " is dead"))
	elseif character:FindFirstChildOfClass("ForceField") or character:FindFirstChild("GRABBING_CONSTRAINT") then
		-- Cannot be hurt yet (spawn protection) or someone is carrying them: wait out of reach. Another job in the queue
		-- does not wait behind this one.
		if not u99 then
			u99 = true
		end

		if not job.noteShield then
			job.noteShield = true
			pcall(DhSentryNote, job, "Sentry: " .. offender.Name .. " cannot be hurt now (forcefield or carried), waiting")
		end

		if #sentry.queue > 1 and os.clock() - (job.turnedAt or 0) >= 1 then
			job.turnedAt = os.clock()
			table.remove(sentry.queue, 1)
			table.insert(sentry.queue, job)
		end
	elseif not knockedOut then
		if u99 then
			u99 = false
		end

		MoveTo(cFrame)
		ShootGun(character)
		Status("sentry: knocking out " .. offender.Name)
	elseif job.escalate then
		if u99 then
			u99 = false
		end

		job.stomped = true
		MoveTo(CFrame.new(torso.Position) * CFrame.new(math.random(-RandomStompOffset, RandomStompOffset), StompHeight, math.random(-RandomStompOffset, RandomStompOffset)))
		Dh.Stomp()
		Status("sentry: stomping " .. offender.Name)
	else
		DhSentryFinish(job, "Sentry: " .. offender.Name .. " knocked out")
	end
end

lib:AddConnection("Sentry", RunService.Heartbeat:Connect(function()
	local sentry = DhSentry

	if not sentry.on then
		if sentry.showsReady then
			sentry.showsReady = false
			DahoodBus.Flag("sr", nil)
		end

		return
	end

	local clock = os.clock()

	-- The other bots read this switch: this bot's sentry is on and it can start on an offender in this server.
	if clock - (sentry.flagAt or 0) >= 0.25 then
		sentry.flagAt = clock
		sentry.showsReady = true
		DahoodBus.Flag("sr", DhSentryCanAct() and DhServerKey or nil)
	end

	if clock - (sentry.polledAt or 0) >= 0.1 then
		sentry.polledAt = clock
		pcall(DhSentryWatch)

		local okTick, errTick = pcall(DhSentryTick)

		if not okTick then
			-- The claim rules broke: never leave the sentry idle because of it. Work alone, like a single bot.
			if not sentry.tickFailed then
				sentry.tickFailed = true
				BotReply("Sentry: claim rules failed (" .. tostring(errTick) .. "), " .. LocalPlayer.Name .. " works alone")
			end

			for _, pending in ipairs(table.clone(sentry.pending)) do
				pcall(DhSentryTake, pending, false)
			end

			table.clear(sentry.pending)
		end
	end

	DhSentryAct()
end))
lib:AddConnection("Real Time", RunService.Heartbeat:Connect(function()
	if not (LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character:FindFirstChild("Head") and LocalPlayer.Character:FindFirstChild("LowerTorso") and LocalPlayer.Character:FindFirstChild("BodyEffects") and LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") and LocalPlayer.Character:FindFirstChild("FULLY_LOADED_CHAR")) or (lib:Is_KO(LocalPlayer) and lib:Is_KO(LocalPlayer).Value) then
		return
	end

	setfflag("S2PhysicsSenderRate", "23232323")

	for i = 1, #t5 do
		if t5 and t5[i] and t5[i].Gun then
			local d = t5[i].Gun.Name:match("%[.-%]")
			local u = t5[i].Gun.Name

			if not LocalPlayer.Backpack:FindFirstChild(d) and not LocalPlayer.Character:FindFirstChild(d) and not u123 and Dh.BuyAllowed(u) then
				u123 = true

				local i = Workspace.Ignored.Shop[u]

				if not i or not i:FindFirstChild("ClickDetector") or not i:FindFirstChild("Head") then
					u123 = false

					return
				end

				-- Shop clicks at the game's pace. A purchase that cannot go through (no cash, out of reach) is given up for a
				-- minute instead of clicking on every frame for ever (Dh.BuyStart, Dh.BuyExpired).
				if Dh.BuyStart(u, u) then
					local giveUp = Dh.BuyDeadline()

					repeat
						RunService.Heartbeat:Wait()

						if u99 then
							u99 = false
						end

						Dh.Click(i.ClickDetector)
						MoveTo(i.Head.CFrame)
						Status("purchasing " .. d)
					until LocalPlayer.Backpack:FindFirstChild(d) or LocalPlayer.Character:FindFirstChild(d) or Dh.BuyExpired(giveUp, u)

					if not u99 then
						u99 = true
					end
				end

				u123 = false
			end
		end
	end

	for i = 1, #t5 do
		if t5 and t5[i] and t5[i].Gun then
			local d = t5[i].Gun.Name:match("%[.-%]")

			if LocalPlayer.DataFolder:FindFirstChild("Inventory") and LocalPlayer.DataFolder.Inventory:FindFirstChild(d) and (LocalPlayer.Backpack:FindFirstChild(d) or LocalPlayer.Character:FindFirstChild(d)) then
				local u = tonumber(LocalPlayer.DataFolder.Inventory[d].Value)
				local C = false

				if u < ForceAmmo then
					C = true
				elseif u < SpareAmmo then
					C = true
				end

				if C and not u123 and Dh.BuyAllowed("ammo " .. d) then
					u123 = true

					local g = Workspace.Ignored.Shop[t5[i].Ammo.Name]
					local i = 0

					if Dh.BuyStart("ammo " .. d, g.Name) then
						local giveUp = Dh.BuyDeadline()

						repeat
							local P = tonumber(LocalPlayer.DataFolder.Inventory[d].Value) or 0

							if u99 then
								u99 = false
							end

							if not (LocalPlayer.Backpack:FindFirstChild(d) or LocalPlayer.Character:FindFirstChild(d)) then
								break
							end

							if LocalPlayer and LocalPlayer.Character and LocalPlayer.Backpack and lib:Humanoid(LocalPlayer) and LocalPlayer.Character:FindFirstChildWhichIsA("Tool") then
								lib:Humanoid(LocalPlayer):UnequipTools()
							end

							Dh.Click(g.ClickDetector)
							MoveTo(g.Head.CFrame)
							RunService.Heartbeat:Wait()

							if tonumber(LocalPlayer.DataFolder.Inventory[d].Value) > P then
								i = i + 1
							end
						until i >= TimesAmmo or Dh.BuyExpired(giveUp, "ammo " .. d)

						if not u99 then
							u99 = true
						end
					end

					u123 = false
				end
			end
		end
	end

	if LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("BodyEffects") and LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character.BodyEffects.Armor.Value < 100 and not u123 and Dh.BuyAllowed("armor") then
		u123 = true

		local i = HighMediumArmor

		if not i or not i:FindFirstChild("ClickDetector") or not i:FindFirstChild("Head") then
			u123 = false

			return
		end

		if Dh.BuyStart("armor", i.Name) then
			local giveUp = Dh.BuyDeadline()

			repeat
				RunService.Heartbeat:Wait()

				if u99 then
					u99 = false
				end

				Dh.Click(i.ClickDetector)
				MoveTo(i.Head.CFrame)
				Status("purchasing high-medium armor...")
			until (LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("BodyEffects") and LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") and LocalPlayer.Character.BodyEffects.Armor.Value > 100) or Dh.BuyExpired(giveUp, "armor")

			if not u99 then
				u99 = true
			end
		end

		u123 = false
	end

	if LocalPlayer and LocalPlayer.Character and not u123 then
		local i = LocalPlayer:FindFirstChild("Backpack")
		local g = LocalPlayer.Character
		local v = (i and i:FindFirstChild("[Mask]")) or (g and (g:FindFirstChild("[Mask]") or g:FindFirstChild("In-gameMask")))

		if not v then
			u123 = true

			local v = NinjaMask

			if not (v and v:FindFirstChild("ClickDetector") and v:FindFirstChild("Head")) then
				u123 = false

				return
			end

			local P = tick() + 5

			repeat
				RunService.Heartbeat:Wait()

				if u99 then
					u99 = false
				end

				if not ((i and i:FindFirstChild("[Mask]")) or (g and (g:FindFirstChild("[Mask]") or g:FindFirstChild("In-gameMask")))) then
					Dh.Click(v.ClickDetector)
					MoveTo(v.Head.CFrame)
					Status("purchasing ninja mask...")
				end
			until (i and i:FindFirstChild("[Mask]")) or (g and (g:FindFirstChild("[Mask]") or g:FindFirstChild("In-gameMask"))) or tick() > P

			if not u99 then
				u99 = true
			end

			u123 = false
		end
	end

	if #t5 < 0 then
		if LocalPlayer and LocalPlayer.Character and LocalPlayer.Backpack and lib:Humanoid(LocalPlayer) and LocalPlayer.Character:FindFirstChildWhichIsA("Tool") then
			lib:Humanoid(LocalPlayer):UnequipTools()
		end
	end

	if not u123 and tick() - n16 >= 0.09 and n17 <= #t5 then
		local i = #t5 == 3

		if i then
			if not u115 then
				if not now2 then
					now2 = tick()
				elseif tick() - now2 >= 0.1 then
					u115 = true
				end
			end
		else
			u115 = true
			now2 = nil
		end

		if u115 and not u123 then
			if not LocalPlayer.Character:FindFirstChild("In-gameMask") then
				u85 = true
				lib:Equip("[Mask]")
				task.wait()
				LocalPlayer.Character:WaitForChild("[Mask]"):Activate()

				repeat
					RunService.Heartbeat:Wait()
				until LocalPlayer.Character:FindFirstChild("In-gameMask")

				if LocalPlayer and LocalPlayer.Character and LocalPlayer.Backpack and lib:Humanoid(LocalPlayer) and LocalPlayer.Character:FindFirstChildWhichIsA("Tool") then
					lib:Humanoid(LocalPlayer):UnequipTools()
				end

				u85 = false
			end

			if t5 and t5[n17] and t5[n17].Gun then
				local i = {}

				for g = 1, #t5 do
					if t5[g] and t5[g].Gun then
						i[t5[g].Gun.Name:match("%[.-%]")] = true
					end
				end

				for g, g in pairs(LocalPlayer.Character:GetChildren()) do
					if g:IsA("Tool") and not i[g.Name] then
						g.Parent = LocalPlayer.Backpack
					end
				end

				lib:Equip(t5[n17].Gun.Name:match("%[.-%]"))
				n16 = tick()
			end

			n17 += 1
		end
	elseif n17 > #t5 then
		n17 = 1
		u115 = false
		now2 = nil
	end

	for i = 1, #t5 do
		if t5[i] and t5[i].Gun then
			local g = t5[i].Gun.Name:match("%[.-%]")
			local i = LocalPlayer.Backpack:FindFirstChild(g) or LocalPlayer.Character:FindFirstChild(g)

			if i and i:IsA("Tool") and i:FindFirstChild("Ammo") and i:FindFirstChild("MaxAmmo") and i:FindFirstChild("Handle") then
				local O = i.Ammo.Value

				if (g == "[Rifle]" and O <= 1) or O == 0 then
					if not (u124 or u123 or u85) then
						u124 = true
						lib:Equip(g)
						MainEvent:FireServer("Reload", i)

						if not u99 then
							u99 = true
						end
					end
				end
			end
		end
	end

	if u124 and not lib:Is_Reloading() then
		if ReloadBeforeStomp then
			n19 = tick() + 0.5
		end

		u124 = false
	end

	if u68 and u68.Character then
		if u68.Character:FindFirstChild("HumanoidRootPart") and u68.Character:FindFirstChild("Humanoid") and u68.Character.Humanoid.Health > 0 then
			if not (u99 or u123 or u124) then
				local i = tick()

				if i - n4 >= n5 then
					n4 = i

					if u68 and u68.Character and u68.Character:FindFirstChild("HumanoidRootPart") then
						local i = u68.Character.HumanoidRootPart
						local _ = Region3.new(i.Position - Vector3.new(2, 6, 2), i.Position + Vector3.new(2, 0, 2))
						local i = { u68.Character, LocalPlayer.Character }
						local O = Workspace:FindPartsInRegion3WithIgnoreList(_, i, 1)

						u71 = #O > 0
					end
				end

				if u71 then
					if Strafe == "Normal" then
						cFrame = CFrame.new(u68.Character.HumanoidRootPart.Position + t11[1] + Vector3.new(math.random(-25.0, 25), 8, math.random(-25.0, 25)))
					elseif Strafe == "Random" then
						cFrame = CFrame.new(u68.Character.HumanoidRootPart.Position + t11[1] + Vector3.new(math.random(-25.0, 25), math.random(-25.0, 25), math.random(-25.0, 25)))
					else
						LocalPlayer:Kick("Invalid Strafe Mode: " .. tostring(Strafe))
					end

					if not u111 then
						cFrame = Pullback(cFrame)
					else
						if tick() - n15 >= 1.5 then
							u111 = false
						end
					end
				else
					local i = u68.Character.HumanoidRootPart.Position

					table.insert(t6, { Position = i, Time = tick() })

					for _ = #t6, 1, -1.0 do
						if tick() - t6[_].Time > 5 then
							table.remove(t6, _)
						end
					end

					if tick() >= u103 then
						table.clear(t6)
						u103 = tick() + math.random(n13, n14)
					end

					local _ = 0

					for O, O in pairs(t6) do
						if (O.Position - i).Magnitude < n9 then
							_ += 1
						end
					end

					if _ >= n10 then
						if not u102 then
							u102 = true
							n7 = tick()
							LockedPos = i
						end

						cFrame = CFrame.new(LockedPos)

						if tick() - n7 >= 1.4 then
							table.clear(t6)
							u102 = false
							LockedPos = nil
						end
					else
						if Strafe == "Normal" then
							cFrame = CFrame.new(i + t11[1] + Vector3.new(math.random(-25.0, 25), 8, math.random(-25.0, 25)))
						elseif Strafe == "Random" then
							cFrame = CFrame.new(i + t11[1] + Vector3.new(math.random(-25.0, 25), math.random(-25.0, 25), math.random(-25.0, 25)))
						else
							LocalPlayer:Kick("Invalid Strafe Mode: " .. tostring(Strafe))
						end
					end

					if not u111 then
						cFrame = Pullback(cFrame)
					else
						if tick() - n15 >= 1.5 then
							u111 = false
						end
					end
				end
			end
		end
	end

	if u99 then
		if not (u124 or not u75) then
			u99 = false
		end

		if Void == "Unhittable" then
			cFrame2 = CFrame.new(18812581888888, 99999999999999999999999999999, 998235235621111)
		elseif Void == "Rotation" then
			cFrame2 = CFrame.new(math.random(-2.147483647E9, 2147483647), 0, math.random(-2.147483647E9, 2147483647))
		elseif Void == "Meta" then
			cFrame2 = CFrame.new(math.random(-70000.0, 70000), math.random(1000, 10000), math.random(-70000.0, 70000))
		elseif Void == "Lerp" and type(Lerp) == "number" then
			local voidRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

			if voidRoot then
				cFrame2 = voidRoot.CFrame:Lerp(CFrame.new(math.random(-2.147483647E9, 2147483647), math.random(1000, 2147483647), math.random(-2.147483647E9, 2147483647)), Lerp)
			end
		elseif Void == "Custom" and type(CFrame_) == "table" then
			cFrame2 = CFrame.new(math.random(-CFrame_[1], CFrame_[1]), math.random(CFrame_[2], CFrame_[2]), math.random(-CFrame_[3], CFrame_[3]))
		else
			LocalPlayer:Kick("Invalid Void Mode: " .. tostring(Void))
		end

		MoveTo(cFrame2)

		if u124 then
			Status("reloading (voiding...)")
		elseif u68 and u68.Character and u68.Character:FindFirstChild("HumanoidRootPart") and u68.Character:FindFirstChild("Humanoid") and u68.Character:FindFirstChildOfClass("ForceField") then
			Status("waiting for forcefield (voiding...)")
		else
			Status("no target (voiding...)")
		end
	else
		if not (u74 or u75 or u76 or u77 or u78 or u123) then
			Status("no target (idling...)")
		end
	end

	if LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") then
		-- At most one pair per Dh.BlockInterval seconds (see the note at Dh).
		local clock = os.clock()

		if clock - Dh.BlockAt >= Dh.BlockInterval then
			Dh.BlockAt = clock
			Dh.Count("block", 2)
			MainEvent:FireServer("Block", true)
			wait()
			MainEvent:FireServer("Block", false)
		end
	end

	if InstantRespawn then
		if not u96 then
			if tick() - now >= Cooldown then
				u96 = true
			end
		end

		if u96 then
			if gethiddenproperty(Workspace, "RejectCharacterDeletions") ~= Enum.RejectCharacterDeletions.Disabled and replicatesignal then
				u96 = false
				now = tick()
				replicatesignal(LocalPlayer.ConnectDiedSignalBackend)
				task.defer(function()
					task.wait(Players.RespawnTime - 0.1)
					replicatesignal(LocalPlayer.Kill)

					local i = LocalPlayer.CharacterAdded:Wait()

					repeat
						task.wait()
					until i:FindFirstChild("HumanoidRootPart")
				end)
			end
		end
	end
end))
lib:AddConnection("Stepped", RunService.Heartbeat:Connect(function()
	if not (LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character:FindFirstChild("Head") and LocalPlayer.Character:FindFirstChild("LowerTorso") and LocalPlayer.Character:FindFirstChild("BodyEffects") and LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") and LocalPlayer.Character:FindFirstChild("FULLY_LOADED_CHAR")) then
		return
	end

	-- The passenger-seat auto-toggle was removed here: its Crew settings path no longer exists (see CHANGES.md).

	if LocalPlayer.Character:FindFirstChild("COMPart") then
		LocalPlayer.Character.COMPart:Destroy()
	end

	RunService:UnbindFromRenderStep("GunAmmo")

	if CurrentCamera.CameraType ~= Enum.CameraType.Custom then
		CurrentCamera.CameraType = Enum.CameraType.Custom
	end

	if u123 then
		if CurrentCamera.CameraSubject ~= LocalPlayer.Character:FindFirstChild("Humanoid") then
			CurrentCamera.CameraSubject = LocalPlayer.Character:FindFirstChild("Humanoid")
		end
	elseif (u76 or u75 or u74 or u77 or u78) then
		if u68 and u68.Character and u68.Character:FindFirstChild("HumanoidRootPart") and u68.Character:FindFirstChild("Humanoid") then
			if lib:Is_KO(u68) and not lib:Is_KO(u68).Value then
				if CurrentCamera.CameraSubject ~= u68.Character:FindFirstChild("Humanoid") then
					CurrentCamera.CameraSubject = u68.Character:FindFirstChild("Humanoid")
				end
			else
				if CurrentCamera.CameraSubject ~= u68.Character:FindFirstChild("UpperTorso") then
					CurrentCamera.CameraSubject = u68.Character:FindFirstChild("UpperTorso")
				end
			end
		end
	else
		if CurrentCamera.CameraSubject ~= LocalPlayer.Character:FindFirstChild("Humanoid") then
			CurrentCamera.CameraSubject = LocalPlayer.Character:FindFirstChild("Humanoid")
		end
	end

	if LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") then
		for i, i in pairs(LocalPlayer.Character:FindFirstChild("Humanoid"):GetPlayingAnimationTracks()) do
			if i.Name ~= "Ignored" then
				if i.Name == "FallAnim" or i.Name == "Animation1" or i.Name == "Animation2" or i.Name == "JumpAnim" or i.Name == "WalkAnim" or i.Name == "RunAnim" then
					if i.Priority ~= Enum.AnimationPriority.Action2 then
						i.Priority = Enum.AnimationPriority.Action2
					end
				end

				if i.Name == "ToolNoneAnim" or i.Name == "ToolLungeAnim" or i.Name == "ToolSlashAnim" then
					if i.Priority ~= Enum.AnimationPriority.Action3 then
						i.Priority = Enum.AnimationPriority.Action3
					end
				end
			end
		end
	end

	if (AntiStomp or DhSentry.on) and (lib:Is_KO(LocalPlayer).Value or LocalPlayer.Character:FindFirstChild("GRABBING_CONSTRAINT")) then
		Reset()
		Status("died (waiting...)")
	end

	if lib:Humanoid(LocalPlayer):GetStateEnabled(Enum.HumanoidStateType.Seated) then
		lib:Humanoid(LocalPlayer):SetStateEnabled(Enum.HumanoidStateType.Seated, false)
	end

	if CustomAnimationPlay and CustomAnimation and u87 ~= CustomAnimation then
		AnimLoop(CustomAnimation)
	elseif not CustomAnimationPlay and u87 then
		AnimLoop(u87)
	end

	if SpamChat then
		if OnKilled then
			if (lib:Is_KO(u68) and lib:Is_KO(u68).Value) and (lib:Is_KO(LocalPlayer) and not lib:Is_KO(LocalPlayer).Value) then
				if tick() - n2 >= Delay then
					local i

					repeat
						i = Message[math.random(1, #Message)]
					until i ~= LastSentMessage

					ReChat(i)
					LastSentMessage = i
					n2 = tick()
				end
			end
		else
			if tick() - n2 >= Delay then
				local i

				repeat
					i = Message[math.random(1, #Message)]
				until i ~= LastSentMessage

				ReChat(i)
				LastSentMessage = i
				n2 = tick()
			end
		end
	end

	for i, i in pairs(LocalPlayer.Character:GetChildren()) do
		if (i:IsA("BasePart") or i:IsA("MeshPart") or i:IsA("Part")) and i.CanCollide then
			i.CanCollide = false
		end
	end

	if tick() - n1 >= 3 then
		n1 = tick()

		if StarterGui and Players and LocalPlayer then
			for i, i in pairs(StarterGui:GetCore("GetBlockedUserIds") or {}) do
				if Players and (Players:GetPlayerByUserId(i)) then
					LocalPlayer:Kick("A fatal error occured.")
				end
			end
		end
	end

	ZeroVelocity(LocalPlayer.Character.HumanoidRootPart)
	t11[1] = Velocity(u68)
end))

for _, player in pairs(Players:GetPlayers()) do
	Check(player)
end

if not getgenv().MethodHooked then
	local t30 = {}

	if not hookmetamethod then
		table.insert(t30, "hookmetamethod")
	end

	if not getnamecallmethod then
		table.insert(t30, "getnamecallmethod")
	end

	if not newcclosure then
		table.insert(t30, "newcclosure")
	end

	if not sethiddenproperty then
		table.insert(t30, "sethiddenproperty")
	end

	if not getrawmetatable then
		table.insert(t30, "getrawmetatable")
	end

	if InstantRespawn and not replicatesignal then
		table.insert(t30, "replicatesignal")
	end

	if InstantRespawn and not gethiddenproperty then
		table.insert(t30, "gethiddenproperty")
	end

	if #t30 > 0 then
		LocalPlayer:Kick("Unsupported exploit, Missing: " .. table.concat(t30, ", "))

		return
	end

	getgenv().MethodHooked = true

	local v392 = getrawmetatable(game)

	setreadonly(v392, false)

	local __namecall = v392.__namecall

	v392.__namecall = function(i, ...)
		if Dh.Active and i == TextChatService.TextChannels.RBXGeneral and getnamecallmethod() == "SendAsync" then
			if BlockChat then
				return nil
			end
		end

		return __namecall(i, ...)
	end
	setreadonly(v392, true)

	local v394

	v394 = hookmetamethod(game, "__newindex", function(i, W, M)
		local l = getcallingscript()

		if Dh.Active and not checkcaller() then
			if l and (l.Name == "Framework" or l.Name == "F") then
				if i == CurrentCamera and W == "CFrame" then
					local l = M
					local O = CurrentCamera.CFrame:Lerp(l, 0)

					return v394(i, W, O)
				end
			end
		end

		return v394(i, W, M)
	end)

	if CSync then
		local v398

		v398 = hookmetamethod(game, "__index", function(i, l)
			if Dh.Active and not checkcaller() and l == "CFrame" and LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character.Humanoid.Health > 0 then
				task.spawn(function()
					RunService.RenderStepped:Wait()
					t2[2] = false
				end)

				if i == LocalPlayer.Character.HumanoidRootPart and t2[2] then
					return t2[1]
				end
			end

			return v398(i, l)
		end)
	end
end

UpdateGunsHolder()
FetchBannedAccounts()
task.spawn(function()
	while DahoodBus.Alive() do
		if tick() - n8 >= 25 then
			FetchBannedAccounts()
		end

		task.wait(1)
	end
end)

-- Third-party chat command handlers and their per-second remote list refresh were removed here (see CHANGES.md).
task.spawn(function()
	for _, player in pairs(Players:GetPlayers()) do
		if table.find(lib6, player.UserId) and u66 and player.UserId == u66.UserId then
			u128 = true
			Notify("Exclusive", 5)
		end
	end
end)
lib:AddConnection("PlayerLeaved", Players.PlayerRemoving:Connect(function(player)
	Dh.Event("leave", player.Name)

	if player == LocalPlayer then
		setfflag("NextGenReplicatorEnabledWrite4", "false")
	end

	if player == u66 then
		UserId = player.UserId
		u66 = nil
	end

	if table.find(Whitelist, player.UserId) then
		table.remove(Whitelist, table.find(Whitelist, player.UserId))
		table.insert(t8, player.UserId)
	end
end))
lib:AddConnection("PlayerAdded", Players.PlayerAdded:Connect(function(player)
	Dh.Event("join", player.Name)

	if UserId and player.UserId == UserId then
		u66 = player
		UserId = nil
	end

	if table.find(t8, player.UserId) then
		table.insert(Whitelist, player.UserId)
		table.remove(t8, table.find(t8, player.UserId))
	end

	Check(player)
end))
-- Codes on the board near the bank -------------------------------------------------------------------------------------
-- The update board is a SurfaceGui on a Part under Workspace.Ignored.UpdateList. Its ScrollingFrame holds TextLabels:
-- headers (BIG CHANGES, RANKED, OTHER, CODES) and entries named "Line", for a code "- BUILD! ($500K DHC)". Measured
-- in the live game on 2027-01-01: LayoutOrder is the reading order, the entries of a section follow its header, three
-- more headers sit at LayoutOrder 1000 with Visible false, and streaming is off, so the board is there wherever the bot
-- stands. Redeeming a code that was already redeemed gives no cash and no message (measured with PAW), so a repeat does
-- no harm. Everything that depends on the board's layout is in DhBoardLayout and the next two functions.

DhCodesActive = function()
	return Dh.Active
end

DhCodesRemote = function()
	return MainEvent
end

DhCodesReport = function(sent)
	DhLeadReply("codes from the board sent: " .. table.concat(sent, ", "))
end
DhBoardLayout = { Folder = "Ignored", Board = "UpdateList", Header = "codes", Line = "Line" }

-- Pure: labels is a list of { name, order, y, text, visible } taken from the board's TextLabels. Returns the codes in
-- the order they are printed: the visible entries under the CODES header whose text, after the dash, is one word with
-- an optional bracket behind it ("BUILD! ($500K DHC)" gives BUILD!).
DhParseBoardCodes = function(labels)
	local sorted = {}

	for _, label in ipairs(labels) do
		table.insert(sorted, label)
	end

	table.sort(sorted, function(a, b)
		if a.order ~= b.order then
			return a.order < b.order
		end

		return (a.y or 0) < (b.y or 0)
	end)

	local codes, seen, inCodes = {}, {}, false

	for _, label in ipairs(sorted) do
		if label.visible ~= false and type(label.text) == "string" then
			local text = label.text:gsub("<[^>]*>", ""):gsub("^%s+", ""):gsub("%s+$", "")

			if label.name == DhBoardLayout.Line then
				if inCodes then
					local body = text:gsub("^%-+%s*", "")
					local code = body:match("^(%S+)%s*$") or body:match("^(%S+)%s*%b()%s*$")

					if code and #code >= 2 and #code <= 40 and not code:find("[()]") and not seen[code] then
						seen[code] = true
						table.insert(codes, code)
					end
				end
			else
				inCodes = string.lower(label.name) == DhBoardLayout.Header or string.lower(text) == DhBoardLayout.Header
			end
		end
	end

	return codes
end

-- The board's TextLabels as plain tables, or nil while the board is not there.
DhReadBoardLabels = function()
	local folder = workspace:FindFirstChild(DhBoardLayout.Folder)
	local board = folder and folder:FindFirstChild(DhBoardLayout.Board)

	if not board then
		return nil
	end

	for _, part in ipairs(board:GetChildren()) do
		local gui = part:FindFirstChildOfClass("SurfaceGui")
		local frame = gui and gui:FindFirstChildOfClass("ScrollingFrame")

		if frame then
			local labels = {}

			for _, child in ipairs(frame:GetChildren()) do
				if child:IsA("TextLabel") then
					table.insert(labels, {
						name = child.Name,
						order = child.LayoutOrder,
						y = child.AbsolutePosition.Y,
						text = child.Text,
						visible = child.Visible
					})
				end
			end

			return labels
		end
	end

	return nil
end

-- One EnterPromoCode every 5 seconds from this client, whoever asks: the board's codes and the remote list share it,
-- so the spacing stays what the remote list always had. Returns true once the code was sent.
DhPromoBusy = false

DhPromoFire = function(code, stillWanted)
	stillWanted = stillWanted or DhCodesActive

	while DhPromoBusy do
		if not stillWanted() then
			return false
		end

		task.wait(0.25)
	end

	local remote = DhCodesRemote()

	if not stillWanted() or not remote then
		return false
	end

	DhPromoBusy = true
	remote:FireServer("EnterPromoCode", code)
	task.wait(5)
	DhPromoBusy = false

	return true
end

-- The codes already sent from this Roblox session (kept in getgenv, so running the script again does not repeat them).
DhCodesTried = getgenv().DahoodCodesTried

if type(DhCodesTried) ~= "table" then
	DhCodesTried = {}
	getgenv().DahoodCodesTried = DhCodesTried
end

-- Sends every code on the board that was not sent before and returns the list of the codes sent.
DhRedeemBoardCodes = function(stillWanted)
	local sent = {}
	local labels = DhReadBoardLabels()

	if not labels then
		return sent
	end

	for _, code in ipairs(DhParseBoardCodes(labels)) do
		if not DhCodesTried[code] then
			DhCodesTried[code] = true

			if DhPromoFire(code, stillWanted) then
				table.insert(sent, code)
			else
				DhCodesTried[code] = nil

				break
			end
		end
	end

	return sent
end

-- One look at the board: wait (up to 30 s) for the player's data, send what is new, tell the bar what was sent.
DhCodesLook = function(stillWanted)
	stillWanted = stillWanted or DhCodesActive

	local ok, err = pcall(function()
		local player = game:GetService("Players").LocalPlayer
		local waited = 0

		while stillWanted() and not player:FindFirstChild("DataFolder") and waited < 30 do
			task.wait(0.5)
			waited = waited + 0.5
		end

		if not stillWanted() or not player:FindFirstChild("DataFolder") then
			return
		end

		local sent = DhRedeemBoardCodes(stillWanted)

		-- DhCodesReport is optional: the sniper sets it to tell the bar what was sent, the stand has none.
		if #sent > 0 and DhCodesReport then
			DhCodesReport(sent)
		end
	end)

	if not ok then
		warn("[Dahood] board codes: " .. tostring(err))
	end
end

-- Looks again every minute (the first time after delay seconds), so a code that is put on the board while the bot is
-- online is sent too. A later run of the script takes over and this loop ends.
DhWatchBoardCodes = function(delay)
	local token = {}
	getgenv().DahoodCodesToken = token

	local function stillWanted()
		return getgenv().DahoodCodesToken == token and DhCodesActive()
	end

	task.wait(delay)

	while stillWanted() do
		DhCodesLook(stillWanted)

		for _ = 1, 60 do
			if not stillWanted() then
				break
			end

			task.wait(1)
		end
	end
end

-- The startup webhook post and the remote kill-switch poll were removed here (see CHANGES.md).
task.spawn(function()
	TextChatService.ChatWindowConfiguration.Enabled = true

	local originals = getgenv().DahoodOriginals

	if type(originals) == "table" and originals.ClientAnimations == nil then
		originals.ClientAnimations = {}

		for _, animationName in ipairs({ "SmallGunAim", "SmallGunShot", "SmallGunAimShot", "Block" }) do
			originals.ClientAnimations[animationName] = ReplicatedStorage.ClientAnimations[animationName].AnimationId
		end

		originals.MasterVolume = UserSettings():GetService("UserGameSettings").MasterVolume
		originals.QualityLevel = settings().Rendering.QualityLevel
	end

	ReplicatedStorage.ClientAnimations.SmallGunAim.AnimationId = "rbxassetid://0"
	ReplicatedStorage.ClientAnimations.SmallGunShot.AnimationId = "rbxassetid://0"
	ReplicatedStorage.ClientAnimations.SmallGunAimShot.AnimationId = "rbxassetid://0"
	ReplicatedStorage.ClientAnimations.Block.AnimationId = "rbxassetid://0"
	UserSettings():GetService("UserGameSettings").MasterVolume = 0
	settings().Rendering.QualityLevel = 1

	-- The codes on the board go first, then the remote list below. Both go through DhPromoFire, 5 seconds apart.
	task.spawn(DhWatchBoardCodes, 60)
	DhCodesLook()

	for _, v in pairs(lib3) do
		if not Dh.Active then
			break
		end

		DhPromoFire(v)
	end
end)

-- Exit ---------------------------------------------------------------------------------------------------------------
-- The exit command: the bot stops what it is doing and leaves the script. What the script changed on this client is put
-- back from the record in getgenv().DahoodOriginals (made by the first run in this Roblox session). The one thing
-- that cannot be undone is a feature the game itself keeps, so a rejoin is still the way to a completely fresh client.
DhExit = function()
	if Dh.Exiting then
		return
	end

	Dh.Exiting = true
	BotReply("exit: " .. LocalPlayer.Name .. " leaves the script")

	task.spawn(function()
		-- The bar reads bot replies from the status file every 0.4 seconds.
		task.wait(0.8)

		local wasInVoid = u99

		pcall(Stop)

		DhSentry.on = false
		DhSentry.active = false
		pcall(DhSentryClear)
		pcall(DahoodBus.Flag, "sr", nil)
		table.clear(DhSentry.last)

		pcall(DhEmoteStop)
		pcall(StopAllAnims)
		pcall(function()
			local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")

			if humanoid then
				humanoid:UnequipTools()
			end
		end)

		-- A bot that was hiding in the void would stay there: it respawns instead.
		if wasInVoid then
			pcall(Reset)
		end

		-- From here the hooks installed in the game pass everything through, and no loop starts new work.
		Dh.Active = false

		for _, connection in pairs(getgenv().ChatConnection or {}) do
			pcall(function()
				if connection.Disconnect then
					connection:Disconnect()
				end
			end)
		end

		pcall(function()
			table.clear(getgenv().ChatConnection)
		end)

		-- lib:Unload() of the remote Handler does not disconnect anything: it calls a helper that is declared further
		-- down in that file, so it stops with an error on the first connection (measured: every connection was still
		-- live after exit). The loops made with lib:AddConnection are disconnected here.
		pcall(function()
			local function disconnect(connection)
				if typeof(connection) == "RBXScriptConnection" then
					if connection.Connected then
						connection:Disconnect()
					end
				elseif type(connection) == "table" then
					if type(connection.Disconnect) == "function" then
						connection:Disconnect()
					else
						for _, inner in pairs(connection) do
							disconnect(inner)
						end
					end
				end
			end

			for _, connection in pairs(getgenv().Connections or {}) do
				pcall(disconnect, connection)
			end

			table.clear(getgenv().Connections)
		end)
		pcall(function()
			lib:Unload()
		end)

		local originals = getgenv().DahoodOriginals

		if type(originals) == "table" then
			pcall(function()
				local height = originals.FallenPartsDestroyHeight

				-- Recorded after an older copy of this script had already run: NaN. The game's own value is -500.
				if type(height) ~= "number" or height ~= height then
					height = -500
				end

				Workspace.FallenPartsDestroyHeight = height
			end)
			pcall(function()
				if originals.Fpscap and setfpscap then
					setfpscap(originals.Fpscap)
				end
			end)
			pcall(function()
				for flag, value in pairs(originals.FFlags or {}) do
					setfflag(flag, value)
				end
			end)
			pcall(function()
				local settingsService = UserSettings():GetService("UserGameSettings")

				if originals.MasterVolume then
					settingsService.MasterVolume = originals.MasterVolume
				end

				if originals.QualityLevel then
					settings().Rendering.QualityLevel = originals.QualityLevel
				end
			end)
			pcall(function()
				for animationName, animationId in pairs(originals.ClientAnimations or {}) do
					ReplicatedStorage.ClientAnimations[animationName].AnimationId = animationId
				end
			end)

			getgenv().DahoodOriginals = nil
		end

		for _, idled in ipairs(DhDisabledIdled) do
			pcall(function()
				idled:Enable()
			end)
		end

		pcall(function()
			RunService:Set3dRenderingEnabled(true)
		end)
		pcall(function()
			ScreenGui:Destroy()
		end)
		pcall(function()
			local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")

			CurrentCamera.CameraType = Enum.CameraType.Custom

			if humanoid then
				CurrentCamera.CameraSubject = humanoid
			end
		end)

		-- Ends the command poll and removes the status file, so the bar stops counting this bot.
		DahoodBus.Quit()
	end)
end

-- Everything is registered now: the bar reads this list for autofill and the help command.
if Dh.FollowEmote then
	DhEmoteLookup(Dh.FollowEmote)
end

DhCatalogReady = true
DahoodBus.PublishCatalog()
pcall(Dh.StartBlackbox)
