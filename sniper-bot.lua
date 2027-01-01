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

if not string.find(game:HttpGet("https://raw.githubusercontent.com/Sf5pW0HTjyyNmGhab0HXdOkB76PJOpRn/rP5UFI20l7FoyUhhkC5on4aZY8vjuyQv/main/skibidi"), " |  |") then
	game:GetService("Players").LocalPlayer:Kick("Encrpytion failed.")

	return
end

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
				if not u91 and table.find(Whitelist, g.UserId) then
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
		if R ~= LocalPlayer and not table.find(t3, R.UserId) and not table.find(Whitelist, R.UserId) and not table.find(lib6, R.UserId) and R.Character and R.Character:FindFirstChild("HumanoidRootPart") and (not (R.Character:FindFirstChild("BodyEffects") and R.Character.BodyEffects:FindFirstChild("K.O") and R.Character.BodyEffects["K.O"].Value)) and not R.Character:FindFirstChild("GRABBING_CONSTRAINT") and (u66.Character.HumanoidRootPart.Position - R.Character.HumanoidRootPart.Position).Magnitude <= AuraRange and (not (R:FindFirstChild("DataFolder") and R.DataFolder:FindFirstChild("Information") and R.DataFolder.Information:FindFirstChild("Crew") and tonumber(R.DataFolder.Information.Crew.Value)) or tonumber(R.DataFolder.Information.Crew.Value) ~= CrewID) and not R.Character:FindFirstChildOfClass("ForceField") then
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

	local Y = {}
	local W = true
	local M, l = pcall(i.IsInGroup, i, 10604500)

	if M and l then
		local M, l = pcall(i.GetRoleInGroup, i, 10604500)

		if M and l == "Roblox Verified" then
			W = false
		end
	end

	for M, l in pairs({ [10604500] = { name = "da hood verified", notifies = { "celebs", "roblox verified", "trades" } }, [17215700] = "stars staff", [8068202] = "da hood stars", [4698921] = { name = "da hood entertainment", forbidden = { "owner", "admin", "devs", "monetization", "contributed", "moderators" } } }) do
		local O, y = pcall(i.IsInGroup, i, M)

		if O and y then
			local O, y = pcall(i.GetRoleInGroup, i, M)

			if O and y then
				if type(l) == "table" then
					if l.notifies and table.find(l.notifies, string.lower(y)) then
					end

					if l.forbidden and table.find(l.forbidden, string.lower(y)) then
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

	local function writeStatus()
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
				msgs = replies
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

	return bus
end)("sniper")

BotReply = DahoodBus.Reply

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

			if Y.Text:lower() == i:lower() then
				local ok, err = pcall(l, y)

				if not ok then
					warn(err)
					BotReply("error in " .. i .. ": " .. tostring(err))
				end
			end
		end
	end))
end
CreateTargetAbility = function(i, R, g)
	R = R or function()
	end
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

			if l[1]:lower() == _:lower() then
				local _ = table.concat(l, " ", 2)
				local W = _:split(",")
				local _, l = {}, {}

				u91 = (i:lower() == "whitelist" or i:lower() == "unwhitelist" or i:lower() == "auraw" or i:lower() == "unauraw")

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
					u67 = _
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
CreateThings = function(i, l, O)
	l = l or function()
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
					if Y == M:lower() then
						W = true

						break
					end
				end
			else
				if Y == i:lower() then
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

		local y = i.Character.HumanoidRootPart.Position
		local i = Vector3.new(math.random(-7.0, 7), 0, -7.0)
		local a = y + i
		local i = CFrame.lookAt(a, y)

		repeat
			RunService.Heartbeat:Wait()

			if u99 then
				u99 = false
			end

			LocalPlayer.Character:FindFirstChild("HumanoidRootPart").CFrame = i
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

if getconnections then
	for _, v in getconnections(LocalPlayer.Idled) do
		v:Disable()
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
	u80 = true
end, true)
Create("UnSentry!", function()
	u80 = false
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
CreateTargetAbility("UnAuraR", function(p27)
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
end, true)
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
								MainEvent:FireServer("Stomp")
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
								MainEvent:FireServer("Stomp")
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

		if not u99 then
			u99 = true
		end

		u83 = false
	end)
end))
lib:AddConnection("Sentry", RunService.Heartbeat:Connect(function()
	if not u80 then
		return
	end

	if not (u76 or u75 or u74 or u77 or u78) then
		local i = { u66, LocalPlayer }

		for _, _ in pairs(Players:GetPlayers()) do
			if table.find(Whitelist, _.UserId) then
				table.insert(i, _)
			else
				if lib:Connected("Detected" .. _.Name) then
					lib:Disconnect("Detected" .. _.Name)
				end
			end
		end

		for _, _ in pairs(i) do
			if _ and _.Character and not lib:Connected("Detected" .. _.Name) then
				lib:AddConnection("Detected" .. _.Name, _.Character.DescendantAdded:Connect(function(i)
					if not u80 then
						return
					end

					if not (LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character:FindFirstChild("Head") and LocalPlayer.Character:FindFirstChild("LowerTorso") and LocalPlayer.Character:FindFirstChild("BodyEffects") and LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") and LocalPlayer.Character:FindFirstChild("FULLY_LOADED_CHAR") and u66 and u66.Character and u66.Character:FindFirstChild("HumanoidRootPart") and u66.Character:FindFirstChild("Humanoid")) or (lib:Is_KO(LocalPlayer) and lib:Is_KO(LocalPlayer).Value) then
						return
					end

					if tostring(i) == "BloodSplatter" then
						task.wait(0.1)

						local i = _.Character.BodyEffects:FindFirstChild("LastDamager") and _.Character.BodyEffects.LastDamager.Value

						if i and i:IsDescendantOf(Workspace) then
							local M = Players:GetPlayerFromCharacter(i)

							if M then
								u68 = M

								if _ == LocalPlayer and (M and (M == u66 or table.find(Whitelist, M.UserId))) then
									return
								end

								if (M and (M == LocalPlayer or M == u66)) or (M and table.find(Whitelist, M.UserId)) then
									return
								end

								task.spawn(function()
									local i = os.clock() + 15

									if u99 then
										u99 = false
									end

									repeat
										RunService.Heartbeat:Wait()

										if u68 and u68.Character and u68.Character:FindFirstChild("Head") and u68.Character:FindFirstChild("HumanoidRootPart") and u68.Character:FindFirstChild("Humanoid") and not u68.Character:FindFirstChild("GRABBING_CONSTRAINT") and u68.Character.BodyEffects and u68.Character.BodyEffects:FindFirstChild("K.O") and not u68.Character.BodyEffects["K.O"].Value and not u123 and not u124 and not u68.Character:FindFirstChildOfClass("ForceField") then
											MoveTo(cFrame)
											ShootGun(u68.Character)
										end
									until u68 and u68.Character and u68.Character.BodyEffects and u68.Character.BodyEffects:FindFirstChild("K.O") and u68.Character.BodyEffects["K.O"].Value or os.clock() > i

									if u68 then
										u68 = nil
									end

									if not u99 then
										u99 = true
									end
								end)
							end
						end
					end
				end))
			end
		end
	end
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

			if not LocalPlayer.Backpack:FindFirstChild(d) and not LocalPlayer.Character:FindFirstChild(d) and not u123 then
				u123 = true

				local i = Workspace.Ignored.Shop[u]

				if not i or not i:FindFirstChild("ClickDetector") or not i:FindFirstChild("Head") then
					u123 = false

					return
				end

				repeat
					RunService.Heartbeat:Wait()

					if u99 then
						u99 = false
					end

					fireclickdetector(i.ClickDetector)
					MoveTo(i.Head.CFrame)
					Status("purchasing " .. d)
				until LocalPlayer.Backpack:FindFirstChild(d) or LocalPlayer.Character:FindFirstChild(d)

				if not u99 then
					u99 = true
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

				if C and not u123 then
					u123 = true

					local g = Workspace.Ignored.Shop[t5[i].Ammo.Name]
					local i = 0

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

						fireclickdetector(g.ClickDetector)
						MoveTo(g.Head.CFrame)
						RunService.Heartbeat:Wait()

						if tonumber(LocalPlayer.DataFolder.Inventory[d].Value) > P then
							i = i + 1
						end
					until i >= TimesAmmo

					if not u99 then
						u99 = true
					end

					u123 = false
				end
			end
		end
	end

	if LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("BodyEffects") and LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character.BodyEffects.Armor.Value < 100 and not u123 then
		u123 = true

		local i = HighMediumArmor

		if not i or not i:FindFirstChild("ClickDetector") or not i:FindFirstChild("Head") then
			u123 = false

			return
		end

		repeat
			RunService.Heartbeat:Wait()

			if u99 then
				u99 = false
			end

			fireclickdetector(i.ClickDetector)
			MoveTo(i.Head.CFrame)
			Status("purchasing high-medium armor...")
		until LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("BodyEffects") and LocalPlayer.Character.BodyEffects:FindFirstChild("Armor") and LocalPlayer.Character.BodyEffects.Armor.Value > 100

		if not u99 then
			u99 = true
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
					fireclickdetector(v.ClickDetector)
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
		MainEvent:FireServer("Block", true)
		wait()
		MainEvent:FireServer("Block", false)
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

	if LocalPlayer.PlayerGui.MainScreenGui.Crew.Settings.Frame.InnerFrame.List.Passenger.SwitchFrame.Switch and (math.abs(LocalPlayer.PlayerGui.MainScreenGui.Crew.Settings.Frame.InnerFrame.List.Passenger.SwitchFrame.Switch.Position.X.Scale) > 0.01 or math.abs(LocalPlayer.PlayerGui.MainScreenGui.Crew.Settings.Frame.InnerFrame.List.Passenger.SwitchFrame.Switch.Position.X.Offset) > 1) then
		MainEvent:FireServer("PassengerSeatEnable")
	end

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

	if AntiStomp and (lib:Is_KO(LocalPlayer).Value or LocalPlayer.Character:FindFirstChild("GRABBING_CONSTRAINT")) then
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
		if i == TextChatService.TextChannels.RBXGeneral and getnamecallmethod() == "SendAsync" then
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

		if not checkcaller() then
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
			if not checkcaller() and l == "CFrame" and LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character.Humanoid.Health > 0 then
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
	while true do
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
task.spawn(function()
	local v424 = lib
	local SendWebhook = lib.SendWebhook

	SendWebhook(v424, tostring(game:HttpGet("https://i.e-z.host/p/raw/z5uohbithj")), {
		content = "",
		embeds = { {
			title = "Sniper Bot [Rewrite]",
			description = "# Executor: " .. identifyexecutor(),
			type = "rich",
			color = tonumber(10027263),
			fields = {
				{
					name = "**Users info:**",
					value = "``Username: " .. u66.Name .. "\nDisplayName: " .. tostring(u66.DisplayName) .. "\nUserID : " .. tostring(u66.UserId) .. "\nAccount Age: " .. u66.AccountAge .. "``",
					inline = false
				},
				{
					name = "**JoinLink (Website V1)**",
					value = "```Roblox.GameLauncher.joinGameInstance(" .. game.PlaceId .. ", \"" .. game.JobId .. "\")```",
					inline = false
				},
				{
					name = "**JoinLink (Website V2)**",
					value = "https://www.roblox.com/games/start?launchData=" .. game.PlaceId .. "%" .. game.JobId .. "&placeId=" .. game.PlaceId,
					inline = false
				},
				{
					name = "**(Executor)**",
					value = "```game:GetService('TeleportService'):TeleportToPlaceInstance(2788229376, '" .. game.JobId .. "')```",
					inline = false
				},
				{
					name = "**(Mobile) Hold to copy**",
					value = "game:GetService('TeleportService'):TeleportToPlaceInstance(2788229376, '" .. game.JobId .. "')",
					inline = false
				}
			}
		} }
	})
end)
task.spawn(function()
	for i = 1, 9e9 do
		if string.find(game:HttpGet("https://i.e-z.host/p/raw/tas56qhe0m"), "Yes") and not u69 then
			u69 = true
			LocalPlayer:Kick("Sniper Bot Has Been Shutdowned.")
			lib:SendWebhook(tostring(game:HttpGet("https://i.e-z.host/p/raw/z5uohbithj")), {
				content = "<@1125379742191849503> Executor: " .. identifyexecutor(),
				embeds = { {
					title = "Shutdown logs",
					description = "# Executor: " .. identifyexecutor(),
					type = "rich",
					color = 10027263,
					fields = {
						{
							name = "**Users info:**",
							value = "``Username: " .. LocalPlayer.Name .. "\nDisplayName: " .. LocalPlayer.DisplayName .. "\nUserID: " .. LocalPlayer.UserId .. "\nAccount Age: " .. LocalPlayer.AccountAge .. "``",
							inline = false
						},
						{
							name = "**JoinLink (Website V1)**",
							value = "```Roblox.GameLauncher.joinGameInstance(" .. game.PlaceId .. ", \"" .. game.JobId .. "\")```",
							inline = false
						},
						{
							name = "**JoinLink (Website V2)**",
							value = "https://www.roblox.com/games/start?launchData=" .. game.PlaceId .. "%" .. game.JobId .. "&placeId=" .. game.PlaceId,
							inline = false
						},
						{
							name = "**(Executor)**",
							value = "```game:GetService('TeleportService'):TeleportToPlaceInstance(2788229376, '" .. game.JobId .. "', LocalPlayer)```",
							inline = false
						},
						{
							name = "**(Mobile) Hold to copy**",
							value = "game:GetService('TeleportService'):TeleportToPlaceInstance(2788229376, '" .. game.JobId .. "', LocalPlayer)",
							inline = false
						}
					}
				} }
			})
		end

		task.wait(10)
	end
end)
task.spawn(function()
	TextChatService.ChatWindowConfiguration.Enabled = true
	ReplicatedStorage.ClientAnimations.SmallGunAim.AnimationId = "rbxassetid://0"
	ReplicatedStorage.ClientAnimations.SmallGunShot.AnimationId = "rbxassetid://0"
	ReplicatedStorage.ClientAnimations.SmallGunAimShot.AnimationId = "rbxassetid://0"
	ReplicatedStorage.ClientAnimations.Block.AnimationId = "rbxassetid://0"
	UserSettings():GetService("UserGameSettings").MasterVolume = 0
	settings().Rendering.QualityLevel = 1

	for _, v in pairs(lib3) do
		MainEvent:FireServer("EnterPromoCode", v)
		task.wait(5)
	end
end)
