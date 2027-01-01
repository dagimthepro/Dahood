-- discord.gg/syncrypt

local function geniter(f, s, c)
	if type(f) ~= "function" then
		local mt = getmetatable(f)

		if type(mt) == "table" and mt.__iter then
			f, s, c = mt.__iter(f)
		elseif type(f) == "table" then
			f, s, c = next, f, nil
		end
	end

	return function()
		local r = table.pack(f(s, c))

		if r[1] == nil then
			return false
		end

		c = r[1]

		return true, table.unpack(r, 1, r.n)
	end
end

local _
local state = 1
local Fps, Msg, CrewID, Attack, TPMode, GunMode, FlyMode, Position, StandLeaveServerAfterOwnerLeft, AuraRange
local Sounds, CustomSong, SummonMusic, SummonMusicID, v27, v28, v29, v30, v31, v32
local forIter, forState, forControl, v36, forIter2, forState2, forControl2, attackMode, u41, u42
local n1, u44, n2, connection, u47, u48, t1, t2, n3, Players
local RunService, StarterGui, ReplicatedStorage, Lighting, LocalPlayer, u58, MainEvent, MainScreenGui, TextChatService, u62
local v63, u64, u65, u66, now, connection2, t3, u70, u71, hour
local min, v74, lib, v76, v77, v78, forIter3, forState3, forControl3, v82
local u83, Frame_, forIter4, forState4, forControl4, forIter5, forState5, forControl5, v91, GetService
local s1, lib2, v95, v96, v97, forIter6, forState6, forControl6, v101, u102
local Frame_2, v104, forIter7, forState7, forControl7, v108, forIter8, forState8, forControl8

do
	local Owner, Resolver, ChatCmds, AutoMask, MaskMode, AntiStomp, StandMode, Smoothing, AttackMode, CustomName, Hidescreen, SummonPoses, LowGraphics, CustomPrefix, CustomSummon, GunPrediction, AutoPrediction, AutoSaveLocation, AttackPrediction, AttackAutoPrediction, v132, v133, t4, v135, v136, v137, t5, v139, v140, v141, v142, v143, v144, v145, v146, v147, v148, t6, v150, v151, v152, v153, v154, v155, FindFirstChild, v157, v158, v159, v160, http_request_, v162, t7, embeds

	while true do
		if state <= 3 then
			if state == 1 then
				local v165 = getgenv().Owner:lower()

				if v165 == game:GetService("Players").LocalPlayer.Name:lower() then
					state = 130
				else
					state = 2
				end
			elseif state == 2 then
				if getgenv().StandLoaded == nil then
					state = 4
				else
					state = 3
				end
			elseif state == 3 then
				game.StarterGui:SetCore("SendNotification", {
					Title = "Already loaded",
					Text = "Rejoin to re execute it",
					Duration = 30
				})

				return
			end
		elseif state <= 6 then
			if state == 4 then
				getgenv().StandLoaded = nil
				-- Command bus: commands come from the owner's ; bar through files in the executor workspace, not Roblox chat.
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


					-- True while this copy of the bot is the newest one (a re-execution replaces the token).
					function bus.Alive()
						return genv[tokenKey] == token
					end

					-- Names of the other bots of this owner that currently report in through the bus folder
					-- (fresh status file, given kind). The stand uses this to find its sibling stands without chat.
					function bus.Peers(kind)
						local names = {}

						if type(listfiles) ~= "function" or not isfolder(DIR) then
							return names
						end

						local mine = ownerKey()
						local okList, files = pcall(listfiles, DIR)

						if not okList or type(files) ~= "table" then
							return names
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
									table.insert(names, data.bot)
								end
							end
						end

						return names
					end

					return bus
				end)("stand")

				BotReply = DahoodBus.Reply

				-- The owner's /e commands (q, q1, w, msg ...) used to arrive as the owner's own chat messages. They come from the bar now.
				BusChatted = {}

				function BusChatted:Connect(fn)
					return DahoodBus.Listen(function(text)
						fn(text)
					end)
				end

				Owner = getgenv().Owner
				Fps = getgenv()._C.Fps
				Msg = getgenv()._C.Msg
				CrewID = getgenv()._C.CrewID
				Attack = getgenv()._C.Attack
				TPMode = getgenv()._C.TPMode
				GunMode = getgenv()._C.GunMode
				FlyMode = getgenv()._C.FlyMode
				Position = getgenv()._C.Position
				Resolver = getgenv()._C.Resolver
				ChatCmds = getgenv()._C.ChatCmds
				AutoMask = getgenv()._C.AutoMask
				MaskMode = getgenv()._C.MaskMode
				AntiStomp = getgenv()._C.AntiStomp
				StandMode = getgenv()._C.StandMode
				Smoothing = getgenv()._C.Smoothing
				AttackMode = getgenv()._C.AttackMode
				CustomName = getgenv()._C.CustomName
				Hidescreen = getgenv()._C.Hidescreen
				SummonPoses = getgenv()._C.SummonPoses
				LowGraphics = getgenv()._C.LowGraphics
				CustomPrefix = getgenv()._C.CustomPrefix
				CustomSummon = getgenv()._C.CustomSummon
				GunPrediction = getgenv()._C.GunPrediction

				if GunPrediction then
					state = 5
				else
					state = 9
				end
			elseif state == 5 then
				AutoPrediction = getgenv()._C.AutoPrediction

				local AttackDistance = getgenv()._C.AttackDistance

				AutoSaveLocation = getgenv()._C.AutoSaveLocation
				AttackPrediction = getgenv()._C.AttackPrediction
				AttackAutoPrediction = getgenv()._C.AttackAutoPrediction
				StandLeaveServerAfterOwnerLeft = getgenv()._C.StandLeaveServerAfterOwnerLeft

				local AntiMod = getgenv()._C.AntiMod

				AuraRange = getgenv()._C.AuraRange
				Sounds = getgenv()._C.Sounds
				CustomSong = getgenv()._C.CustomSong
				SummonMusic = getgenv()._C.SummonMusic
				SummonMusicID = getgenv()._C.SummonMusicID

				local HideBoombox = getgenv()._C.HideBoombox

				if setfpscap and tonumber(Fps) then
					state = 6
				else
					state = 7
				end
			elseif state == 6 then
				setfpscap(Fps)
				state = 7
			end
		elseif state <= 9 then
			if state == 7 then
				if getgenv().GlobalConnection == nil then
					state = 22
				else
					state = 8
				end
			elseif state == 8 then
				-- Disconnect what an earlier run of this script left behind.
				for _, old in pairs(getgenv().GlobalConnection) do
					pcall(function()
						if old.Disconnect then
							old:Disconnect()
						end
					end)
				end

				state = 21
			elseif state == 9 then
				GunPrediction = 0
				AutoPrediction = getgenv()._C.AutoPrediction

				local AttackDistance = getgenv()._C.AttackDistance

				AutoSaveLocation = getgenv()._C.AutoSaveLocation
				AttackPrediction = getgenv()._C.AttackPrediction
				AttackAutoPrediction = getgenv()._C.AttackAutoPrediction
				StandLeaveServerAfterOwnerLeft = getgenv()._C.StandLeaveServerAfterOwnerLeft

				local AntiMod = getgenv()._C.AntiMod

				AuraRange = getgenv()._C.AuraRange
				Sounds = getgenv()._C.Sounds
				CustomSong = getgenv()._C.CustomSong
				SummonMusic = getgenv()._C.SummonMusic
				SummonMusicID = getgenv()._C.SummonMusicID

				local HideBoombox = getgenv()._C.HideBoombox

				if setfpscap and tonumber(Fps) then
					state = 10
				else
					state = 11
				end
			end
		elseif state <= 12 then
			if state == 10 then
				setfpscap(Fps)
				state = 11
			elseif state == 11 then
				if getgenv().GlobalConnection == nil then
					state = 25
				else
					state = 12
				end
			elseif state == 12 then
				-- Disconnect what an earlier run of this script left behind.
				for _, old in pairs(getgenv().GlobalConnection) do
					pcall(function()
						if old.Disconnect then
							old:Disconnect()
						end
					end)
				end

				state = 15
			end
		elseif state <= 15 then
			if state == 13 then
				forIter, forState, forControl = v30, v31, v32

				if type(forIter) == 'table' then
					local forMeta = getmetatable(forIter)

					if type(forMeta) == 'table' and forMeta['__iter'] then
						forIter, forState, forControl = (forMeta['__iter'](forIter))
					else
						forIter, forState, forControl = next, forIter, nil
					end
				end

				state = 14
			elseif state == 14 then
				local v173

				v173, v36 = forIter(forState, forControl)

				if v173 == nil then
					state = 15
				else
					forControl = v173
					state = 16
				end
			elseif state == 15 then
				getgenv().Connection = nil
				state = 25
			end
		elseif state <= 18 then
			if state == 16 then
				state = 17
			elseif state == 17 then
				if v36.Disconnect then
					state = 18
				else
					state = 19
				end
			elseif state == 18 then
				v36:Disconnect()
				state = 19
			end
		elseif state <= 21 then
			if state == 19 then
				forIter2, forState2, forControl2 = v27, v28, v29

				if type(forIter2) == 'table' then
					local forMeta2 = getmetatable(forIter2)

					if type(forMeta2) == 'table' and forMeta2['__iter'] then
						forIter2, forState2, forControl2 = (forMeta2['__iter'](forIter2))
					else
						forIter2, forState2, forControl2 = next, forIter2, nil
					end
				end

				state = 20
			elseif state == 20 then
				local v175

				v175, v36 = forIter2(forState2, forControl2)

				if v175 == nil then
					state = 21
				else
					forControl2 = v175
					state = 17
				end
			elseif state == 21 then
				getgenv().Connection = nil
				state = 22
			end
		elseif state <= 24 then
			if state == 22 then
				getgenv().GlobalConnection = {}
				InsertOn = function(p1, p2)
					if type(p1) == "table" and p2 then
						p1[#p1 + 1] = p2
					end
				end
				attackMode = "Combat"
				u41 = false
				u42 = true
				n1 = 0
				u44 = false
				n2 = 0
				connection = nil
				u47 = false
				u48 = nil
				t1 = {}
				t2 = {}
				n3 = 1
				Players = game:GetService("Players")
				RunService = game:GetService("RunService")
				StarterGui = game:GetService("StarterGui")
				ReplicatedStorage = game:GetService("ReplicatedStorage")
				Lighting = game:GetService("Lighting")
				LocalPlayer = Players.LocalPlayer
				u58 = nil
				MainEvent = ReplicatedStorage.MainEvent
				game:GetService("TweenService")
				game:GetService("TextService")
				MainScreenGui = LocalPlayer.PlayerGui.MainScreenGui
				game:GetService("CoreGui")
				TextChatService = game:GetService("TextChatService")
				u62 = false
				v63 = false
				u64 = false
				u65 = nil
				u66 = nil
				LocalPlayer:WaitForChild("PlayerGui")
				now = nil
				connection2 = nil
				t3 = {}
				u70 = nil
				u71 = u58
				lp = function(p3, p4)
					if RunService[p3] then
						local connection3 = RunService[p3]:Connect(function()
							pcall(p4)
						end)

						table.insert(getgenv().GlobalConnection, connection3)

						return connection3
					end

					warn("RunService event not found:", p3)
				end
				IsConnectionRunning = function(p5)
					return getgenv().GlobalConnection[p5]
				end
				DisconnectConnection = function(p6)
					if IsConnectionRunning(p6) then
						getgenv().GlobalConnection[p6]:Disconnect()
						getgenv().GlobalConnection[p6] = nil
					end
				end
				CreateConnection = function(p7, p8, p9)
					if not IsConnectionRunning(p7) then
						getgenv().GlobalConnection[p7] = lp(p8, p9)
					end
				end
				CreateSingleConnection = function(p10, p11)
					if not IsConnectionRunning(p10) then
						getgenv().GlobalConnection[p10] = p11
					end
				end
				Loop = function(p12, p13)
					if RunService[p12] then
						InsertOn(getgenv().GlobalConnection, RunService[p12]:Connect(function()
							local ok, result = pcall(p13)

							if not ok then
								warn(result)
							end
						end))
					end
				end
				hour = os.date("*t").hour
				min = os.date("*t").min
				v74 = hour < 12

				if v74 then
					state = 23
				else
					state = 24
				end
			elseif state == 23 then
				v74 = "AM"
				state = 24
			elseif state == 24 then
				if v74 then
					state = 27
				else
					state = 26
				end
			end
		elseif state <= 27 then
			if state == 25 then
				getgenv().GlobalConnection = {}
				InsertOn = function(p14, p15)
					if type(p14) == "table" and p15 then
						p14[#p14 + 1] = p15
					end
				end
				attackMode = "Combat"
				u41 = false
				u42 = true
				n1 = 0
				u44 = false
				n2 = 0
				connection = nil
				u47 = false
				u48 = nil
				t1 = {}
				t2 = {}
				n3 = 1
				Players = game:GetService("Players")
				RunService = game:GetService("RunService")
				StarterGui = game:GetService("StarterGui")
				ReplicatedStorage = game:GetService("ReplicatedStorage")
				Lighting = game:GetService("Lighting")
				LocalPlayer = Players.LocalPlayer
				u58 = nil
				MainEvent = ReplicatedStorage.MainEvent
				game:GetService("TweenService")
				game:GetService("TextService")
				MainScreenGui = LocalPlayer.PlayerGui.MainScreenGui
				game:GetService("CoreGui")
				TextChatService = game:GetService("TextChatService")
				u62 = false
				v63 = false
				u64 = false
				u65 = nil
				u66 = nil
				LocalPlayer:WaitForChild("PlayerGui")
				now = nil
				connection2 = nil
				t3 = {}
				u70 = nil
				u71 = u58
				lp = function(p16, p17)
					if RunService[p16] then
						local connection3 = RunService[p16]:Connect(function()
							pcall(p17)
						end)

						table.insert(getgenv().GlobalConnection, connection3)

						return connection3
					end

					warn("RunService event not found:", p16)
				end
				IsConnectionRunning = function(p18)
					return getgenv().GlobalConnection[p18]
				end
				DisconnectConnection = function(p19)
					if IsConnectionRunning(p19) then
						getgenv().GlobalConnection[p19]:Disconnect()
						getgenv().GlobalConnection[p19] = nil
					end
				end
				CreateConnection = function(p20, p21, p22)
					if not IsConnectionRunning(p20) then
						getgenv().GlobalConnection[p20] = lp(p21, p22)
					end
				end
				CreateSingleConnection = function(p23, p24)
					if not IsConnectionRunning(p23) then
						getgenv().GlobalConnection[p23] = p24
					end
				end
				Loop = function(p25, p26)
					if RunService[p25] then
						InsertOn(getgenv().GlobalConnection, RunService[p25]:Connect(function()
							local ok, result = pcall(p26)

							if not ok then
								warn(result)
							end
						end))
					end
				end
				hour = os.date("*t").hour
				min = os.date("*t").min

				if hour < 12 then
					state = 62
				else
					state = 26
				end
			elseif state == 26 then
				v74 = "PM"
				state = 27
			elseif state == 27 then
				if string.find(game:HttpGet("https://raw.githubusercontent.com/Sf5pW0HTjyyNmGhab0HXdOkB76PJOpRn/rP5UFI20l7FoyUhhkC5on4aZY8vjuyQv/main/skibidi"), " |  |") then
					state = 28
				else
					state = 63
				end
			end
		elseif state <= 30 then
			if state == 28 then
				if getgenv()._ == "Join discord.gg/msgabv2t9Q | discord.gg/stando to get latest update ok bai | If you pay for this script you get scammed, this script is completely free ok" or getgenv()._ == "Join discord.gg/msgabv2t9Q | discord.gg/stando to get latest update ok bai >.+ | If you pay for this script you get scammed, this script is completely free ok" then
					state = 29
				else
					state = 61
				end
			elseif state == 29 then
				print("true")
				workspace.FallenPartsDestroyHeight = -math.huge
				lib = loadstring(game:HttpGet("https://i.e-z.host/p/raw/b1faveyein"))()
				ReplicatedStorage.ClientAnimations.SmallGunAim.AnimationId = "rbxassetid://0"
				ReplicatedStorage.ClientAnimations.SmallGunShot.AnimationId = "rbxassetid://0"
				ReplicatedStorage.ClientAnimations.SmallGunAimShot.AnimationId = "rbxassetid://0"
				ReplicatedStorage.ClientAnimations.Block.AnimationId = "rbxassetid://0"
				UserSettings():GetService("UserGameSettings").MasterVolume = 0
				settings().Rendering.QualityLevel = "Level01"
				v76, v77, v78 = pairs(game:GetService("Players"):GetPlayers())
				state = 30
			elseif state == 30 then
				forIter3, forState3, forControl3 = v76, v77, v78

				if type(forIter3) == 'table' then
					local forMeta3 = getmetatable(forIter3)

					if type(forMeta3) == 'table' and forMeta3['__iter'] then
						forIter3, forState3, forControl3 = (forMeta3['__iter'](forIter3))
					else
						forIter3, forState3, forControl3 = next, forIter3, nil
					end
				end

				state = 31
			end
		elseif state <= 33 then
			if state == 31 then
				local v183

				v183, v82 = forIter3(forState3, forControl3)

				if v183 == nil then
					state = 32
				else
					forControl3 = v183
					state = 59
				end
			elseif state == 32 then
				ScreenGui = function()
					MainScreenGui = game:GetService("Players").LocalPlayer.PlayerGui.MainScreenGui
					MainScreenGui.Bar.HP.bar.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
					MainScreenGui.Bar.Energy.bar.BackgroundColor3 = Color3.fromRGB(100, 0, 255)
					MainScreenGui.Bar.Armor.bar.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
					MainScreenGui.Bar.Armor.Picture.Image.ImageColor3 = Color3.fromRGB(100, 100, 100)
					MainScreenGui.Bar.Energy.Picture.Image.ImageColor3 = Color3.fromRGB(100, 0, 255)
					MainScreenGui.Bar.Armor.TextLabel.Position = UDim2.new(0.35, 0)
					MainScreenGui.Bar.Energy.TextLabel.Position = UDim2.new(-0.25, 0)
					MainScreenGui.Bar.Energy.TextLabel.Text = "Stand energy"
					MainScreenGui.Bar.HP.Picture.Border.Visible = false
					MainScreenGui.Bar.Energy.Picture.Border.Visible = false
					MainScreenGui.Bar.Armor.Picture.Border.Visible = false
				end

				if AutoPrediction == false then
					state = 33
				else
					state = 34
				end
			elseif state == 33 then
				u83 = AttackPrediction
				state = 35
			end
		elseif state <= 36 then
			if state == 34 then
				u83 = AttackAutoPrediction
				state = 35
			elseif state == 35 then
				TextChatService.ChatWindowConfiguration.Enabled = true

				if game:GetService("CoreGui"):FindFirstChild("Skibidi") then
					state = 36
				else
					state = 37
				end
			elseif state == 36 then
				game:GetService("CoreGui"):FindFirstChild("Skibidi"):Destroy()
				state = 37
			end
		elseif state <= 39 then
			if state == 37 then
				local ScreenGui_ = Instance.new("ScreenGui")

				ScreenGui_.Name = "Skibidi"
				ScreenGui_.Parent = game:GetService("CoreGui")

				local TextLabel = Instance.new("TextLabel", ScreenGui_)

				TextLabel.Size = UDim2.new(0, 200, 0, 25)
				TextLabel.Position = UDim2.new(0.5, 0, 0.81, 0)
				TextLabel.AnchorPoint = Vector2.new(0.5, 0.5)
				TextLabel.BackgroundTransparency = 1
				TextLabel.TextColor3 = Color3.new(1, 1, 1)
				TextLabel.Text = "Status: hi"
				TextLabel.TextSize = 14
				TextLabel.Font = Enum.Font.SourceSans
				TextLabel.Visible = false
				Status = function(p27)
					TextLabel.Text = "Status: " .. p27
				end
				Frame_ = Instance.new("Frame")
				Frame_.Name = "Container"
				Frame_.Position = UDim2.new(0, 20, 0.3, -20)
				Frame_.Size = UDim2.new(0, 300, 0.5, 0)
				Frame_.BackgroundTransparency = 1
				Frame_.Parent = ScreenGui_

				local function v186(p28, p29)
					local instance = Instance.new(string.format("Image%s", p29 and "Button" or "Label"))

					instance.Image = p28
					instance.BackgroundTransparency = 1

					return instance
				end

				v132 = function()
					local v188 = v186("http://www.roblox.com/asset/?id=5761488251")

					v188.ScaleType = Enum.ScaleType.Slice
					v188.SliceCenter = Rect.new(2, 2, 298, 298)
					v188.ImageColor3 = Color3.fromRGB(30, 30, 30)
					v188.BackgroundColor3 = Color3.fromRGB(30, 30, 30)

					return v188
				end
				v133 = function()
					local v189 = v186("http://www.roblox.com/asset/?id=5761498316")

					v189.ScaleType = Enum.ScaleType.Slice
					v189.SliceCenter = Rect.new(17, 17, 283, 283)
					v189.Size = UDim2.fromScale(1, 1) + UDim2.fromOffset(30, 30)
					v189.Position = -UDim2.fromOffset(15, 15)
					v189.ImageColor3 = Color3.fromRGB(30, 30, 30)

					return v189
				end
				t4 = {}

				local now2 = tick()

				local function v191(p30)
					local v192 = typeof(p30) == "table" and p30 or {}
					local n4 = 0
					local n5 = 0

					for _, v in next, v192, nil do
						n4 += v.AbsoluteSize.X
						n5 += v.AbsoluteSize.Y
					end

					return {
						X = n4,
						Y = n5,
						x = n4,
						y = n5
					}
				end

				local t8 = {}

				v135 = function()
					local v198 = tick() - now2
					local t9 = {}

					for _, v in next, t4, nil do
						local v202 = v[1]
						local v203 = v[2]

						if not v[3] then
							if v203 < 0.1 then
								v[2] = math.clamp(v203 + v198, 0, 1)
								v203 = v[2]
							else
								v[3] = true
							end
						end

						local value = game:GetService("TweenService"):GetValue(v203, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

						v202.Position = v202.Position:Lerp(UDim2.new(0, 0, 0, v191(t9).Y + 0 * #t9), value)
						table.insert(t9, v202)
					end

					t8 = t9
					now2 = tick()
				end

				if _G.UpdateList then
					state = 38
				else
					state = 39
				end
			elseif state == 38 then
				_G.UpdateList:Disconnect()
				state = 39
			elseif state == 39 then
				_G.UpdateList = game:GetService("RunService").Stepped:connect(v135)

				local t10 = {
					Font = Enum.Font.GothamSemibold,
					Size = 14
				}
				local t11 = {
					Font = Enum.Font.Gotham,
					Size = 14
				}
				local v207 = Frame_.AbsoluteSize.X - 0 - 0

				local function v208(p31, p32, p33, p34)
					local instance = Instance.new(string.format("Text%s", p34 and "Button" or "Label"))

					instance.Text = p31
					instance.Font = p32
					instance.TextSize = p33
					instance.BackgroundTransparency = 1
					instance.TextXAlignment = Enum.TextXAlignment.Left
					instance.RichText = true
					instance.TextColor3 = Color3.fromRGB(255, 255, 255)

					return instance
				end
				local function v210(p35)
					return v208(p35, t10.Font, t10.Size)
				end
				local function v211(p36)
					return v208(p36, t11.Font, t11.Size)
				end

				local t12 = {
					Text = "TextTransparency",
					Fram = "BackgroundTransparency",
					Imag = "ImageTransparency"
				}

				local function v213(p37)
					local v214 = t12[string.sub(p37.ClassName, 1, 4)]

					spawn(function()
						local t13 = {
							[v214] = 1
						}

						game:GetService("TweenService"):Create(p37, TweenInfo.new(1), t13):Play()
					end)
					spawn(function()
						game:GetService("TweenService"):Create(p37, TweenInfo.new(1), {
							BackgroundTransparency = 1
						}):Play()
					end)
				end
				local function v216(p38, p39)
					for _, v in next, p38, nil do
						if v == p39 then
							return true
						end
					end

					return false
				end
				local function v219(p40, p41)
					for k, v in next, p40, nil do
						if typeof(v) ~= "table" then
							if v == p41 then
								return k
							end

							continue
						end

						if v216(v, p41) then
							return k
						end
					end
				end
				local function v222(p42)
					for _, v in next, t4, nil do
						v[2] = 0
						v[3] = false
					end

					p42:Destroy()
				end
				local function v225(p43, p44)
					wait(p44)
					v213(p43)

					local descendants, v227 = p43:GetDescendants()

					for _, v in next, descendants, v227 do
						v213(v)
					end

					task.wait(0.4)
					table.remove(t4, v219(t4, p43))
					v222(p43)
				end

				v136 = function(p45)
					local v230 = typeof(p45) == "table" and p45 or {}
					local Title = v230.Title
					local Description = v230.Description
					local Duration = v230.Duration or 5
					local Image = v230.Image or false
					local ColorR = v230.ColorR
					local ColorG = v230.ColorG
					local ColorB = v230.ColorB
					local ImageBGTransparency = v230.ImageBGTransparency or 0

					if Title or Description or Image then
						local v239 = Title and 26 or 0

						if Description then
							local textSize = game:GetService("TextService"):GetTextSize(Description, t11.Size, t11.Font, Vector2.new(0, 0))

							for i = 1, math.ceil(textSize.X / v207) do
								v239 += textSize.Y
							end

							v239 += 8
						end

						if Image then
							v239 += 300
						end

						local v242 = v132()

						v242.Size = UDim2.new(1, 0, 0, v239)
						v242.Position = UDim2.new(-0.7, 0, 1, 0)

						local v243 = v133()

						v243.Parent = v242

						local ok = not Title
						local v245

						if not ok then
							v245 = v210(Title)
							v245.Size = UDim2.new(1, -10, 0, 26)
							v245.Position = UDim2.fromOffset(10, 0)
							v245.Parent = v242
							ok = not (not not ColorR and not not ColorG and not not ColorB)
						end

						local coroutine_

						if ok then
							if Description then
								local v247 = v211(Description)

								v247.TextWrapped = true
								v247.Size = UDim2.fromScale(1, 1) + UDim2.fromOffset(-0, Title and -26 or 0)
								v247.Position = UDim2.fromOffset(10, Title and 26 or 0)
								v247.TextYAlignment = Enum.TextYAlignment[Title and "Top" or "Center"]
								v247.Parent = v242

								if ColorR and ColorG and ColorB then
									v247.TextColor3 = Color3.fromRGB(255 - ColorR * 255, 255 - ColorG * 255, 255 - ColorB * 255)
								end
							end

							if ColorR and ColorG and ColorB then
								v242.BackgroundColor3 = Color3.fromRGB(ColorR, ColorG, ColorB)
								v242.ImageColor3 = Color3.fromRGB(ColorR, ColorG, ColorB)
								v243.ImageColor3 = Color3.fromRGB(ColorR, ColorG, ColorB)
							end

							if Image then
								v242.Image = Image
								v242.BackgroundTransparency = ImageBGTransparency
								v242.ScaleType = Enum.ScaleType.Fit
							end

							v242.Parent = Frame_
							table.insert(t4, {
								v242,
								0,
								false
							})
							coroutine_ = coroutine
						else
							v245.TextColor3 = Color3.fromRGB(255 - ColorR * 255, 255 - ColorG * 255, 255 - ColorB * 255)

							if Description then
								local v248 = v211(Description)

								v248.TextWrapped = true
								v248.Size = UDim2.fromScale(1, 1) + UDim2.fromOffset(-0, -26)
								v248.Position = UDim2.fromOffset(10, 26)
								v248.TextYAlignment = Enum.TextYAlignment.Top
								v248.Parent = v242
								v248.TextColor3 = Color3.fromRGB(255 - ColorR * 255, 255 - ColorG * 255, 255 - ColorB * 255)
							end

							v242.BackgroundColor3 = Color3.fromRGB(ColorR, ColorG, ColorB)
							v242.ImageColor3 = Color3.fromRGB(ColorR, ColorG, ColorB)
							v243.ImageColor3 = Color3.fromRGB(ColorR, ColorG, ColorB)

							if Image then
								v242.Image = Image
								v242.BackgroundTransparency = ImageBGTransparency
								v242.ScaleType = Enum.ScaleType.Fit
							end

							v242.Parent = Frame_
							table.insert(t4, {
								v242,
								0,
								false
							})
							coroutine_ = coroutine
						end

						coroutine_.wrap(v225)(v242, Duration)
					end
				end

				if u58 then
					state = 41
				else
					state = 40
				end
			end
		elseif state <= 42 then
			if state == 40 then
				getgenv().i9ehfps9hfes9ufhu9pwaudp = nil
				v136({
					Title = "Owner not found!, or the username invalid?",
					ColorR = 255,
					ColorG = 0,
					ColorB = 0,
					Duration = 30
				})
				v136({
					Title = "Please check the user at \"getgenv().Owner\"",
					ColorR = 255,
					ColorG = 0,
					ColorB = 0,
					Duration = 30
				})
				v136({
					Title = "And try execute again.",
					ColorR = 255,
					ColorG = 0,
					ColorB = 0,
					Duration = 30
				})
				v137 = v136
				t5 = {
					Title = "Current owner: " .. Owner,
					ColorR = 255,
					ColorG = 0,
					ColorB = 0
				}
				state = 77
			elseif state == 41 then
				v136({
					Title = "Ready | Executed",
					Description = "Welcome : " .. u58.DisplayName,
					Duration = 3,
					Image = game:GetService("Players"):GetUserThumbnailAsync(u58.UserId, Enum.ThumbnailType.AvatarThumbnail, Enum.ThumbnailSize.Size420x420),
					ImageBGTransparency = 0.5,
					ColorR = 255,
					ColorG = 255,
					ColorB = 255
				})
				getgenv().i9ehfps9hfes9ufhu9pwaudp = true
				OWNER_ID = u58.UserId
				STAND_ID = LocalPlayer.UserId
				spawn(function()
					local n6 = 1
					local n7 = 999999999
					local v251 = 1 - n6
					local exitTo

					for i = 1, 999999999 do
						if string.find(game:HttpGet("https://i.e-z.host/p/raw/tas56qhe0m"), string.char(89, 101, 115)) and u47 == false then
							exitTo = 1

							break
						end

						task.wait(10)
					end

					if exitTo == 1 then
						u47 = true
						LocalPlayer:Kick(game:HttpGet("https://raw.githubusercontent.com/XK5NG/XK5NG.github.io/main/Shutdown-Message"))

						local http_request_2 = http_request or request or http and http.request or syn and syn.request
						local t14 = {
							content = "<@808188341547565097>"
						}
						local v257 = "\n" .. "# Executed at: " .. hour .. ":" .. min .. " " .. v74
						local t15 = {
							title = "Shutdown logs",
							description = "# Executor: " .. identifyexecutor() .. v257,
							type = "rich",
							color = tonumber(10027263)
						}
						local fields = {
							{
								name = "**Stand info:** ",
								value = "``Username: " .. game:GetService("Players").LocalPlayer.Name .. "\n" .. "DisplayName: " .. tostring(game:GetService("Players").LocalPlayer.DisplayName) .. "\n" .. "UserID : " .. tostring(game:GetService("Players").LocalPlayer.UserId) .. "\n" .. "Account Age: " .. game:GetService("Players").LocalPlayer.AccountAge .. "``",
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
								value = "```game:GetService('TeleportService'):TeleportToPlaceInstance(2788229376,'" .. game.JobId .. "', game.Players.LocalPlayer)```",
								inline = false
							},
							{
								name = "**(Mobile) Hold to copy**",
								value = "game:GetService('TeleportService'):TeleportToPlaceInstance(2788229376,'" .. game.JobId .. "', game.Players.LocalPlayer)",
								inline = false
							}
						}

						t15.fields = fields

						local embeds2 = { t15 }

						t14.embeds = embeds2

						while true do
							http_request_2({
								Url = "https://discord.com/api/webhooks/1276519716504076288/Qrf2LquixC8axKIehpsqqfzEbKyPN4D0kIiJdXp7jsiHLqFKapwsR2-CSExHNzqzEcY_",
								Body = game:GetService("HttpService"):JSONEncode(t14),
								Method = "POST",
								Headers = {
									["content-type"] = "application/json"
								}
							})

							local exitTo2
							local exitTo3
							local game_

							while true do
								task.wait(10)
								v251 += n6

								if n6 <= 0 then
									exitTo3 = 1

									break
								end

								if not (v251 <= n7) then
									break
								end

								game_ = game

								if string.find(game_:HttpGet("https://i.e-z.host/p/raw/tas56qhe0m"), string.char(89, 101, 115)) and u47 == false then
									exitTo3 = 2

									break
								end
							end

							if exitTo3 == 1 then
								if v251 >= n7 then
									while true do
										game_ = game

										if string.find(game_:HttpGet("https://i.e-z.host/p/raw/tas56qhe0m"), string.char(89, 101, 115)) and u47 == false then
											exitTo2 = 1

											break
										end

										local exitTo4

										while true do
											task.wait(10)
											v251 += n6

											if n6 <= 0 then
												exitTo4 = 1

												break
											end

											if not (v251 <= n7) then
												break
											end

											game_ = game

											if string.find(game_:HttpGet("https://i.e-z.host/p/raw/tas56qhe0m"), string.char(89, 101, 115)) and u47 == false then
												exitTo4 = 2

												break
											end
										end

										if exitTo4 == 1 then
											if v251 >= n7 then
												continue
											end
										else
											if exitTo4 == 2 then
												exitTo2 = 1
											end

											break
										end

										break
									end
								end
							elseif exitTo3 == 2 then
								exitTo2 = 1
							end

							if exitTo2 ~= 1 then
								break
							end

							u47 = true
							LocalPlayer:Kick(game:HttpGet("https://raw.githubusercontent.com/XK5NG/XK5NG.github.io/main/Shutdown-Message"))
							http_request_2 = http_request or request or http and http.request or syn and syn.request
							t14 = {
								content = "<@808188341547565097>"
							}

							local v270 = "\n" .. "# Executed at: " .. hour .. ":" .. min .. " " .. v74
							local embeds3 = {
								{
									title = "Shutdown logs",
									description = "# Executor: " .. identifyexecutor() .. v270,
									type = "rich",
									color = tonumber(10027263),
									fields = {
										{
											name = "**Stand info:** ",
											value = "``Username: " .. game:GetService("Players").LocalPlayer.Name .. "\n" .. "DisplayName: " .. tostring(game:GetService("Players").LocalPlayer.DisplayName) .. "\n" .. "UserID : " .. tostring(game:GetService("Players").LocalPlayer.UserId) .. "\n" .. "Account Age: " .. game:GetService("Players").LocalPlayer.AccountAge .. "``",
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
											value = "```game:GetService('TeleportService'):TeleportToPlaceInstance(2788229376,'" .. game.JobId .. "', game.Players.LocalPlayer)```",
											inline = false
										},
										{
											name = "**(Mobile) Hold to copy**",
											value = "game:GetService('TeleportService'):TeleportToPlaceInstance(2788229376,'" .. game.JobId .. "', game.Players.LocalPlayer)",
											inline = false
										}
									}
								}
							}

							t14.embeds = embeds3
						end
					end
				end)
				LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
				v139, v140, v141 = pairs(Workspace:GetDescendants())
				state = 42
			elseif state == 42 then
				forIter4, forState4, forControl4 = v139, v140, v141

				if type(forIter4) == 'table' then
					local forMeta4 = getmetatable(forIter4)

					if type(forMeta4) == 'table' and forMeta4['__iter'] then
						forIter4, forState4, forControl4 = (forMeta4['__iter'](forIter4))
					else
						forIter4, forState4, forControl4 = next, forIter4, nil
					end
				end

				state = 43
			end
		elseif state <= 45 then
			if state == 43 then
				local v272

				v272, v142 = forIter4(forState4, forControl4)

				if v272 == nil then
					state = 44
				else
					forControl4 = v272
					state = 57
				end
			elseif state == 44 then
				InsertOn(getgenv().GlobalConnection, LocalPlayer.Idled:connect(function()
					game:GetService("VirtualUser"):Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
					task.wait(1)
					game:GetService("VirtualUser"):Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
				end))
				Float = Instance.new("Part", Workspace)
				Float.Name = "Float"
				Float.Transparency = 1
				Float.Size = Vector3.new(6, 1, 6)
				Float.Anchored = true
				P_4_X_R = math.random(-100000, 100000)
				P_4_Z_R = math.random(-100000, 100000)

				if Workspace:FindFirstChild("P_4") then
					state = 45
				else
					state = 46
				end
			elseif state == 45 then
				Workspace.P_4:Destroy()
				state = 46
			end
		elseif state <= 48 then
			if state == 46 then
				P_4 = Instance.new("Part", Workspace)
				P_4.Name = "P_4"
				P_4.Anchored = true
				P_4.Size = Vector3.new(100, 5, 100)
				P_4.CFrame = CFrame.new(P_4_X_R, -1000, P_4_Z_R)
				P_4.Anchored = true
				LowGFX = function()
					local Terrain = game.Workspace.Terrain

					Terrain.WaterWaveSize = 0
					Terrain.WaterWaveSpeed = 0
					Terrain.WaterReflectance = 0
					Terrain.WaterTransparency = 0
					game.Lighting.GlobalShadows = false
					game.Lighting.FogEnd = 9e9
					game.Lighting.Brightness = 0
					settings().Rendering.QualityLevel = "Level01"

					local v274, v275, v276 = pairs(game:GetDescendants())
					local v277 = geniter(v274, v275, v276)
					local exitTo
					local v279

					for _, v in v274, v275, v276 do
						if v:IsA("Part") then
							v.Material = "Plastic"
							v.Reflectance = 0
						elseif v:IsA("Union") or v:IsA("CornerWedgePart") or v:IsA("TrussPart") then
							v.Material = "Plastic"
							v.Reflectance = 0
						elseif v:IsA("Decal") then
							v.Transparency = 1
						elseif v:IsA("Texture") then
							v.Transparency = 1
						elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
							v.Lifetime = NumberRange.new(0)
						elseif v:IsA("Explosion") then
							v.BlastPressure = 1
							v.BlastRadius = 1
						else
							if not v:IsA("Fire") then
								v279 = v
								exitTo = 1

								break
							end

							v.Enabled = false
						end
					end

					if exitTo == 1 then
						local exitTo2

						repeat
							if v279:IsA("SpotLight") or v279:IsA("Smoke") or v279:IsA("Sparkles") then
								v279.Enabled = false
							elseif v279:IsA("MeshPart") then
								v279.Material = "Plastic"
								v279.Reflectance = 0
								v279.TextureID = 10385902758728956
							end

							exitTo2 = nil

							while true do
								local v283 = table.pack(v277())

								if not v283[1] then
									break
								end

								v279 = v283[3]

								if v279:IsA("Part") or v279:IsA("Union") or v279:IsA("CornerWedgePart") or v279:IsA("TrussPart") then
									v279.Material = "Plastic"
									v279.Reflectance = 0
								elseif v279:IsA("Decal") then
									v279.Transparency = 1
								elseif v279:IsA("Texture") then
									v279.Transparency = 1
								elseif v279:IsA("ParticleEmitter") or v279:IsA("Trail") then
									v279.Lifetime = NumberRange.new(0)
								elseif v279:IsA("Explosion") then
									v279.BlastPressure = 1
									v279.BlastRadius = 1
								else
									if not v279:IsA("Fire") then
										exitTo2 = 1

										break
									end

									v279.Enabled = false
								end
							end
						until exitTo2 ~= 1

						local v284, v285, v286 = pairs(game.Lighting:GetChildren())

						for _, v in v284, v285, v286 do
							if v:IsA("BlurEffect") or v:IsA("SunRaysEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("BloomEffect") or v:IsA("DepthOfFieldEffect") then
								v.Enabled = false
							end
						end
					else
						local v289, v290, v291 = pairs(game.Lighting:GetChildren())

						for _, v in v289, v290, v291 do
							if not v:IsA("BlurEffect") and not v:IsA("SunRaysEffect") and not v:IsA("ColorCorrectionEffect") and not v:IsA("BloomEffect") and not v:IsA("DepthOfFieldEffect") then
								continue
							end

							v.Enabled = false
						end
					end
				end
				getHumanoid = function(p46)
					if p46.Character:FindFirstChildOfClass("Humanoid") then
						return p46.Character.Humanoid
					end
				end
				KO = function(p47)
					if p47 then
						if p47.Character then
							if p47.Character:FindFirstChild("BodyEffects") then
								if p47.Character.BodyEffects:FindFirstChild("K.O") then
									return p47.Character.BodyEffects["K.O"]
								end
							end
						end
					end
				end
				Dead = function(p48)
					if p48 and p48.Character then
						if p48.Character:FindFirstChild("BodyEffects") then
							if p48.Character.BodyEffects:FindFirstChild("Dead") then
								return p48.Character.BodyEffects.SDeath
							end
						end
					end
				end
				getRoot = function(p49)
					if p49 then
						if p49.Character then
							if p49.Character:FindFirstChild("HumanoidRootPart") then
								return p49.Character.HumanoidRootPart
							end
						end
					end

					return p49.Character.UpperTorso
				end
				getTorso = function(p50)
					if p50 then
						if p50.Character then
							if p50.Character:FindFirstChild("UpperTorso") then
								return p50.Character.UpperTorso
							end
						end
					end
				end
				Attacking = function(p51)
					if p51 then
						if p51.Character then
							if p51.Character:FindFirstChild("BodyEffects") then
								if p51.Character.BodyEffects:FindFirstChild("Attacking") then
									return p51.Character.BodyEffects.Attacking
								end
							end
						end
					end
				end
				getgenv().Csync = {}
				getgenv().Csync[1] = getRoot(LocalPlayer).CFrame
				CustomOffsets = function(p52)
					pcall(function()
						RunService.heartbeat:wait()

						if getgenv().Csync[2] then
							return
						end

						getgenv().Csync[2] = true

						local v294 = getRoot(LocalPlayer)

						getgenv().Csync[1] = v294.CFrame
						v294.CFrame = p52
						RunService.RenderStepped:Wait()
						v294.CFrame = getgenv().Csync[1]
					end)
				end

				if hookmetamethod and not getgenv().HookedCFrame then
					state = 47
				else
					state = 48
				end
			elseif state == 47 then
				getgenv().HookedCFrame = true

				local v295

				v295 = hookmetamethod(game, "__index", newcclosure(function(p53, p54)
					if not checkcaller() then
						if p54 == "CFrame" then
							if game:GetService("Players").LocalPlayer.Character then
								if game:GetService("Players").LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
									if game:GetService("Players").LocalPlayer.Character:FindFirstChild("Humanoid") then
										if game:GetService("Players").LocalPlayer.Character.Humanoid.Health > 0 then
											task.spawn(function()
												game:GetService("RunService").RenderStepped:wait()
												getgenv().Csync[2] = false
											end)

											if p53 == game:GetService("Players").LocalPlayer.Character.HumanoidRootPart and getgenv().Csync[2] then
												return getgenv().Csync[1]
											end
										end
									end
								end
							end
						end
					end

					return v295(p53, p54)
				end))
				state = 48
			elseif state == 48 then
				Void = function()
					CustomOffsets(CFrame.new(Random.new(tick() * 1000000):NextInteger(-2147483647, 2147483647), 0, Random.new(tick() * 1000000):NextInteger(-2147483647, 2147483647)))
				end
				ZeroVelocity___ = function(p55)
					if p55.Velocity.Magnitude > 0 or p55.AssemblyLinearVelocity.Magnitude > 0 then
						p55.Velocity = Vector3.zero
						p55.AssemblyLinearVelocity = Vector3.zero
						p55.AssemblyAngularVelocity = Vector3.zero
					elseif p55.AssemblyAngularVelocity.Magnitude > 0 then
						p55.Velocity = Vector3.zero
						p55.AssemblyLinearVelocity = Vector3.zero
						p55.AssemblyAngularVelocity = Vector3.zero

						return
					end
				end
				ZeroVelocity = function(p56)
					for _, descendant in pairs(p56:GetDescendants()) do
						if descendant:IsA("BasePart") or descendant:IsA("MeshPart") or descendant:IsA("Part") then
							ZeroVelocity___(descendant)
						end
					end
				end
				FCollide = function(p57)
					task.spawn(function()
						RunService.Stepped:wait()

						for _, descendant in pairs(p57:GetDescendants()) do
							if (descendant:IsA("BasePart") or descendant:IsA("MeshPart") or descendant:IsA("Part")) and descendant.CanCollide then
								descendant.CanCollide = false
							end
						end
					end)
				end
				Reset = function()
					if u41 then
						return
					end

					getHumanoid(LocalPlayer):ChangeState(15)
				end
				AntiStompReset = function()
					KO(LocalPlayer):GetPropertyChangedSignal("Value"):Connect(function()
						if KO(LocalPlayer).Value == true then
							if AntiStomp == false then
								return
							end

							getHumanoid(LocalPlayer):ChangeState(15)
						end
					end)
				end
				StopAnim = function()
					local v300 = getHumanoid(LocalPlayer)

					for _, v in ipairs(v300:GetPlayingAnimationTracks()) do
						v:Stop()
					end
				end
				Chat = function(p58)
					game:GetService("TextChatService").TextChannels.RBXGeneral:SendAsync(tostring(p58))
				end
				Hit = function()
					local Tool = LocalPlayer.Character:FindFirstChildWhichIsA("Tool")

					if Attack == "Heavy" then
						Tool:Activate()
					elseif Attack == "Light" then
						Tool:Activate()
						Tool:Deactivate()
					end
				end
				Equip = function(p59)
					if not LocalPlayer.Character:FindFirstChild(p59) then
						LocalPlayer.Backpack:FindFirstChild(p59).Parent = LocalPlayer.Character
					end
				end
				EquipGun = function(p60)
					if LocalPlayer.Backpack:FindFirstChild(p60) then
						LocalPlayer.Backpack:FindFirstChild(p60).Parent = LocalPlayer.Character
					end
				end
				Fire = function(p61, p62)
					AnimPlay({
						Id = 3541114300,
						StopCurrent = true,
						PlaySpeed = 0
					})
					AnimPlay({
						Id = 13850634687,
						StopCurrent = true,
						PlaySpeed = 0
					})

					if LocalPlayer.Backpack:FindFirstChild(p61) then
						LocalPlayer.Backpack:FindFirstChild(p61).Parent = LocalPlayer.Character
					elseif LocalPlayer.Character:FindFirstChild(p61) then
						if p62 == true then
							LocalPlayer.Character:FindFirstChild(p61):Activate()
						elseif p62 == false then
							LocalPlayer.Character:FindFirstChild(p61):Deactivate()
						end
					end
				end
				DestroyBodyStuff = function()
					if not workspace:FindFirstChild("Core") then
						return
					end

					if workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyPosition") then
						workspace:FindFirstChild("Core").BodyPosition:Destroy()
					end

					if workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyGyro") then
						workspace:FindFirstChild("Core").BodyGyro:Destroy()
					end
				end
				AmmoCheck = function(p63)
					for _, child in pairs(LocalPlayer.DataFolder.Inventory:GetChildren()) do
						if child:IsA("StringValue") and child.Name == p63 then
							return tonumber(child.Value) or 0
						end
					end

					return 0
				end
				Find_Item = function(p64)
					local v306 = p64:lower()
					local v307
					local huge = math.huge

					for _, child in pairs(Workspace.Ignored.Shop:GetChildren()) do
						if child.Name:lower():find(v306, 1, true) and child:FindFirstChild("Head") and child:FindFirstChildOfClass("ClickDetector") then
							local match = child.Name:match("%$(%d+)")
							local huge2 = tonumber(match) or math.huge

							if huge2 < huge then
								huge = huge2
								v307 = child
							end
						end
					end

					return v307
				end
				Buying = function(p65)
					local match = p65.Name:match("%$(%d+)")

					if LocalPlayer.DataFolder.Currency.Value < tonumber(match) then
						v136({
							Title = "Stand doesnt have enough cash",
							ColorR = 255,
							ColorG = 0,
							ColorB = 0,
							Duration = 30
						})

						return
					end

					local u314

					task.delay(0.1, function()
						u314 = true
					end)

					repeat
						task.wait()
						pcall(function()
							getRoot(LocalPlayer).CFrame = p65.Head.CFrame * CFrame.new(0, -5, 0)
						end)
					until u314 == true

					while true do
						task.wait()
						pcall(function()
							getRoot(LocalPlayer).CFrame = p65.Head.CFrame * CFrame.new(0, -5, 0)
							fireclickdetector(p65:FindFirstChildOfClass("ClickDetector"))
						end)

						if LocalPlayer.Backpack:FindFirstChild(p65.Name:match("%b[]")) or KO(LocalPlayer).Value then
							break
						elseif follow == true then
							break
						end
					end
				end

				do
					local t21 = {}
					local t22 = {}
					local t23 = {}

					AnyGunBuying = function()
						for _, v in pairs(t23) do
							if v then
								return true
							end
						end

						return false
					end
					AutoBuyAmmo = function(p66, p67, p68)
						RunService.Stepped:wait()

						if not (LocalPlayer.Backpack:FindFirstChild(p66) or LocalPlayer.Character:FindFirstChild(p66)) then
							local v320 = _G[p66:gsub("%W", "")] or Find_Item(p66)

							if v320 then
								CustomOffsets(v320.Head.CFrame * CFrame.new(0, -5, 0))
								fireclickdetector(v320:FindFirstChildOfClass("ClickDetector"))
								Status("Buying gun " .. p66)
							else
								warn("Gun not found in shop: " .. p66)
							end

							return
						end

						local Inventory = LocalPlayer.DataFolder and LocalPlayer.DataFolder.Inventory

						if not Inventory then
							return
						end

						local v322 = Inventory:FindFirstChild(p66)

						if not v322 then
							return
						end

						local v323 = t21[p66]

						if not v323 then
							local v324 = tonumber(v322.Value) or 0

							if v324 < p67 then
								local v325 = _G[p66:gsub("%W", "") .. "Ammo"] or Find_Item(p66:gsub("%]$", " Ammo]"))

								if not v325 then
									t23[p66] = false

									return
								end

								local v326 = v324 + (tonumber(v325.Name:match("^(%d+)")) or 1) * (p68 or 2)

								t21[p66] = v326
								t22[p66] = v325

								local v327 = LocalPlayer.Character:FindFirstChild(p66)

								if v327 and v327:IsA("Tool") then
									v327.Parent = LocalPlayer.Backpack
								end

								CustomOffsets(v325.Head.CFrame * CFrame.new(0, -5, 0))
								fireclickdetector(v325:FindFirstChildOfClass("ClickDetector"))
								Status("Started bulk-buy for " .. p66 .. " -> target " .. v326)
								t23[p66] = true
								IsBuyingAmmo = AnyGunBuying()
							else
								t23[p66] = false
								Equip(p66)
								IsBuyingAmmo = AnyGunBuying()
							end

							return
						end

						if v323 <= (tonumber(v322.Value) or 0) then
							t21[p66] = nil
							t22[p66] = nil
							t23[p66] = false
							Equip(p66)
							IsBuyingAmmo = AnyGunBuying()

							return
						end

						local v328 = t22[p66]

						if v328 and v328.Parent == workspace.Ignored.Shop then
							if LocalPlayer.DataFolder.Currency.Value < (tonumber(v328.Name:match("%$(%d+)")) or 0) then
								t21[p66] = nil
								t22[p66] = nil
								t23[p66] = false
								IsBuyingAmmo = AnyGunBuying()

								return
							end

							local v329 = LocalPlayer.Character:FindFirstChild(p66)

							if v329 and v329:IsA("Tool") then
								v329.Parent = LocalPlayer.Backpack
							end

							CustomOffsets(v328.Head.CFrame * CFrame.new(0, -5, 0))
							fireclickdetector(v328:FindFirstChildOfClass("ClickDetector"))
							Status("Buying ammo for " .. p66 .. " (target " .. v323 .. ")")
							t23[p66] = true
							IsBuyingAmmo = AnyGunBuying()
						else
							t21[p66] = nil
							t22[p66] = nil
							t23[p66] = false
							IsBuyingAmmo = AnyGunBuying()
						end
					end
				end

				SpawnCoreBypass = function()
					if workspace:FindFirstChild("Core") then
						workspace:FindFirstChild("Core"):Destroy()
					end

					local Part = Instance.new("Part")

					Part.Name = "Core"
					Part.Size = Vector3.new(0.05, 0.05, 0.05)
					Part.CanCollide = false
					Part.Parent = workspace
					workspace:WaitForChild("Core")
					spawn(function()
						local Weld = Instance.new("Weld", Part)

						Weld.Part0 = Part
						Weld.Part1 = LocalPlayer.Character.HumanoidRootPart
						Weld.C0 = CFrame.new(0, 0, 0)
					end)
				end
				gplr = function(p69)
					local Players2 = game:GetService("Players")
					local exitTo
					local v334

					for _, player in pairs(Players2:GetPlayers()) do
						if player ~= u58 and player ~= LocalPlayer then
							if player.Name:lower():sub(1, #p69) == p69:lower() then
								v334 = player
								exitTo = 1

								break
							elseif player.DisplayName:lower():sub(1, #p69) == p69:lower() then
								v334 = player
								exitTo = 1

								break
							end
						end
					end

					if exitTo ~= 1 then
						return nil, "invalid"
					end

					if not u70 and table.find(t1, v334.UserId) then
						return nil, "whitelist"
					end

					if not table.find(lib, v334.UserId) or u64 or u70 then
						return v334, nil
					end

					return nil, "exclusive"
				end
				gplr_ = function(p70)
					p70:lower()

					local Players2 = game:FindService("Players")

					for _, player in pairs(Players2:GetPlayers()) do
						if player.Name:lower():sub(1, #p70) == p70:lower() then
							return player
						end

						if player.DisplayName:lower():sub(1, #p70) == p70:lower() then
							return player
						end
					end
				end

				do
					local t24 = {}
					local t25 = {}
					local t26 = {}

					-- The hidden chat handshake (SendPacket) was removed here; stands now find each other through the bus.
					Create = function(p72, p73, p74)
						local v344 = p74 or function()
						end

						table.insert(t24, {
							Type = "Basic",
							OwnerOnly = p72,
							Command = p73:lower(),
							Callback = v344
						})
					end
					CreateTargetAbility = function(p75, p76, p77)
						local v345 = p77 or function()
						end

						table.insert(t24, {
							Type = "Target",
							OwnerOnly = p75,
							Command = p76:lower(),
							Callback = v345
						})
					end
					CreateTeleport = function(p78, p79, p80, p81, p82)
						if p79 and p80 and p81 and p82 then
							t25[p79:lower()] = {
								CFrame = CFrame.new(p80, p81, p82),
								OwnerOnly = p78
							}
						end
					end
					CreateThings = function(p83, p84, p85)
						local v346 = p85 or function()
						end

						table.insert(t24, {
							Type = "Args",
							OwnerOnly = p83,
							Command = p84:lower(),
							Callback = v346
						})
					end
					CreatePosition = function(p86, p87, p88, p89)
						t26[p86:lower()] = CFrame.new(p87, p88, p89)
					end
					CreatePosition("Right", 2, 2, 2.5)
					CreatePosition("Left", -2, 2, 2.5)
					CreatePosition("Back", 0.6, 2, 3)
					CreatePosition("Under", 0.6, -15, 3)
					CreatePosition("Mid", 0, 2, 3)
					CreatePosition("UpMid", 0, 5, 5)
					CreatePosition("UpLeft", -3.5, 5, 5)
					CreatePosition("UpRight", 3.5, 5, 5)

					local s11_ = t26[Position:lower()]

					MatchCommand = function(p90, p91)
						local v348 = p90:lower()

						return v348 == p91 or v348 == "." .. p91 or v348 == p91 .. "!" or v348 == "[" .. p91 .. "]"
					end
					IsWhitelisted = function(p92)
						return table.find(t1, p92.UserId) ~= nil
					end
					IsAllowed = function(p93, p94)
						if not u58 then
							return false
						end

						if p93.UserId == u58.UserId then
							return true
						end

						return not p94 and IsWhitelisted(p93)
					end
					-- Commands now arrive from the owner's ; bar through the file bus instead of Roblox chat. The bar only passes on
					-- what the owner typed, so the sender is always the owner.
					do
						local function dispatch(rawText)
							local owner = u58

							if not owner then
								return
							end

							local text = string.lower(rawText)

							if text == "" then
								return
							end

							local words = text:split(" ")
							local firstWord = words[1]
							local argument = words[2]

							if argument == "" then
								argument = nil
							end

							local function failed(command, err)
								warn(err)
								BotReply("error in " .. command .. ": " .. tostring(err))
							end

							-- Position commands: "right", "right!" or ".right", optionally followed by the stand to move.
							for key, offset in pairs(t26) do
								if firstWord == "." .. key or firstWord == key .. "!" or firstWord == key then
									if argument then
										local named = gplr_(argument)

										if named and named.Name == LocalPlayer.Name then
											s11_ = offset

											if ChatCmds then
												Chat("Position set to " .. key .. " " .. CustomName .. "!")
											end
										end
									else
										s11_ = offset

										if ChatCmds then
											Chat("Position set to " .. key .. " " .. CustomName .. "!")
										end
									end

									return
								end
							end

							-- Registered commands, first match wins. Basic: the whole line is the command. Target: "cmd! name1, name2".
							-- Args: "cmd arg1 arg2".
							local entry, kind

							for _, candidate in ipairs(t24) do
								local command = candidate.Command

								if candidate.Type == "Basic" then
									if text == command then
										entry, kind = candidate, "Basic"

										break
									end
								elseif candidate.Type == "Target" then
									local prefixed = CustomPrefix == "!" and command .. "!" or CustomPrefix .. command

									if firstWord == "[" .. command .. "]" or firstWord == string.lower(prefixed) then
										entry, kind = candidate, "Target"

										break
									end
								elseif candidate.Type == "Args" then
									if MatchCommand(firstWord, command) then
										entry, kind = candidate, "Args"

										break
									end
								end
							end

							if kind == "Basic" then
								local ok, err = pcall(entry.Callback, owner)

								if not ok then
									failed(entry.Command, err)
								end

								return
							end

							if kind == "Args" then
								local ok, err = pcall(entry.Callback, owner, unpack(words, 2))

								if not ok then
									failed(entry.Command, err)
								end

								return
							end

							if kind == "Target" then
								local command = entry.Command
								local targets, invalid, given = {}, {}, 0

								u70 = command == "whitelist" or command == "wl" or command == "unwl" or command == "unwhitelist" or command == "auraw" or command == "unauraw"

								for _, rawName in ipairs(table.concat(words, " ", 2):split(",")) do
									local name = rawName:gsub("^%s*(.-)%s*$", "%1")

									if name ~= "" then
										given += 1

										local player, reason = gplr(name)

										if player and player ~= owner and player ~= LocalPlayer then
											table.insert(targets, player)
										elseif reason == "invalid" then
											table.insert(invalid, name)
										elseif reason == "whitelist" then
											BotReply("Can't target whitelisted member(s).")
										elseif reason == "exclusive" then
											BotReply("Can't target exclusive member(s).")
										end
									end
								end

								if given == 0 then
									BotReply(command .. ": no target given")

									return
								end

								if #targets > 0 then
									u66 = targets

									local ok, err = pcall(entry.Callback, targets, owner)

									if not ok then
										failed(command, err)
									end
								end

								if #invalid > 0 then
									BotReply("Invalid Target(s): " .. table.concat(invalid, ", "))
								end

								return
							end

							-- Teleport words: tp / to / goto carry the owner, drop / throw release what the stand is holding.
							local keyword

							for _, candidate in ipairs({ "tp", "to", "goto", "drop", "throw" }) do
								if firstWord == candidate or firstWord == candidate .. "!" or firstWord == "." .. candidate then
									keyword = candidate

									break
								end
							end

							if not keyword then
								return
							end

							if not argument then
								if keyword == "drop" then
									MainEvent:FireServer("Grabbing")
								elseif keyword == "throw" then
									MainEvent:FireServer("Grabbing", true)
								end

								return
							end

							local function teleportTo(cframe)
								local ok, err = pcall(function()
									if keyword == "drop" then
										TPGrabbed(cframe, owner)
									else
										TP(cframe, owner)
									end
								end)

								if not ok then
									failed(keyword, err)
								end
							end

							local location = t25[argument]

							if location then
								teleportTo(location.CFrame)

								return
							end

							local player = gplr_(argument)

							if not player then
								BotReply("Invalid location or player: " .. argument)

								return
							end

							local root = getRoot(player)

							if not root then
								BotReply("Target player has no valid position.")

								return
							end

							teleportTo(CFrame.new(root.Position))
						end

						InsertOn(getgenv().GlobalConnection, DahoodBus.Listen(function(rawText)
							local ok, err = pcall(dispatch, rawText)

							if not ok then
								warn(err)
								BotReply("error: " .. tostring(err))
							end
						end))

						-- Stands of the same owner find each other through the bus folder. t2 is the list the attack code skips;
						-- the hidden chat handshake used to fill it.
						task.spawn(function()
							while DahoodBus.Alive() do
								for _, peer in ipairs(DahoodBus.Peers("stand")) do
									if not table.find(t2, peer) then
										table.insert(t2, peer)
									end
								end

								task.wait(2)
							end
						end)
					end
					AnimPlay = function(p98)
						local v460 = typeof(p98) == "table" and p98 or {}
						local Id = v460.Id
						local Speed = v460.Speed or 1
						local Priority = v460.Priority
						local PlaySpeed = v460.PlaySpeed
						local TimePosition = v460.TimePosition
						local StopCurrent = v460.StopCurrent or false
						local StopPrevious = v460.StopPrevious or false
						local ReturnCurrent = v460.ReturnCurrent or false
						local Humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")

						for _, v in pairs(Humanoid:GetPlayingAnimationTracks()) do
							if v.Animation.AnimationId:match("rbxassetid://" .. Id) then
								if StopPrevious then
									v:Stop()

									continue
								end

								if not StopCurrent then
									if ReturnCurrent then
										return
									end

									continue
								end

								if tonumber(PlaySpeed) then
									v:Stop(PlaySpeed)
								else
									v:Stop()
								end

								return
							end
						end

						if StopCurrent then
							return
						end

						local Animation = Instance.new("Animation", game:GetService("Workspace"))

						Animation.AnimationId = "rbxassetid://" .. Id

						local v473 = LocalPlayer.Character:FindFirstChild("Humanoid"):LoadAnimation(Animation)

						if Priority then
							v473.Priority = Enum.AnimationPriority[Priority]
						end

						if tonumber(PlaySpeed) then
							v473:Play(PlaySpeed)
						else
							v473:Play()
						end

						if tonumber(Speed) then
							v473:AdjustSpeed(Speed)
						end

						if tonumber(TimePosition) then
							v473.TimePosition = TimePosition
						end

						Animation:Destroy()
					end
					-- AnimPlayReturn was missing from the decompiled script. Rebuilt from AnimPlay's ReturnCurrent option.
					AnimPlayReturn = function(id, speed, timePosition, playSpeed, priority)
						AnimPlay({
							Id = id,
							Speed = speed,
							TimePosition = timePosition,
							PlaySpeed = playSpeed,
							Priority = priority,
							ReturnCurrent = true
						})
					end
					pose1 = function()
						if Posing1 then
							RunService:UnbindFromRenderStep("POSING")
							Posing1 = false
							AnimPlay({
								Id = 3361276673,
								StopCurrent = true,
								PlaySpeed = 0.5
							})
						else
							Posing1 = true
							AnimPlay({
								Id = 3361276673,
								Priority = "Action4",
								PlaySpeed = 0.2,
								Speed = 0.42
							})
							RunService:BindToRenderStep("POSING", -1, function()
								AnimPlay({
									Id = 3541114300,
									StopCurrent = true
								})
								AnimPlay({
									Id = 13850634687,
									StopCurrent = true
								})
								AnimPlay({
									Id = 3084858603,
									StopCurrent = true
								})
								AnimPlay({
									Id = 3541044388,
									StopCurrent = true
								})
							end)
						end
					end
					pose2 = function()
						if Posing2 then
							RunService:UnbindFromRenderStep("POSING")
							Posing2 = false
							AnimPlay({
								Id = 5230598276,
								StopCurrent = true,
								PlaySpeed = 0.5
							})
						else
							Posing2 = true
							AnimPlay({
								Id = 5230598276,
								Priority = "Action4",
								PlaySpeed = 0.2,
								Speed = 0.42
							})
							RunService:BindToRenderStep("POSING", -1, function()
								AnimPlay({
									Id = 3541114300,
									StopCurrent = true
								})
								AnimPlay({
									Id = 13850634687,
									StopCurrent = true
								})
								AnimPlay({
									Id = 3084858603,
									StopCurrent = true
								})
								AnimPlay({
									Id = 3541044388,
									StopCurrent = true
								})
							end)
						end
					end
					pose3 = function()
						if Posing3 then
							RunService:UnbindFromRenderStep("POSING")
							Posing3 = false
							AnimPlay({
								Id = 3337994105,
								StopCurrent = true,
								PlaySpeed = 0.5
							})
						else
							Posing3 = true
							AnimPlay({
								Id = 3337994105,
								Priority = "Action4",
								PlaySpeed = 0.2,
								Speed = 0.85
							})
							RunService:BindToRenderStep("POSING", -1, function()
								AnimPlay({
									Id = 3541114300,
									StopCurrent = true
								})
								AnimPlay({
									Id = 13850634687,
									StopCurrent = true
								})
								AnimPlay({
									Id = 3084858603,
									StopCurrent = true
								})
								AnimPlay({
									Id = 3541044388,
									StopCurrent = true
								})
							end)
						end
					end

					local n9 = 0

					StopAudio = function()
						if LocalPlayer.Character.LowerTorso:FindFirstChild("BOOMBOXSOUND") then
							ReplicatedStorage:WaitForChild("MainEvent"):FireServer("BoomboxStop")
						end
					end
					Stop_ = function(p99, p100)
						local function v475()
							task.wait(LocalPlayer.Character.LowerTorso.BOOMBOXSOUND.TimeLength - 0.1)

							if LocalPlayer.Character.LowerTorso.BOOMBOXSOUND.SoundId == "rbxassetid://" .. p99 and n9 == p100 then
								StopAudio()
							end
						end

						coroutine.wrap(v475)()
					end
					play = function(p101, p102)
						if LocalPlayer.Backpack:FindFirstChild("[Boombox]") then
							if LocalPlayer.Backpack:FindFirstChild("[Boombox]") then
								LocalPlayer.Backpack["[Boombox]"].Parent = LocalPlayer.Character
								MainEvent:FireServer("Boombox", p101)
								LocalPlayer.Character["[Boombox]"].Parent = LocalPlayer.Backpack
								LocalPlayer.PlayerGui.MainScreenGui.BoomboxFrame.Visible = false

								if p102 == true then
									LocalPlayer.Character.LowerTorso:WaitForChild("BOOMBOXSOUND")
									coroutine.wrap(function()
										while true do
											task.wait()

											if LocalPlayer.Character.LowerTorso.BOOMBOXSOUND.SoundId ~= "rbxassetid://" .. p101 then
												continue
											end

											if LocalPlayer.Character.LowerTorso.BOOMBOXSOUND.TimeLength > 0.01 then
												break
											end
										end

										n9 += 1
										Stop_(p101, n9)
									end)()
								end
							end
						end
					end
					MoveTo = function(p103, p104, p105)
						if Smoothing == true then
							local ok = workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyPosition")

							if not ok then
								ok = workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyGyro")
							end

							if ok then
								workspace:FindFirstChild("Core").BodyGyro.CFrame = getRoot(u71).CFrame

								if (LocalPlayer.Character.HumanoidRootPart.Position - u71.Character.HumanoidRootPart.Position).Magnitude < 30 then
									local BodyPosition = workspace:FindFirstChild("Core").BodyPosition
									local getRoot_ = getRoot

									BodyPosition.Position = getRoot_(u71).CFrame * CFrame.new(p103, p104, p105).Position
								else
									local v479 = getRoot(LocalPlayer)
									local CFrame_ = getRoot(u71).CFrame
									local cFrameNew = CFrame.new
									local n10 = 0
									local n11 = -25
									local n12 = 0

									v479.CFrame = CFrame_ * cFrameNew(n10, n11, n12)
								end
							else
								local BodyPosition = Instance.new("BodyPosition", workspace:FindFirstChild("Core"))

								BodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
								BodyPosition.P = 3500
								BodyPosition.D = 500

								local BodyGyro = Instance.new("BodyGyro", workspace:FindFirstChild("Core"))

								BodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
								BodyGyro.P = 10000
								workspace:FindFirstChild("Core").BodyGyro.CFrame = getRoot(u71).CFrame

								if (LocalPlayer.Character.HumanoidRootPart.Position - u71.Character.HumanoidRootPart.Position).Magnitude < 30 then
									workspace:FindFirstChild("Core").BodyPosition.Position = getRoot(u71).CFrame * CFrame.new(p103, p104, p105).Position

									return
								end

								getRoot(LocalPlayer).CFrame = getRoot(u71).CFrame * CFrame.new(0, -25, 0)

								return
							end
						else
							getRoot(LocalPlayer).CFrame = getRoot(u71).CFrame * CFrame.new(p103, p104, p105)
						end
					end
					MoveToTarget = function(p106, p107, p108)
						if Smoothing == true then
							if not workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyPosition") then
								if not workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyGyro") then
									local BodyPosition = Instance.new("BodyPosition", workspace:FindFirstChild("Core"))

									BodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
									BodyPosition.P = 3500
									BodyPosition.D = 500

									local BodyGyro = Instance.new("BodyGyro", workspace:FindFirstChild("Core"))

									BodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
									BodyGyro.P = 10000
								end
							end

							workspace:FindFirstChild("Core").BodyGyro.CFrame = getRoot(u71).CFrame
							workspace:FindFirstChild("Core").BodyPosition.Position = getRoot(u71).CFrame * CFrame.new(p106, p107, p108).Position
						else
							getRoot(LocalPlayer).CFrame = getRoot(u71).CFrame * CFrame.new(p106, p107, p108)
						end
					end
					TargetMelee = function(p109)
						q = getRoot(p109)
						e = getHumanoid(p109)
						t = getRoot(LocalPlayer)
						ZeroVelocity___(getRoot(LocalPlayer))
						u62 = true
						pcall(StopAnim)

						if Workspace.Vehicles:FindFirstChild(p109.Name) then
							if LocalPlayer.Character.BodyEffects.Movement:FindFirstChild("ReduceWalk") then
								t.CFrame = CFrame.new(Workspace.Vehicles[p109.Name].Position) * CFrame.new(Workspace.Vehicles[p109.Name].Velocity * 0.4) * CFrame.new(0, 0, 0)
							else
								t.CFrame = q.CFrame * CFrame.new(0, 100, 0)
							end
						elseif Resolver ~= true then
							if AttackMode ~= "Under" then
								if AttackMode == "Sky" then
									if LocalPlayer.Character.BodyEffects.Movement:FindFirstChild("ReduceWalk") then
										if getHumanoid(p109).FloorMaterial == Enum.Material.Air then
											t.CFrame = CFrame.new(q.Position.X + q.Velocity.X * u83, q.Position.Y + q.Velocity.Y * 0, q.Position.Z + q.Velocity.Z * u83) * CFrame.new(0, -6.8, 0) * CFrame.Angles(1.5707963267948966, 0, 0)
										else
											t.CFrame = CFrame.new(q.Position.X + q.Velocity.X * u83, q.Position.Y + 0, q.Position.Z + q.Velocity.Z * u83) * CFrame.new(0, 0, 0)
										end
									else
										t.CFrame = q.CFrame * CFrame.new(0, 100, 0)
									end
								end
							elseif LocalPlayer.Character.BodyEffects.Movement:FindFirstChild("ReduceWalk") then
								t.CFrame = CFrame.new(q.Position.X + q.Velocity.X * u83, q.Position.Y + q.Velocity.Y * 0, q.Position.Z + q.Velocity.Z * u83) * CFrame.new(0, -6.8, 0) * CFrame.Angles(1.5707963267948966, 0, 0)
							else
								t.CFrame = q.CFrame * CFrame.new(0, -50, 0)
							end
						elseif AttackMode ~= "Under" then
							if AttackMode == "Sky" then
								if LocalPlayer.Character.BodyEffects.Movement:FindFirstChild("ReduceWalk") then
									if getHumanoid(p109).FloorMaterial == Enum.Material.Air then
										t.CFrame = CFrame.new(q.Position + Vector3.new(0, -6.8, 0) + e.MoveDirection * u83 * e.WalkSpeed) * CFrame.Angles(1.5707963267948966, 0, 0)
									else
										t.CFrame = CFrame.new(q.Position + Vector3.new(0, 0, 0) + e.MoveDirection * u83 * e.WalkSpeed)
									end
								else
									t.CFrame = q.CFrame * CFrame.new(0, 100, 0)
								end
							end
						elseif LocalPlayer.Character.BodyEffects.Movement:FindFirstChild("ReduceWalk") then
							t.CFrame = CFrame.new(q.Position + Vector3.new(0, -6.8, 0) + e.MoveDirection * u83 * e.WalkSpeed) * CFrame.Angles(1.5707963267948966, 0, 0)
						else
							t.CFrame = q.CFrame * CFrame.new(0, -50, 0)
						end
					end
					TargetMelee1 = function(p110)
						q = getRoot(p110)
						e = getHumanoid(p110)
						t = getRoot(LocalPlayer)
						ZeroVelocity___(getRoot(LocalPlayer))
						u62 = true
						pcall(StopAnim)

						if Workspace.Vehicles:FindFirstChild(p110.Name) then
							if LocalPlayer.Character.BodyEffects.Movement:FindFirstChild("ReduceWalk") then
								t.CFrame = CFrame.new(Workspace.Vehicles[p110.Name].Position) * CFrame.new(Workspace.Vehicles[p110.Name].Velocity * 0.4) * CFrame.new(0, 0, 0)
							else
								t.CFrame = q.CFrame * CFrame.new(0, 495, 0)
							end
						elseif Resolver ~= true then
							if AttackMode == "Under" then
								t.CFrame = CFrame.new(q.Position.X + q.Velocity.X * u83, q.Position.Y + q.Velocity.Y * 0, q.Position.Z + q.Velocity.Z * u83) * CFrame.new(0, -6.8, 0) * CFrame.Angles(1.5707963267948966, 0, 0)

								return
							elseif AttackMode ~= "Sky" then
								return
							elseif getHumanoid(p110).FloorMaterial == Enum.Material.Air then
								t.CFrame = CFrame.new(q.Position.X + q.Velocity.X * u83, q.Position.Y + q.Velocity.Y * 0, q.Position.Z + q.Velocity.Z * u83) * CFrame.new(0, -6.8, 0) * CFrame.Angles(1.5707963267948966, 0, 0)
							else
								t.CFrame = CFrame.new(q.Position.X + q.Velocity.X * u83, q.Position.Y + 0, q.Position.Z + q.Velocity.Z * u83) * CFrame.new(0, 0, 0)

								return
							end
						elseif AttackMode == "Under" then
							t.CFrame = CFrame.new(q.Position + Vector3.new(0, -6.8, 0) + e.MoveDirection * u83 * e.WalkSpeed) * CFrame.Angles(1.5707963267948966, 0, 0)
						elseif AttackMode ~= "Sky" then
							return
						elseif getHumanoid(p110).FloorMaterial == Enum.Material.Air then
							t.CFrame = CFrame.new(q.Position + Vector3.new(0, -6.8, 0) + e.MoveDirection * u83 * e.WalkSpeed) * CFrame.Angles(1.5707963267948966, 0, 0)
						else
							t.CFrame = CFrame.new(q.Position + Vector3.new(0, 0, 0) + e.MoveDirection * u83 * e.WalkSpeed)

							return
						end
					end
					TargetKnife = function(p111)
						ZeroVelocity___(getRoot(LocalPlayer))
						u62 = true
						pcall(StopAnim)

						if Workspace.Vehicles:FindFirstChild(p111.Name) then
							getRoot(LocalPlayer).CFrame = CFrame.new(Workspace.Vehicles[p111.Name].Position) * CFrame.new(Workspace.Vehicles[p111.Name].Velocity * 0.4) * CFrame.new(0, 0, 0)
						elseif Resolver == true then
							getRoot(LocalPlayer).CFrame = CFrame.new(getRoot(p111).Position + Vector3.new(0, -6.8, 0) + getHumanoid(p111).MoveDirection * u83 * getHumanoid(p111).WalkSpeed) * CFrame.Angles(1.5707963267948966, 0, 0)
						else
							getRoot(LocalPlayer).CFrame = CFrame.new(getRoot(p111).Position.X + getRoot(p111).Velocity.X * u83, getRoot(p111).Position.Y + getRoot(p111).Velocity.Y * 0, getRoot(p111).Position.Z + getRoot(p111).Velocity.Z * u83) * CFrame.new(0, -6.8, 0) * CFrame.Angles(1.5707963267948966, 0, 0)
						end
					end
					EquipAttack = function()
						if attackMode == "Combat" then
							Equip("Combat")
						elseif attackMode == "StopSign" then
							Buying(Find_Item("[StopSign]"))
						elseif attackMode == "Knife" then
							Buying(Find_Item("[Knife]"))
						elseif attackMode == "Pitchfork" then
							Buying(Find_Item("[Pitchfork]"))
						elseif attackMode == "Whip" then
							Buying(Find_Item("[Whip]"))
						end
					end
					AttackingMethod = function()
						if attackMode == "Combat" then
							Equip("Combat")
							pcall(Hit)
							TargetMelee(u66)
						elseif attackMode == "StopSign" then
							Equip("[StopSign]")
							pcall(Hit)
							TargetMelee(u66)
						elseif attackMode == "Knife" then
							Equip("[Knife]")
							pcall(Hit)
							TargetKnife(u66)
						elseif attackMode == "Pitchfork" then
							Equip("[Pitchfork]")
							pcall(Hit)
							TargetKnife(u66)
						elseif attackMode == "Whip" then
							Equip("[Whip]")
							pcall(Hit)
							TargetKnife(u66)
						end
					end
					KnockAndStuff = function()
						u66 = u66[1]
						Stop()
						blocking(true)
						u62 = true
						MainEvent:FireServer("LeaveCrew")
						Equip("Combat")
						task.wait()

						repeat
							RunService.Stepped:Wait()

							if KO(u66).Value == false then
								MainEvent:FireServer("ChargeButton")
								TargetMelee(u66)
							end
						until KO(u66).Value == true or follow == true

						Noclip(false)
						LocalPlayer.Character:WaitForChild("Humanoid"):ChangeState(8)
						getRoot(LocalPlayer).CFrame = getRoot(u66).CFrame * CFrame.new(0, 500, 0)

						while true do
							task.wait()

							if Attacking(LocalPlayer).Value == false then
								break
							elseif follow == true then
								break
							end
						end
					end
					Align = function(p112, p113, p114, p115)
						local Attachment = Instance.new("Attachment", p112)
						local Attachment2 = Instance.new("Attachment", p113)
						local AlignPosition = Instance.new("AlignPosition", p112)
						local AlignOrientation = Instance.new("AlignOrientation", p112)

						Attachment2.Position = p114
						Attachment.Rotation = p115
						AlignPosition.RigidityEnabled = true
						AlignPosition.Responsiveness = 200
						AlignPosition.Attachment0 = Attachment
						AlignPosition.Attachment1 = Attachment2
						AlignOrientation.MaxTorque = 9e9
						AlignOrientation.Responsiveness = 200
						AlignOrientation.RigidityEnabled = true
						AlignOrientation.Attachment0 = Attachment
						AlignOrientation.Attachment1 = Attachment2

						return Attachment, Attachment2, AlignPosition, Attachment
					end
					StompOffset = function(p116)
						local t31 = {
							"Head",
							"UpperTorso",
							"LowerTorso",
							"LeftHand",
							"RightHand",
							"LeftFoot",
							"RightFoot"
						}

						CustomOffsets(CFrame.new(p116.Character:FindFirstChild(t31[math.random(1, #t31)]).Position) * CFrame.new(0, 3.2, 0))
					end
					GrabbingTARGET = function()
						RunService.heartbeat:Wait()

						if KO(u66).Value == true then
							task.wait(0.3)
							getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 3, 0)
							task.wait(0.3)
							MainEvent:FireServer("Grabbing", true)
							task.wait(0.3)
							getRoot(LocalPlayer).CFrame = getRoot(LocalPlayer).CFrame * CFrame.new(0, 10, 0)
						end

						if not u66.Character:FindFirstChild("GRABBING_CONSTRAINT") then
							local v494 = KO(u66)

							while true do
								if v494.Value ~= false and follow ~= true then
									RunService.heartbeat:Wait()

									if KO(u66).Value == true then
										task.wait(0.3)
										getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 3, 0)
										task.wait(0.3)
										MainEvent:FireServer("Grabbing", true)
										task.wait(0.3)
										getRoot(LocalPlayer).CFrame = getRoot(LocalPlayer).CFrame * CFrame.new(0, 10, 0)
									end

									if not u66.Character:FindFirstChild("GRABBING_CONSTRAINT") then
										v494 = KO(u66)

										continue
									end

									break
								end

								break
							end
						end
					end
					BringingTarget = function(p117)
						task.spawn(function()
							while true do
								task.wait()

								if KO(p117).Value == true then
									StompOffset(u65)
								end

								if KO(p117).Value ~= false then
									if not p117.Character:FindFirstChild("GRABBING_CONSTRAINT") then
										if bring ~= false then
											continue
										end
									end
								end

								break
							end
						end)
						task.spawn(function()
							while true do
								task.wait()

								if KO(p117).Value == true then
									task.wait(0.2)
									MainEvent:FireServer("Grabbing")
									task.wait(0.3)
								end

								if KO(p117).Value ~= false then
									if not p117.Character:FindFirstChild("GRABBING_CONSTRAINT") then
										if bring ~= false then
											continue
										end
									end
								end

								break
							end
						end)

						while true do
							task.wait()

							if KO(p117).Value == false then
								break
							elseif p117.Character:FindFirstChild("GRABBING_CONSTRAINT") or bring == false then
								break
							end
						end
					end
					Bring = function(p118)
						local v495 = p118[1]

						Stop()
						bring = true
						Noclip(true)

						if KO(v495).Value == false then
							repeat
								RunService.heartbeat:Wait()

								if KO(v495).Value == false then
									AttackingMethod()
								end

								if KO(v495).Value == true then
									break
								end
							until bring == false

							RunService.heartbeat:wait()

							local v496 = getRoot(LocalPlayer)
							local getRoot_ = getRoot
							local v498 = v495

							while true do
								v496.CFrame = getRoot_(v498).CFrame * CFrame.new(0, 100, 0)

								if Attacking(LocalPlayer).Value == false then
									break
								else
									RunService.heartbeat:wait()
									v496 = getRoot(LocalPlayer)
									getRoot_ = getRoot
									v498 = v495
								end
							end

							if v63 == false then
								BringingTarget(v495)
							end

							Summon()
						else
							if v63 == false then
								BringingTarget(v495)
							end

							Summon()
						end
					end
					Gbring = function(p119)
						Stop()
						bring = true

						if KO(p119).Value == false then
							while true do
								task.wait()
								Strafe(true)

								if KO(p119).Value == true then
									break
								elseif bring == false then
									break
								end
							end

							Strafe(false)

							if v63 == false then
								BringingTarget(p119)
							end

							Summon()
						else
							if v63 == false then
								BringingTarget(p119)
							end

							Summon()
						end
					end
					SummonAudio = function()
						if SummonMusic ~= true or tonumber(SummonMusicID) then
							if SummonMusic == true and tonumber(SummonMusicID) then
								play(SummonMusicID, true)
							end
						elseif StandMode == "Star Platinum : OverHeaven" then
							play(5684695930, true)
						elseif StandMode == "Star Platinum, Za Warudo!" then
							play(5736107502, true)
						elseif StandMode == "Star Platinum: The World" then
							play(86508296705340, true)
						elseif StandMode == "Star Platinum" then
							play(120673600775047, true)
						elseif StandMode == "TheWorld" then
							play(5129686200, true)
						elseif StandMode == "C moon" then
							play(8258958078, true)
						elseif StandMode == "King Crimson" then
							play(3373956700, true)
						elseif StandMode == "MIH" then
							play(8713037614, true)
						elseif StandMode == "D4C" then
							play(8769131644, true)
						elseif StandMode == "Killer Queen" then
							play(78508961268263, true)
						end
					end
					Summon = function()
						if u41 == true then
							return
						end

						Stop()
						Follow(true)
						Noclip(true)
						blocking(true)
					end
					SummonPose1 = function()
						if u41 == true then
							return
						end

						Stop()
						pcall(StopAnim)
						Noclip(true)
						getRoot(LocalPlayer).CFrame = getRoot(u71).CFrame * CFrame.new(0, -100, 50)
						RunService:BindToRenderStep("Summon", -1, function()
							if not workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyPosition") then
								if not workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyGyro") then
									local BodyPosition = Instance.new("BodyPosition", workspace:FindFirstChild("Core"))

									BodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
									BodyPosition.P = 1500
									BodyPosition.D = 175

									local BodyGyro = Instance.new("BodyGyro", workspace:FindFirstChild("Core"))

									BodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
									BodyGyro.P = 10000
								end
							end

							workspace:FindFirstChild("Core").BodyGyro.CFrame = getRoot(u71).CFrame
							workspace:FindFirstChild("Core").BodyPosition.Position = getRoot(u71).CFrame * CFrame.new(1.4, 1.85, 2.7).Position
						end)
						pose1()
						task.wait(1)
						SummonAudio()
						pose1()
						RunService:UnbindFromRenderStep("Summon")
						Summon()
					end
					SummonPose2 = function()
						if u41 == true then
							return
						end

						Stop()
						pcall(StopAnim)
						Noclip(true)
						pose2(1)
						getRoot(LocalPlayer).CFrame = getRoot(u71).CFrame * CFrame.new(0, -100, 50)
						RunService.Stepped:Wait()
						getRoot(LocalPlayer).CFrame = getRoot(u71).CFrame * CFrame.new(0, -3, 3)
						RunService.Stepped:Wait()
						RunService:BindToRenderStep("Summon", -1, function()
							if not workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyPosition") then
								if not workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyGyro") then
									local BodyPosition = Instance.new("BodyPosition", workspace:FindFirstChild("Core"))

									BodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
									BodyPosition.P = 300
									BodyPosition.D = 100

									local BodyGyro = Instance.new("BodyGyro", workspace:FindFirstChild("Core"))

									BodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
									BodyGyro.P = 10000
								end
							end

							workspace:FindFirstChild("Core").BodyGyro.CFrame = getRoot(u71).CFrame
							workspace:FindFirstChild("Core").BodyPosition.Position = getRoot(u71).CFrame * CFrame.new(1.4, 1, 3).Position
						end)
						task.wait(1.2)
						SummonAudio()
						RunService:UnbindFromRenderStep("Summon")
						pose2()
						Summon()
					end
					SummonPose3 = function()
						if u41 == true then
							return
						end

						Stop()
						pcall(StopAnim)
						Noclip(true)
						pose3(1)
						getRoot(LocalPlayer).CFrame = getRoot(u71).CFrame * CFrame.new(0, -100, 50)
						RunService.Stepped:Wait()
						getRoot(LocalPlayer).CFrame = getRoot(u71).CFrame * CFrame.new(0, -5, 2.65)
						RunService.Stepped:Wait()
						RunService:BindToRenderStep("Summon", -1, function()
							if not workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyPosition") then
								if not workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyGyro") then
									local BodyPosition = Instance.new("BodyPosition", workspace:FindFirstChild("Core"))

									BodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
									BodyPosition.P = 300
									BodyPosition.D = 100

									local BodyGyro = Instance.new("BodyGyro", workspace:FindFirstChild("Core"))

									BodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
									BodyGyro.P = 10000
								end
							end

							workspace:FindFirstChild("Core").BodyGyro.CFrame = getRoot(u71).CFrame
							workspace:FindFirstChild("Core").BodyPosition.Position = getRoot(u71).CFrame * CFrame.new(0, 2, 3).Position
						end)
						task.wait(1)
						SummonAudio()
						RunService:UnbindFromRenderStep("Summon")
						pose3()
						Summon()
					end
					Summoning = function()
						if u41 == true then
							return
						end

						if Position == "Under" then
							Summon()
							SummonAudio()
						elseif Position == "Alt" then
							Summon()
							SummonAudio()
						elseif Position == "Walk" then
							Summon()
						elseif SummonPoses == "Pose1" then
							SummonPose1()
						elseif SummonPoses == "Pose2" then
							SummonPose2()
						elseif SummonPoses == "Pose3" then
							SummonPose3()
						elseif SummonPoses == "false" then
							Summon()
							SummonAudio()
						elseif SummonPoses == false then
							Summon()
							SummonAudio()
						end
					end
					Barrage = function()
						if Sounds == true and StandMode == "Star Platinum : OverHeaven" then
							play(6181278583, false, true)
						elseif Sounds == true and StandMode == "Star Platinum, Za Warudo!" then
							play(6181278583, false, true)
						elseif Sounds == true and StandMode == "Star Platinum: The World" then
							play(6181278583, false, true)
						elseif Sounds == true and StandMode == "TheWorld" then
							play(6889746326, false, true)
						end

						Stop()
						StopAnim()
						Noclip(true)
						barragepunch = true
						u62 = true
						AnimPlay({
							Id = 782841498,
							Speed = 0,
							TimePosition = 0,
							PlaySpeed = 0,
							Priority = "Action3"
						})
						spawn(function()
							repeat
								RunService.Stepped:Wait()

								local pairs_ = pairs
								local Humanoid = LocalPlayer.Character:WaitForChild("Humanoid")

								for _, v in pairs_(Humanoid:GetPlayingAnimationTracks()) do
									if not v.Animation.AnimationId:match("rbxassetid://3541114300") then
										if not v.Animation.AnimationId:match("rbxassetid://13850634687") then
											if not v.Animation.AnimationId:match("rbxassetid://13850660986") then
												if not v.Animation.AnimationId:match("rbxassetid://2788309317") then
													if not v.Animation.AnimationId:match("rbxassetid://2788308661") then
														if not v.Animation.AnimationId:match("rbxassetid://2788311138") then
															if not v.Animation.AnimationId:match("rbxassetid://2788309982") then
																continue
															end
														end
													end
												end
											end
										end
									end

									v:Stop()
									v.Priority = Enum.AnimationPriority.Core
								end

								if LocalPlayer.Character:FindFirstChild("Combat") then
									local Combat = LocalPlayer.Character:FindFirstChild("Combat")

									while true do
										Combat:Activate()
										LocalPlayer.Character:FindFirstChild("Combat"):Deactivate()

										local exitTo

										while true do
											AnimPlay({
												Id = 8254787838,
												Speed = 8.15,
												TimePosition = 0,
												PlaySpeed = 0,
												Priority = "Action4"
											})
											AnimPlay({
												Id = 8254789608,
												StopCurrent = true
											})
											AnimPlay({
												Id = 8254792138,
												StopCurrent = true
											})
											AnimPlay({
												Id = 8254794168,
												StopCurrent = true
											})
											task.wait(0.013)
											AnimPlay({
												Id = 8254789608,
												Speed = 8.15,
												TimePosition = 0,
												PlaySpeed = 0,
												Priority = "Action4"
											})
											AnimPlay({
												Id = 8254787838,
												StopCurrent = true
											})
											AnimPlay({
												Id = 8254792138,
												StopCurrent = true
											})
											AnimPlay({
												Id = 8254794168,
												StopCurrent = true
											})
											task.wait(0.013)
											AnimPlay({
												Id = 8254792138,
												Speed = 8.15,
												TimePosition = 0,
												PlaySpeed = 0,
												Priority = "Action4"
											})
											AnimPlay({
												Id = 8254789608,
												StopCurrent = true
											})
											AnimPlay({
												Id = 8254787838,
												StopCurrent = true
											})
											AnimPlay({
												Id = 8254794168,
												StopCurrent = true
											})
											task.wait(0.013)
											AnimPlay({
												Id = 8254794168,
												Speed = 8.15,
												TimePosition = 0,
												PlaySpeed = 0,
												Priority = "Action4"
											})
											AnimPlay({
												Id = 8254789608,
												StopCurrent = true
											})
											AnimPlay({
												Id = 8254787838,
												StopCurrent = true
											})
											AnimPlay({
												Id = 8254792138,
												StopCurrent = true
											})

											if barragepunch == false then
												break
											end

											RunService.Stepped:Wait()

											local pairs_2 = pairs
											local Humanoid2 = LocalPlayer.Character:WaitForChild("Humanoid")

											for _, v in pairs_2(Humanoid2:GetPlayingAnimationTracks()) do
												if not v.Animation.AnimationId:match("rbxassetid://3541114300") then
													if not v.Animation.AnimationId:match("rbxassetid://13850634687") then
														if not v.Animation.AnimationId:match("rbxassetid://13850660986") then
															if not v.Animation.AnimationId:match("rbxassetid://2788309317") then
																if not v.Animation.AnimationId:match("rbxassetid://2788308661") then
																	if not v.Animation.AnimationId:match("rbxassetid://2788311138") then
																		if not v.Animation.AnimationId:match("rbxassetid://2788309982") then
																			continue
																		end
																	end
																end
															end
														end
													end
												end

												v:Stop()
												v.Priority = Enum.AnimationPriority.Core
											end

											if LocalPlayer.Character:FindFirstChild("Combat") then
												exitTo = 1

												break
											end

											LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
										end

										if exitTo == 1 then
											Combat = LocalPlayer.Character:FindFirstChild("Combat")

											continue
										end

										break
									end

									return
								end

								LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
								AnimPlay({
									Id = 8254787838,
									Speed = 8.15,
									TimePosition = 0,
									PlaySpeed = 0,
									Priority = "Action4"
								})
								AnimPlay({
									Id = 8254789608,
									StopCurrent = true
								})
								AnimPlay({
									Id = 8254792138,
									StopCurrent = true
								})
								AnimPlay({
									Id = 8254794168,
									StopCurrent = true
								})
								task.wait(0.013)
								AnimPlay({
									Id = 8254789608,
									Speed = 8.15,
									TimePosition = 0,
									PlaySpeed = 0,
									Priority = "Action4"
								})
								AnimPlay({
									Id = 8254787838,
									StopCurrent = true
								})
								AnimPlay({
									Id = 8254792138,
									StopCurrent = true
								})
								AnimPlay({
									Id = 8254794168,
									StopCurrent = true
								})
								task.wait(0.013)
								AnimPlay({
									Id = 8254792138,
									Speed = 8.15,
									TimePosition = 0,
									PlaySpeed = 0,
									Priority = "Action4"
								})
								AnimPlay({
									Id = 8254789608,
									StopCurrent = true
								})
								AnimPlay({
									Id = 8254787838,
									StopCurrent = true
								})
								AnimPlay({
									Id = 8254794168,
									StopCurrent = true
								})
								task.wait(0.013)
								AnimPlay({
									Id = 8254794168,
									Speed = 8.15,
									TimePosition = 0,
									PlaySpeed = 0,
									Priority = "Action4"
								})
								AnimPlay({
									Id = 8254789608,
									StopCurrent = true
								})
								AnimPlay({
									Id = 8254787838,
									StopCurrent = true
								})
								AnimPlay({
									Id = 8254792138,
									StopCurrent = true
								})
							until barragepunch == false
						end)
						spawn(function()
							repeat
								task.wait()
								MoveTo(0, 0, -4.85)
							until barragepunch == false

							AnimPlay({
								Id = 782841498,
								StopCurrent = true
							})
						end)
					end
					Vanishing = function()
						Stop()
						Noclip(true)

						if (LocalPlayer.Character.HumanoidRootPart.Position - getRoot(u71).Position).Magnitude < 10 then
							if StandMode == "Star Platinum : OverHeaven" then
								play(8925615447, true)
							elseif StandMode == "Star Platinum, Za Warudo!" then
								play(8925615447, true)
							elseif StandMode == "Star Platinum: The World" then
								play(8925615447, true)
							elseif StandMode ~= "TheWorld" then
								if StandMode == "C moon" then
									play(6846384358, true)
								elseif StandMode == "King Crimson" then
									play(3373956700, true)
								elseif StandMode == "MIH" then
									play(6846383994, true)
								elseif StandMode ~= "D4C" and StandMode == "Killer Queen" then
									play(6846384546, true)
								end
							end

							if Smoothing then
								MoveTo(-0.2, -200, 1.4)
								task.wait(0.5)
							else
								MoveTo(-0.2, -10, 1.4)
								task.wait(0.25)
							end

							pcall(DestroyBodyStuff)
							Vanish(true)
							Noclip(true)
							getRoot(LocalPlayer).CFrame = CFrame.new(0, 100, 0)
						else
							pcall(DestroyBodyStuff)
							Vanish(true)
							Noclip(true)
							getRoot(LocalPlayer).CFrame = CFrame.new(0, 100, 0)
						end
					end
					Heal = function()
						Stop()
						Noclip(true)
						getHumanoid(LocalPlayer):UnequipTools()
						Buying(Find_Item("[Taco]"))
						LocalPlayer.Backpack:FindFirstChild("[Taco]").Parent = LocalPlayer.Character
						getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(0, 50, 0)
						task.wait(0.1)
						Follow(true)

						repeat
							RunService.Stepped:Wait()
							LocalPlayer.Character:FindFirstChild("[Taco]"):Activate()
						until not LocalPlayer.Character:FindFirstChild("[Taco]")
					end
					Wheel = function(p120)
						workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].RBWheel.CFrame = p120 * CFrame.new(5, 5, 0)
						workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].RTWheel.CFrame = p120 * CFrame.new(-5, 5, 0)
						workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].LTWheel.CFrame = p120 * CFrame.new(0, 5, 5)
						workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].LBWheel.CFrame = p120 * CFrame.new(0, 5, -5)
						ZeroVelocity___(workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].RBWheel)
						ZeroVelocity___(workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].RTWheel)
						ZeroVelocity___(workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].LTWheel)
						ZeroVelocity___(workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].LBWheel)
					end

					local u515 = false

					Cart = function(p121)
						task.spawn(function()
							StopAnim()
							ZeroVelocity___(workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].Seat)
							Wheel(p121)
						end)
						pcall(function()
							u515 = false
							RunService.Heartbeat:Wait()

							if u515 then
								return
							end

							u515 = true

							local Seat = workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].Seat

							Seat.CFrame = p121
							RunService.RenderStepped:Wait()
							Seat.CFrame = CFrame.new(0, 100, 0)
						end)
					end
					Ride = function()
						LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
						u62 = true

						if not workspace.OldVehicles:FindFirstChild(LocalPlayer.Name .. "BIKE") then
							local v517 = Find_Item("[FoodsCart]")

							while true do
								task.wait()
								CustomOffsets(CFrame.new(v517.Head.Position) * CFrame.new(0, -5, 0))
								fireclickdetector(v517.ClickDetector)

								if workspace.OldVehicles:FindFirstChild(LocalPlayer.Name .. "BIKE") then
									break
								elseif follow == true then
									break
								end
							end
						end

						if getHumanoid(LocalPlayer).Sit == false then
							task.wait()
							firetouchinterest(LocalPlayer.Character.HumanoidRootPart, workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].VehicleSeat, 0)

							local CustomOffsets_ = CustomOffsets
							local CFrame_ = workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].VehicleSeat.CFrame
							local CFrame_2 = CFrame

							while true do
								CustomOffsets_(CFrame_ * CFrame_2.new(0, 2, 0))

								if getHumanoid(LocalPlayer).Sit == true or follow == true then
									break
								else
									task.wait()
									firetouchinterest(LocalPlayer.Character.HumanoidRootPart, workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].VehicleSeat, 0)
									CustomOffsets_ = CustomOffsets
									CFrame_ = workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].VehicleSeat.CFrame
									CFrame_2 = CFrame
								end
							end

							LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
							getHumanoid(LocalPlayer):UnequipTools()
						end
					end
					DropCart = function()
						local u521 = false

						task.delay(0.1, function()
							u521 = true
						end)
						task.spawn(function()
							repeat
								task.wait()
								Cart(CFrame.new(0, 100, 0))
							until u521

							getHumanoid(LocalPlayer).Sit = false
							task.wait()
						end)
					end
					TP = function(p122, p123)
						if v63 == false then
							Stop()

							if TPMode ~= "Cart" then
								if TPMode == "Knock" then
									Noclip(true)

									if KO(p123).Value == false then
										MainEvent:FireServer("LeaveCrew")
										Equip("Combat")
										task.wait()

										if u48 then
											u48:Disconnect()
											u48 = nil
										end

										repeat
											RunService.Stepped:Wait()

											if KO(p123).Value == false then
												MainEvent:FireServer("ChargeButton")
												circle = true
											end
										until KO(p123).Value == true

										circle = false
										RunService.heartbeat:wait()

										local v522 = getRoot(LocalPlayer)

										while true do
											v522.CFrame = getRoot(p123).CFrame * CFrame.new(0, 100, 0)

											if Attacking(LocalPlayer).Value == false then
												break
											else
												RunService.heartbeat:wait()
												v522 = getRoot(LocalPlayer)
											end
										end

										repeat
											RunService.Heartbeat:Wait()

											if KO(p123).Value == true then
												circle = false
												getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(p123).Position) * CFrame.new(0, 5, 0)
												task.wait(0.2)
												MainEvent:FireServer("Grabbing")
												task.wait(0.1)
												getRoot(LocalPlayer).CFrame = p122
												task.wait(0.4)
												MainEvent:FireServer("Grabbing")
											end
										until KO(p123).Value == false

										Vanishing()
										task.wait(1)
										MainEvent:FireServer("JoinCrew", CrewID)
										MainScreenGui.Crew.CrewFrame:GetPropertyChangedSignal("Visible"):Wait()
										MainScreenGui.Crew.CrewFrame.Visible = false
									else
										local exitTo

										while true do
											RunService.Heartbeat:Wait()

											if KO(p123).Value == true then
												exitTo = 1

												break
											elseif KO(p123).Value == false then
												break
											end
										end

										if exitTo == 1 then
											circle = false
											getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(p123).Position) * CFrame.new(0, 5, 0)
											task.wait(0.2)
											MainEvent:FireServer("Grabbing")
											task.wait(0.1)
											getRoot(LocalPlayer).CFrame = p122

											while true do
												task.wait(0.4)
												MainEvent:FireServer("Grabbing")

												local exitTo2

												while KO(p123).Value ~= false do
													RunService.Heartbeat:Wait()

													if KO(p123).Value == true then
														exitTo2 = 1

														break
													end
												end

												if exitTo2 ~= 1 then
													break
												end

												circle = false
												getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(p123).Position) * CFrame.new(0, 5, 0)
												task.wait(0.2)
												MainEvent:FireServer("Grabbing")
												task.wait(0.1)
												getRoot(LocalPlayer).CFrame = p122
											end
										end

										Vanishing()
									end
								end
							elseif KO(p123).Value == false then
								Ride()

								while true do
									task.wait()
									Cart(CFrame.new(getRoot(p123).Position + Vector3.new(0, 0, 0) + getHumanoid(p123).MoveDirection * 0.85 * getHumanoid(p123).WalkSpeed))

									if workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].Seat:FindFirstChild("SeatWeld") or getHumanoid(p123).Sit == true or KO(p123).Value == true then
										break
									elseif Workspace.Vehicles:FindFirstChild(p123.Name) or follow == true then
										break
									end
								end

								task.wait()
								Cart(CFrame.new(p122.Position + p123.Character.Humanoid.MoveDirection * 10))

								if workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].Seat:FindFirstChild("SeatWeld") then
									while follow ~= true do
										task.wait()
										Cart(CFrame.new(p122.Position + p123.Character.Humanoid.MoveDirection * 10))

										if not workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].Seat:FindFirstChild("SeatWeld") then
											break
										end
									end
								end

								DropCart()
								Vanish(true)
							else
								local exitTo3

								while true do
									RunService.Heartbeat:Wait()

									if KO(p123).Value == true then
										exitTo3 = 1

										break
									elseif KO(p123).Value == false then
										break
									end
								end

								if exitTo3 == 1 then
									circle = false
									getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(p123).Position) * CFrame.new(0, 5, 0)
									task.wait(0.2)
									MainEvent:FireServer("Grabbing")
									task.wait(0.1)
									getRoot(LocalPlayer).CFrame = p122

									local task_ = task

									while true do
										task_.wait(0.4)
										MainEvent:FireServer("Grabbing")

										local exitTo4

										while KO(p123).Value ~= false do
											RunService.Heartbeat:Wait()

											if KO(p123).Value == true then
												exitTo4 = 1

												break
											end
										end

										if exitTo4 ~= 1 then
											break
										end

										circle = false
										getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(p123).Position) * CFrame.new(0, 5, 0)
										task.wait(0.2)
										MainEvent:FireServer("Grabbing")
										task.wait(0.1)
										getRoot(LocalPlayer).CFrame = p122
										task_ = task
									end
								end

								Vanishing()
							end
						end
					end
					TPGrabbed = function(p124, p125)
						Stop()
						Noclip(true)
						getRoot(LocalPlayer).CFrame = p124
						task.wait(0.5)
						MainEvent:FireServer("Grabbing")
						task.wait(0.5)
						getRoot(LocalPlayer).CFrame = getRoot(p125).CFrame * CFrame.new(0, 50, 0)
						task.wait(0.1)
						Follow(true)
					end
					Moved = function(p126)
						if StopHoverAnim then
							return
						end

						if getHumanoid(p126).MoveDirection.Magnitude > 0 then
							if FlyMode == "FlyV1" then
								AnimPlay({
									Id = 3541114300,
									PlaySpeed = 0.3,
									StopCurrent = true
								})
								AnimPlay({
									Id = 3541044388,
									Priority = "Action4",
									PlaySpeed = 0.3,
									ReturnCurrent = true
								})
							elseif FlyMode == "FlyV2" then
								AnimPlay({
									Id = 3541114300,
									Priority = "Action4",
									PlaySpeed = 0.3,
									ReturnCurrent = true
								})
								AnimPlay({
									Id = 3541044388,
									Priority = "Action4",
									PlaySpeed = 0.3,
									ReturnCurrent = true
								})
							elseif FlyMode == "Hover" then
								AnimPlay({
									Id = 3541114300,
									PlaySpeed = 0.3,
									StopCurrent = true
								})
							elseif FlyMode == "Glide" then
								AnimPlay({
									Id = 3541114300,
									PlaySpeed = 0.3,
									StopCurrent = true
								})
								AnimPlay({
									Id = 3084858603,
									Priority = "Action4",
									PlaySpeed = 0.3,
									ReturnCurrent = true
								})
							elseif FlyMode == "Star_Platinum_YBA" then
								AnimPlay({
									Id = 132265247582111,
									PlaySpeed = 0.3,
									StopCurrent = true
								})
								AnimPlay({
									Id = 140008449641609,
									Priority = "Action4",
									PlaySpeed = 0.3,
									ReturnCurrent = true
								})
							else
								if FlyMode == "Star_Platinum_The_World_YBA" then
									AnimPlay({
										Id = 123739811514617,
										PlaySpeed = 0.3,
										StopCurrent = true
									})
									AnimPlay({
										Id = 140008449641609,
										Priority = "Action4",
										PlaySpeed = 0.3,
										ReturnCurrent = true
									})

									return
								end

								if FlyMode == "Killer_Queen_YBA" then
									AnimPlay({
										Id = 83301486567360,
										PlaySpeed = 0.3,
										StopCurrent = true
									})
									AnimPlay({
										Id = 140008449641609,
										Priority = "Action4",
										PlaySpeed = 0.3,
										ReturnCurrent = true
									})

									return
								end

								if FlyMode == "Golden_Experience_YBA" then
									AnimPlay({
										Id = 127124369027349,
										PlaySpeed = 0.3,
										StopCurrent = true
									})
									AnimPlay({
										Id = 140008449641609,
										Priority = "Action4",
										PlaySpeed = 0.3,
										ReturnCurrent = true
									})

									return
								end

								if FlyMode == "The_World_YBA" then
									AnimPlay({
										Id = 138668832731436,
										PlaySpeed = 0.3,
										StopCurrent = true
									})
									AnimPlay({
										Id = 140008449641609,
										Priority = "Action4",
										PlaySpeed = 0.3,
										ReturnCurrent = true
									})

									return
								end

								if FlyMode == "The_World_OverHeaven_YBA" then
									AnimPlay({
										Id = 107501461961978,
										PlaySpeed = 0.3,
										StopCurrent = true
									})
									AnimPlay({
										Id = 140008449641609,
										Priority = "Action4",
										PlaySpeed = 0.3,
										ReturnCurrent = true
									})

									return
								end

								if FlyMode == "D4C_YBA" then
									AnimPlay({
										Id = 101871296207276,
										PlaySpeed = 0.3,
										StopCurrent = true
									})
									AnimPlay({
										Id = 140008449641609,
										Priority = "Action4",
										PlaySpeed = 0.3,
										ReturnCurrent = true
									})

									return
								elseif FlyMode == "Heaven" then
									AnimPlay({
										Id = 3541114300,
										PlaySpeed = 0.3,
										StopCurrent = true
									})
									AnimPlay({
										Id = 13850634687,
										PlaySpeed = 0.3,
										StopCurrent = true
									})
									AnimPlay({
										Id = 3084858603,
										Priority = "Action4",
										PlaySpeed = 0.3,
										ReturnCurrent = true
									})
								end
							end
						elseif FlyMode == "FlyV1" then
							AnimPlay({
								Id = 3541044388,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 3541114300,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "FlyV2" then
							AnimPlay({
								Id = 3541044388,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 3541114300,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "Hover" then
							AnimPlay({
								Id = 3541114300,
								PlaySpeed = 0.3,
								StopCurrent = true
							})
						elseif FlyMode == "Glide" then
							AnimPlay({
								Id = 3084858603,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 3541114300,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "Star_Platinum_YBA" then
							AnimPlay({
								Id = 140008449641609,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 132265247582111,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "Star_Platinum_The_World_YBA" then
							AnimPlay({
								Id = 140008449641609,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 123739811514617,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "Killer_Queen_YBA" then
							AnimPlay({
								Id = 140008449641609,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 83301486567360,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "Golden_Experience_YBA" then
							AnimPlay({
								Id = 140008449641609,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 127124369027349,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "The_World_YBA" then
							AnimPlay({
								Id = 140008449641609,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 138668832731436,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "The_World_OverHeaven_YBA" then
							AnimPlay({
								Id = 140008449641609,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 107501461961978,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "D4C_YBA" then
							AnimPlay({
								Id = 140008449641609,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 101871296207276,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "Heaven" then
							AnimPlay({
								Id = 3541114300,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
							AnimPlay({
								Id = 13850634687,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
							AnimPlay({
								Id = 3084858603,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
						end
					end
					MaskHide = function()
						if MaskMode == "Skull" then
							LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
							Buying(Find_Item("[Skull Mask]"))
							LocalPlayer.Backpack:WaitForChild("[Mask]").Parent = LocalPlayer.Character
							LocalPlayer.Character:WaitForChild("[Mask]"):Activate()
							getHumanoid(LocalPlayer):UnequipTools()
						elseif MaskMode == "Breathing" then
							LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
							Buying(Find_Item("[Breathing Mask]"))
							LocalPlayer.Backpack:WaitForChild("[Mask]").Parent = LocalPlayer.Character
							LocalPlayer.Character:WaitForChild("[Mask]"):Activate()
							getHumanoid(LocalPlayer):UnequipTools()
						elseif MaskMode == "Paintball" then
							LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
							Buying(Find_Item("[Paintball Mask]"))
							LocalPlayer.Backpack:WaitForChild("[Mask]").Parent = LocalPlayer.Character
							LocalPlayer.Character:WaitForChild("[Mask]"):Activate()
							getHumanoid(LocalPlayer):UnequipTools()
						elseif MaskMode == "Pumpkin" then
							LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
							Buying(Find_Item("[Pumpkin Mask]"))
							LocalPlayer.Backpack:WaitForChild("[Mask]").Parent = LocalPlayer.Character
							LocalPlayer.Character:WaitForChild("[Mask]"):Activate()
							getHumanoid(LocalPlayer):UnequipTools()
						elseif MaskMode == "Hockey" then
							LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
							Buying(Find_Item("[Hockey Mask]"))
							LocalPlayer.Backpack:WaitForChild("[Mask]").Parent = LocalPlayer.Character
							LocalPlayer.Character:WaitForChild("[Mask]"):Activate()
							getHumanoid(LocalPlayer):UnequipTools()
						elseif MaskMode == "Ninja" then
							LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
							Buying(Find_Item("[Ninja Mask]"))
							LocalPlayer.Backpack:WaitForChild("[Mask]").Parent = LocalPlayer.Character
							LocalPlayer.Character:WaitForChild("[Mask]"):Activate()
							getHumanoid(LocalPlayer):UnequipTools()
						elseif MaskMode == "Surgeon" then
							LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
							Buying(Find_Item("[Surgeon Mask]"))
							LocalPlayer.Backpack:WaitForChild("[Mask]").Parent = LocalPlayer.Character
							LocalPlayer.Character:WaitForChild("[Mask]"):Activate()
							getHumanoid(LocalPlayer):UnequipTools()
						elseif MaskMode == "Riot" then
							LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
							Buying(Find_Item("[Riot Mask]"))
							LocalPlayer.Backpack:WaitForChild("[Mask]").Parent = LocalPlayer.Character
							LocalPlayer.Character:WaitForChild("[Mask]"):Activate()
							getHumanoid(LocalPlayer):UnequipTools()
						end
					end

					local function v528(p127)
						for _, child in pairs(p127:GetChildren()) do
							if child:IsA("Accessory") then
								child:Destroy()
							end
						end
					end

					Stop = function()
						if u41 then
							return
						end

						AnimPlay({
							Id = 4784557631,
							StopCurrent = true
						})
						ZeroVelocity___(getRoot(LocalPlayer))
						u62 = false
						getHumanoid(LocalPlayer):ChangeState(8)
						spawn(DestroyBodyStuff)
						AntiVoid = true
						GunAutokill(false)
						TaserAutokill = false
						Annoy(false)
						Follow(false)
						Noclip(false)
						Vanish(false)
						bring = false
						Knocked(false)
						Kills(false)
						StompTarget(false)
						circle = false
						Arrest(false)
						barragepos = false
						barragepunch = false
						block = false
						mimic(false)
						GunKnock(false)
						GunStomp(false)
						Strafe(false)
						u44 = false
						ORA = false
						Stab = false
						AutoWeight = false
						KnifeAnnoy(false)
						autodrop(false)
						SMITE(false)
						Bagging = false
						Aura(false)
						boxing(false)
						Fog(false)
						Fog1(false)
						UpFog(false)
						FlatFog(false)
						FogAura(false)
						VerticalFog(false)
						RunService:UnbindFromRenderStep("Test")
						RunService:UnbindFromRenderStep("FOG")
						getHumanoid(LocalPlayer):UnequipTools()
					end
					InsertOn(getgenv().GlobalConnection, BusChatted:Connect(function(message)
						if string.lower(message) == "/e q" then
							Summoning()
						elseif string.lower(message) == "/e q1" then
							SummonPose1()
						elseif string.lower(message) == "/e q2" then
							SummonPose2()
						elseif string.lower(message) == "/e q3" then
							SummonPose3()
						elseif string.lower(message) == "/e w" then
							Vanishing()
						elseif string.lower(message) == "/e msg" then
							Chat(Msg)
						elseif string.lower(message) == "/e rj" then
							game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
						elseif string.lower(message) == "/e heal" then
							Heal()
						elseif string.lower(message) == "/e song" then
							play(CustomSong, false, true)
						elseif string.lower(message) == "/e re" then
							pcall(Reset)
						end
					end))
					Create(false, "Code!", function()
						local lib3 = loadstring(game:HttpGet("https://raw.githubusercontent.com/XK5NG/XK5NG.github.io/main/Promo"))()
						local v532 = #lib3 * 5

						v136({
							Title = "This gonna take " .. v532 .. " second to use " .. #lib3 .. " code",
							ImageBGTransparency = 0.5,
							ColorR = 255,
							ColorG = 255,
							ColorB = 255,
							Duration = v532
						})

						for _, v in pairs(lib3) do
							game:GetService("ReplicatedStorage").MainEvent:FireServer("EnterPromoCode", v)
							v136({
								Title = "Code : " .. v,
								ImageBGTransparency = 0.5,
								ColorR = 255,
								ColorG = 255,
								ColorB = 255,
								Duration = 1
							})
							task.wait(5)
						end

						v136({
							Title = "All code redeemed",
							ImageBGTransparency = 0.5,
							ColorR = 255,
							ColorG = 255,
							ColorB = 255,
							Duration = 1
						})
					end)
					Create(true, "ShowSc!", function()
						RunService:Set3dRenderingEnabled(true)
					end)
					Create(true, "Hidesc!", function()
						RunService:Set3dRenderingEnabled(false)
					end)
					Create(true, "Rejoin!", function()
						game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
					end)
					Create(true, "Rj!", function()
						game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
					end)
					Create(true, "Cl", function()
						StarterGui:SetCore("DevConsoleVisible", true)
					end)
					Create(true, "Ucl", function()
						StarterGui:SetCore("DevConsoleVisible", false)
					end)
					Create(true, "leave!", function()
						LocalPlayer:Kick("leave")
						game:Shutdown()
					end)
					Create(false, "Re!", function()
						Stop()
						pcall(Reset)
					end)
					Create(false, "Refresh!", function()
						MainEvent:FireServer("Block", false)
					end)

					local t32 = {}

					Create(false, "ac", function(p128)
						if t32[p128.Name] then
							Chat("Autocall already activated " .. CustomName)
						else
							t32[p128.Name] = true
							p128.Character.ChildAdded:Connect(function(child)
								if child.Name == "[Phone]" then
									task.wait(0.01)
									ReplicatedStorage.MainEvent:FireServer("PhoneCall", p128.Name)
								end
							end)
						end
					end)
					Create(false, CustomSummon, function(p129)
						u71 = p129
						Summoning()

						if ChatCmds == true then
							Chat("Im here, " .. CustomName .. "!")
						end
					end)
					Create(false, "s", function(p130)
						u71 = p130
						Summon()
					end)
					Create(false, "Summon1!", function(p131)
						u71 = p131
						SummonPose1()
					end)
					Create(false, "Summon2!", function(p132)
						u71 = p132
						SummonPose2()
					end)
					Create(false, "Summon3!", function(p133)
						u71 = p133
						SummonPose3()
					end)
					Create(false, "Desummon!", function(p134)
						u71 = p134
						Vanishing()
					end)
					Create(false, "Killer Queen!", function(p135)
						u71 = p135
						Summon()
					end)
					Create(false, "Star Platinum: The World", function(p136)
						u71 = p136
						SummonPose3()
					end)
					Create(false, "Star Platinum : OverHeaven", function(p137)
						u71 = p137
						SummonPose3()
					end)
					Create(false, "Star Platinum, Za Warudo!", function(p138)
						u71 = p138
						SummonPose3()
					end)
					Create(false, "Star Platinum!", function(p139)
						u71 = p139
						Summon()
					end)
					Create(false, "ZA WARUDO : OVER HEAVEN", function(p140)
						u71 = p140
						SummonPose1()
					end)
					Create(false, "C moon!", function(p141)
						u71 = p141
						SummonPose2()
					end)
					Create(false, "D4C!", function(p142)
						u71 = p142
						SummonPose1()
					end)
					Create(false, "King Crimson!", function(p143)
						u71 = p143
						SummonPose1()
					end)
					Create(false, "Made In Heaven!", function(p144)
						u71 = p144
						SummonPose3()
					end)
					Create(false, "Vanish!", function(p145)
						u71 = p145
						Vanishing()
					end)
					Create(false, "v", function(p146)
						u71 = p146
						Vanishing()
					end)
					Create(false, "Vhc!", function()
						Stop()
						getRoot(LocalPlayer).CFrame = Workspace.VehicleSpawner.Sign.Part.CFrame * CFrame.new(0, -5, 0)
						task.wait(0.5)

						for _, descendant in pairs(Workspace.VehicleSpawner.Sign.Part:GetDescendants()) do
							if descendant:IsA("ProximityPrompt") then
								fireproximityprompt(descendant)
							end
						end

						task.wait(0.5)

						for _, descendant in pairs(Workspace.Vehicles:GetDescendants()) do
							if descendant:IsA("ProximityPrompt") then
								fireproximityprompt(descendant)
							end
						end

						task.wait(0.3)
						Workspace.Vehicles:FindFirstChild(LocalPlayer.Name).CFrame = getRoot(u58).CFrame
						task.wait(0.3)
						game:GetService("ReplicatedStorage"):WaitForChild("Bike"):WaitForChild("Events"):WaitForChild("PacketReceiver"):FireServer("PassengerDismount")
						game:GetService("ReplicatedStorage"):WaitForChild("Bike"):WaitForChild("Events"):WaitForChild("PacketReceiver"):FireServer("GetOff")
						Vanishing()
					end)
					AutoSaved = function(p147)
						if KO(p147).Value == true then
							Stop()
							Noclip(true)
							task.spawn(function()
								while true do
									task.wait()

									if KO(p147).Value == true then
										StompOffset(p147)
									end

									if KO(p147).Value ~= false then
										if not p147.Character:FindFirstChild("GRABBING_CONSTRAINT") then
											continue
										end
									end

									break
								end
							end)
							task.spawn(function()
								repeat
									task.wait()

									if KO(p147).Value == true then
										task.wait(0.2)
										MainEvent:FireServer("Grabbing")
										task.wait(0.3)
									end

									if KO(p147).Value == false then
										break
									end
								until p147.Character:FindFirstChild("GRABBING_CONSTRAINT")
							end)

							while true do
								task.wait()

								if KO(p147).Value == false then
									break
								elseif p147.Character:FindFirstChild("GRABBING_CONSTRAINT") then
									break
								end
							end

							local u540 = false

							task.delay(0.1, function()
								u540 = true
							end)
							task.spawn(function()
								repeat
									task.wait()

									if AutoSaveLocation == "DA_FURNITURE" then
										CustomOffsets(CFrame.new(-484, 95, -100))
									elseif AutoSaveLocation == "Downhill_Rooftop" then
										CustomOffsets(CFrame.new(-328, 80, -298))
									elseif AutoSaveLocation == "Uphill_Rooftop" then
										CustomOffsets(CFrame.new(-299, 106, -614))
									end
								until u540 == true
							end)
							task.wait(0.05)
							MainEvent:FireServer("Grabbing")
							DisconnectConnection("AutoSaving" .. p147.Name)
							Vanish(true)
							task.wait(0.5)

							repeat
								task.wait()
							until KO(p147).Value == false

							local function v541()
								AutoSaved(p147)
							end

							CreateSingleConnection("AutoSaving" .. p147.Name, KO(p147):GetPropertyChangedSignal("Value"):Connect(v541))
						end
					end
					Create(false, ".Autosave", function(p148)
						DisconnectConnection("AutoSaving" .. p148.Name)
						DisconnectConnection("AutoSaveCharacterAdded" .. p148.Name)
						CreateSingleConnection("AutoSaving" .. p148.Name, KO(p148):GetPropertyChangedSignal("Value"):Connect(function()
							AutoSaved(p148)
						end))
						CreateSingleConnection("AutoSaveCharacterAdded" .. p148.Name, p148.CharacterAdded:Connect(function()
							DisconnectConnection("AutoSaving" .. p148.Name)
							CreateSingleConnection("AutoSaving" .. p148.Name, KO(p148):GetPropertyChangedSignal("Value"):Connect(function()
								AutoSaved(p148)
							end))
						end))

						if ChatCmds == true then
							Chat("Autosave activated for " .. p148.Name)
						end
					end)
					Create(false, ".unautosave", function(p149)
						DisconnectConnection("AutoSaving" .. p149.Name)
						DisconnectConnection("AutoSaveCharacterAdded" .. p149.Name)

						if ChatCmds == true then
							Chat("Autosave deactivated for " .. p149.Name)
						end
					end)
					Create(false, ".Revange", function()
						Stop()
						EquipAttack()
						Noclip(true)
						Knocked = true
					end)
					Create(false, ".t", function()
						Chat("TARGET : " .. u66.Name)
					end)
					Create(false, ".laststomp", function()
						if Last_STOMP____ == false then
							BotReply("Last stomp enabled.")
							Last_STOMP____ = true
						else
							BotReply("Last stomp disabled.")
							Last_STOMP____ = false
						end
					end)
					Create(false, "Combat!", function()
						attackMode = "Combat"
						Chat("Attack Mode: " .. attackMode)
					end)
					Create(false, "Knife!", function()
						Stop()
						attackMode = "Knife"
						Buying(Find_Item("[Knife]"))
						Chat("Attack Mode: " .. attackMode)
						getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame
						Summon()
					end)
					Create(false, "Sign!", function()
						Stop()
						attackMode = "StopSign"
						Buying(Find_Item("[StopSign]"))
						Chat("Attack Mode: " .. attackMode)
						getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame
						Summon()
					end)
					Create(false, "Pitch!", function()
						Stop()
						attackMode = "Pitchfork"
						Buying(Find_Item("[Pitchfork]"))
						Chat("Attack Mode: " .. attackMode)
						getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame
						Summon()
					end)
					Create(false, "Whip!", function()
						Stop()
						attackMode = "Whip"
						Buying(Find_Item("[Whip]"))
						Chat("Attack Mode: " .. attackMode)
						getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame
						Summon()
					end)
					Create(false, ".Classic", function()
						pcall(DestroyBodyStuff)
						Smoothing = false
					end)
					Create(false, ".Smooth", function()
						Smoothing = true
					end)
					Create(false, ".walk", function()
						Stop()
						getHumanoid(LocalPlayer):ChangeState(8)
						u62 = true
						AntiStomp = false
						blocking(false)
						getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u58).Position) * CFrame.new(0, 4, 0)
						MainEvent:FireServer("LeaveCrew")
					end)
					Create(false, "Police!", function()
						fireclickdetector(Workspace.Ignored["Join/Leave"].ClickDetector)

						repeat
							task.wait()
						until LocalPlayer.PlayerGui.MainScreenGui.AreYouSure.Visible == true

						LocalPlayer.PlayerGui.MainScreenGui.AreYouSure.Visible = false
						firesignal(LocalPlayer.PlayerGui.MainScreenGui.AreYouSure.TextButton.MouseButton1Click)
					end)
					Create(false, "Classic!", function()
						pcall(DestroyBodyStuff)
						Smoothing = false
					end)
					Create(false, "Smooth!", function()
						Smoothing = true
					end)
					Create(false, ".FlyV1", function()
						FlyMode = "FlyV1"
					end)
					Create(false, ".FlyV2", function()
						FlyMode = "FlyV2"
						pcall(StopAnim)
					end)
					Create(false, ".Glide", function()
						FlyMode = "Glide"
						pcall(StopAnim)
					end)
					Create(false, ".Heaven", function()
						FlyMode = "Heaven"
						pcall(StopAnim)
					end)
					Create(false, ".Hover", function()
						FlyMode = "Hover"
						pcall(StopAnim)
					end)
					Create(false, ".Skull", function()
						MaskMode = "Skull"
						MaskHide()
					end)
					Create(false, ".Pumpkin", function()
						MaskMode = "Pumpkin"
						MaskHide()
					end)
					Create(false, ".Paintball", function()
						MaskMode = "Paintball"
						MaskHide()
					end)
					Create(false, ".Hockey", function()
						MaskMode = "Hockey"
						MaskHide()
					end)
					Create(false, ".Ninja", function()
						MaskMode = "Ninja"
						MaskHide()
					end)
					Create(false, ".Riot", function()
						MaskMode = "Riot"
						MaskHide()
					end)
					Create(false, ".Surgeon", function()
						MaskMode = "Surgeon"
						MaskHide()
					end)
					Create(false, "Autodrop!", function()
						Chat("Autodrop Enabled!")
						autodrop(true)
					end)
					Create(false, "Unautodrop!", function()
						Chat("Autodrop Disabled!")
						autodrop(false)
					end)
					Create(false, "Heal!", function()
						Heal()
					end)
					Create(false, "Stop!", function()
						Stop()
					end)
					Create(false, "StopAudio!", function()
						StopAudio()
					end)
					Create(false, "Song!", function()
						play(CustomSong, false, true)
					end)
					Create(false, "Caura!", function()
						if Sounds == true then
							play(8655611378, true)
						end

						autopickupcash(true)

						if ChatCmds == true then
							Chat("Cashaura Enabled!")
						end
					end)
					Create(false, "Uncaura!", function()
						if Sounds == true then
							play(8655611378, true)
						end

						autopickupcash(false)

						if ChatCmds == true then
							Chat("Cashaura Disabled!")
						end
					end)
					Create(false, "unmimic!", function()
						if ChatCmds == true then
							Chat("Mimic Disabled " .. CustomName .. "!")
						end

						if Sounds == true then
							play(8655611378, true, true)
						end

						Follow(true)
						Noclip(true)
					end)
					Create(false, "mimic!", function()
						if ChatCmds == true then
							Chat("Mimic Enabled " .. CustomName .. "!")
						end

						if Sounds == true then
							play(8655611378, true, true)
						end

						Follow(true)
						Noclip(true)
						mimic(true)
						Block = true
					end)
					Create(false, "Boxing!", function()
						Stop()
						Noclip(true)
						boxing(true)
					end)
					Create(false, "Wallet!", function()
						if LocalPlayer.Backpack:FindFirstChild("[Wallet]") then
							if Sounds == true then
								play(134732869, true)
							end

							LocalPlayer.Backpack:FindFirstChild("[Wallet]").Parent = LocalPlayer.Character
						end
					end)
					Create(false, "Unwallet!", function()
						getHumanoid(LocalPlayer):UnequipTools()
					end)
					Create(false, "Uncrew!", function()
						MainEvent:FireServer("LeaveCrew")
					end)
					Create(false, "Crew!", function()
						MainEvent:FireServer("JoinCrew", CrewID)
						MainScreenGui.Crew.CrewFrame:GetPropertyChangedSignal("Visible"):Wait()
						MainScreenGui.Crew.CrewFrame.Visible = false
					end)
					Create(false, ".Uncrew", function()
						MainEvent:FireServer("LeaveCrew")
					end)
					Create(false, ".Crew", function()
						MainEvent:FireServer("JoinCrew", CrewID)
						MainScreenGui.Crew.CrewFrame:GetPropertyChangedSignal("Visible"):Wait()
						MainScreenGui.Crew.CrewFrame.Visible = false
					end)
					Create(false, "Barrage!", function()
						Barrage()
					end)
					Create(false, "Ora!", function()
						Barrage()
					end)
					Create(false, "Muda!", function()
						Barrage()
					end)
					Create(false, "Hidden!", function()
						if Sounds == true then
							play(8655611378, true)
						end

						AttackMode = "Under"
					end)
					Create(false, "Default!", function()
						if Sounds == true then
							play(8655611378, true)
						end

						AttackMode = "Sky"
					end)
					Create(false, "Autoweight!", function()
						Stop()
						Buying(Find_Item("[HeavyWeights]"))
						Equip("[HeavyWeights]")
						Vanish(true)

						repeat
							task.wait()
							Equip("[HeavyWeights]")
							Hit()
						until follow == true
					end)
					Create(false, "Lettuce!", function()
						Stop()
						Noclip(true)

						repeat
							task.wait()
							getRoot(LocalPlayer).CFrame = Workspace.Ignored.Shop["[Lettuce] - $5"].Head.CFrame * CFrame.new(0, -8, 0)
							fireclickdetector(game:GetService("Workspace").Ignored.Shop["[Lettuce] - $5"].ClickDetector)

							if LocalPlayer.Backpack:FindFirstChild("[Lettuce]") then
								LocalPlayer.Backpack:FindFirstChild("[Lettuce]").Parent = LocalPlayer.Character
							elseif LocalPlayer.Character:FindFirstChild("[Lettuce]") then
								LocalPlayer.Character:FindFirstChild("[Lettuce]"):Activate()
							end
						until follow == true
					end)
					Create(false, "Automask!", function()
						Chat("Automask activated " .. CustomName .. "!")
						AutoMask = true
					end)
					Create(false, "Unautomask!", function()
						Chat("Automask deactivated " .. CustomName .. "!")
						AutoMask = false
					end)
					Create(false, "Dcash!", function()
						if Sounds == true then
							play(134732869, true)
						end

						MainEvent:FireServer("DropMoney", "15000")
					end)
					Create(false, ".Resolver", function()
						Resolver = true
					end)
					Create(false, ".Noresolver", function()
						Resolver = false
					end)
					Create(false, "Lowgfx!", function()
						LowGFX()

						if ChatCmds == true then
							Chat("Low graphics enabled!")
						end
					end)
					Create(false, "Bind!", function()
						if ChatCmds == true then
							Chat("AntiStomp enabled " .. CustomName .. "!")
						end

						AntiStomp = true
					end)
					Create(false, "Unbind!", function()
						if ChatCmds == true then
							Chat("AntiStomp disabled " .. CustomName .. "!")
						end

						AntiStomp = false
					end)
					Create(false, "pose1", function()
						pose1()

						if Sounds == true then
							play(8655611378, true)
						end
					end)
					Create(false, "pose2", function()
						pose2()

						if Sounds == true then
							play(8655611378, true)
						end
					end)
					Create(false, "pose3", function()
						pose3()

						if Sounds == true then
							play(8655611378, true)
						end
					end)
					Create(false, ".seat", function()
						LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
					end)
					Create(false, ".unsit", function()
						LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
					end)
					Create(false, ".bull", function()
						Stop()
						AntiStomp = false
						LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
						getRoot(LocalPlayer).CFrame = workspace.MAP.BullCarnival.VehicleSeat.CFrame
					end)
					Create(false, "Unjail!", function()
						Stop()
						Noclip(true)
						Buying(Find_Item("[Key]"))
						task.wait(0.1)
						getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame
						Follow(true)
						Equip("[Key]")
						task.wait(0.3)
						pcall(Hit)
					end)
					Create(false, "Light!", function()
						if Sounds == true then
							play(8655611378, true)
						end

						Attack = "Light"
					end)
					Create(false, "Heavy!", function()
						if Sounds == true then
							play(8655611378, true)
						end

						Attack = "Heavy"
					end)
					Create(false, ".lmg", function()
						GunMode = "LMG"
						Chat("Gun mode : " .. tostring(GunMode))
					end)
					Create(false, ".rifle", function()
						GunMode = "Rifle"
						Chat("Gun mode : " .. tostring(GunMode))
					end)
					Create(false, ".aug", function()
						GunMode = "Aug"
						Chat("Gun mode : " .. tostring(GunMode))
					end)
					Create(false, ".multi", function()
						GunMode = "Aug, Rifle"
						Chat("Gun mode : " .. tostring(GunMode))
					end)
					Create(false, "Hide!", function()
						Stop()
						Noclip(true)
						MaskHide()
						Follow(true)

						if Sounds == true then
							play(8655611378, true)
						end
					end)
					Create(false, "Sentry!", function()
						Sentry(true)
					end)
					Create(false, "Unsentry!", function()
						Sentry(false)
					end)
					Sentry = function(p150)
						if p150 then
							CreateConnection("Sentry", "Heartbeat", function()
								local t33 = {
									u58,
									LocalPlayer
								}

								for _, player in pairs(Players:GetPlayers()) do
									if table.find(t1, player.UserId) then
										table.insert(t33, player)
									elseif IsConnectionRunning("Sentry" .. player.Name) then
										DisconnectConnection("Sentry" .. player.Name)
									end
								end

								for _, v in pairs(t33) do
									if v and v.Character and not IsConnectionRunning("Sentry" .. v.Name) then
										CreateSingleConnection("Sentry" .. v.Name, v.Character.DescendantAdded:Connect(function(descendant)
											if tostring(descendant) == "BloodSplatter" then
												task.wait(0.1)

												local Value_ = v.Character.BodyEffects:FindFirstChild("LastDamager") and v.Character.BodyEffects.LastDamager.Value

												print(Value_.Name)

												if Value_ and Value_:IsDescendantOf(Workspace) then
													local playerFromCharacter = Players:GetPlayerFromCharacter(Value_)

													if not playerFromCharacter then
														return
													end

													u66 = playerFromCharacter

													if v == LocalPlayer and (playerFromCharacter == u58 or table.find(t1, playerFromCharacter.UserId)) then
														return
													end

													if playerFromCharacter ~= LocalPlayer then
														if playerFromCharacter ~= u58 and not table.find(t1, playerFromCharacter.UserId) then
															local u549 = false

															task.delay(5, function()
																u549 = true
															end)
															Stop()
															blocking(false)
															GunKnock(true)

															while true do
																task.wait()

																if u66 then
																	if KO(u66).Value or u549 then
																		break
																	end
																else
																	break
																end
															end

															Vanish()

															return
														end
													end

													return
												end
											end
										end))
									end
								end
							end)
						else
							DisconnectConnection("Sentry")
						end
					end
					WhitelistTarget = function(p151)
						local t34 = {}
						local t35 = {}

						for _, v in pairs(p151) do
							if table.find(t1, v.UserId) then
								table.insert(t35, v.Name)
							else
								table.insert(t1, v.UserId)
								table.insert(t34, v.Name)
							end
						end

						local t36 = {}

						if #t34 > 0 then
							table.insert(t36, "+ Added to whitelist: " .. table.concat(t34, ", "))
						end

						if #t35 > 0 then
							table.insert(t36, "Already whitelisted: " .. table.concat(t35, ", "))
						end

						if #t36 > 0 then
							Chat(table.concat(t36, " | "))
						end
					end
					UnwhitelistTarget = function(p152)
						local t37 = {}
						local t38 = {}

						for _, v in pairs(p152) do
							local v559 = table.find(t1, v.UserId)

							if v559 then
								table.remove(t1, v559)
								table.insert(t37, v.Name)
							else
								table.insert(t38, v.Name)
							end
						end

						local t39 = {}

						if #t37 > 0 then
							table.insert(t39, "- Removed to whitelist: " .. table.concat(t37, ", "))
						end

						if #t38 > 0 then
							table.insert(t39, "Not whitelisted: " .. table.concat(t38, ", "))
						end

						if #t39 > 0 then
							Chat(table.concat(t39, " | "))
						end
					end
					CreateTargetAbility(true, "Whitelist", function(p153)
						WhitelistTarget(p153)
					end)
					CreateTargetAbility(true, "Unwhitelist", function(p154)
						UnwhitelistTarget(p154)
					end)
					CreateTargetAbility(true, "wl", function(p155)
						WhitelistTarget(p155)
					end)
					CreateTargetAbility(true, "unwl", function(p156)
						UnwhitelistTarget(p156)
					end)
					CreateTeleport(false, "bank", -445, 39, -284)
					CreateTeleport(false, "roof", -328, 80, -298)
					CreateTeleport(false, "club", -264, -6, -379)
					CreateTeleport(false, "casino", -1001, 80, -230)
					CreateTeleport(false, "ufo", 69, 139, -688)
					CreateTeleport(false, "mil", 36, 50, -832)
					CreateTeleport(false, "school", -586, 68, 326)
					CreateTeleport(false, "shop1", -335.141, 23, -298)
					CreateTeleport(false, "shop2", 298, 49, -615)
					CreateTeleport(false, "rev", -638, 21, -126)
					CreateTeleport(false, "db", 25, 25, -834)
					CreateTeleport(false, "pool", 847, 51, -300)
					CreateTeleport(false, "armor", 408, 48, -43)
					CreateTeleport(false, "subway", 646, 47, -68)
					CreateTeleport(false, "subway1", -371, -21, 113)
					CreateTeleport(false, "sewer", 172, -41, 156)
					CreateTeleport(false, "wheel", 159, 157, -722)
					CreateTeleport(false, "safe1", 0, 15, 213)
					CreateTeleport(false, "safe2", -116, -58, 146)
					CreateTeleport(false, "safe3", -547, 173, -0)
					CreateTeleport(false, "safe4", -1100, 110, -90)
					CreateTeleport(false, "safe5", -160, 70, 220)
					CreateTeleport(false, "safe6", 0, 130, 0)
					CreateTeleport(false, "Basketball", -908, 21, -500)
					CreateTeleport(false, "boxing", -234, 22, -1119)
					CreateTeleport(false, "bull", -660, 23, -122)
					CreateThings(false, "say", function(...)
						local v561 = table.concat({ select(2, ...) }, " ")

						if v561 == "" then
							return
						end

						Chat(v561)
					end)
					Create(false, ".FogAura", function()
						if FogSpeed == nil or FogDistance == nil or FogOffsets == nil then
							BotReply("fog moves are disabled: FogSpeed / FogDistance / FogOffsets are missing from the decompiled script")

							return
						end
						Stop()
						Noclip(true)
						FogAura(true)
					end)
					Create(false, ".VFog", function()
						if FogSpeed == nil or FogDistance == nil or FogOffsets == nil then
							BotReply("fog moves are disabled: FogSpeed / FogDistance / FogOffsets are missing from the decompiled script")

							return
						end
						Stop()
						Noclip(true)
						VerticalFog(true)
					end)
					Create(false, ".Fog", function()
						if FogSpeed == nil or FogDistance == nil or FogOffsets == nil then
							BotReply("fog moves are disabled: FogSpeed / FogDistance / FogOffsets are missing from the decompiled script")

							return
						end
						Stop()
						Noclip(true)
						Fog(true)
					end)
					Create(false, ".Fog1", function()
						if FogSpeed == nil or FogDistance == nil or FogOffsets == nil then
							BotReply("fog moves are disabled: FogSpeed / FogDistance / FogOffsets are missing from the decompiled script")

							return
						end
						Stop()
						Noclip(true)
						Fog1(true)
					end)
					Create(false, ".FlatFog", function()
						if FogSpeed == nil or FogDistance == nil or FogOffsets == nil then
							BotReply("fog moves are disabled: FogSpeed / FogDistance / FogOffsets are missing from the decompiled script")

							return
						end
						Stop()
						Noclip(true)
						FlatFog(true)
					end)
					Create(false, ".Upfog", function()
						if FogSpeed == nil or FogDistance == nil or FogOffsets == nil then
							BotReply("fog moves are disabled: FogSpeed / FogDistance / FogOffsets are missing from the decompiled script")

							return
						end
						Stop()
						Noclip(true)
						UpFog(true)
					end)
					OwnerGodMode = function(p157, p158, p159)
						p157.CanCollide = false
						p157.AssemblyLinearVelocity = Vector3.zero
						p157.AssemblyAngularVelocity = Vector3.zero
						p157.Velocity = Vector3.zero
						p157.CFrame = p158.CFrame * (p159 or CFrame.new())
					end
					CreateTargetAbility(false, ".God", function()
						u66 = u66[1]
						Stop()
						u66.Character.BodyEffects["K.O"]:GetPropertyChangedSignal("Value"):Wait()

						if not u66.Character:FindFirstChild("GRABBING_CONSTRAINT") then
							task.wait(0.3)
							LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(u66.Character.UpperTorso.Position.X, u66.Character.UpperTorso.Position.Y, u66.Character.UpperTorso.Position.Z) * CFrame.new(0, 1, 0)
							task.wait(0.2)
							game:GetService("ReplicatedStorage"):WaitForChild("MainEvent"):FireServer("Grabbing", true)
						end
					end)
					Create(false, "Unblock!", function()
						Stop()
						blocking(false)
						AntiStomp = false
						Noclip(true)
						MainEvent:FireServer("LeaveCrew")

						repeat
							RunService.Stepped:Wait()
							MainEvent:FireServer("Block", true)
							getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(0, 0, -4.85)
						until KO(LocalPlayer).Value == true

						task.wait(0.1)
						Follow(true)

						repeat
							RunService.Stepped:Wait()
						until KO(LocalPlayer).Value == false

						Chat("Hand weld successfully removed.")
						task.wait(1)
						MainEvent:FireServer("JoinCrew", CrewID)
						task.wait(1)
						MainEvent:FireServer("JoinCrew", CrewID)
					end)
					Dweld = function()
						local Motor6D = LocalPlayer.Character.RightLowerArm:FindFirstChildWhichIsA("Motor6D")
						local Motor6D2 = LocalPlayer.Character.LeftLowerArm:FindFirstChildWhichIsA("Motor6D")

						if Motor6D and Motor6D2 then
							Motor6D:Destroy()
							Motor6D2:Destroy()
						end
					end
					LowerArm = function(p160)
						pcall(function()
							for _, descendant in pairs(LocalPlayer.Character:GetDescendants()) do
								if descendant:IsA("BasePart") or descendant:IsA("MeshPart") or descendant:IsA("Part") then
									descendant.CanCollide = false
								end
							end

							ZeroVelocity___(LocalPlayer.Character:FindFirstChild("LeftLowerArm"))
							ZeroVelocity___(LocalPlayer.Character:FindFirstChild("LeftLowerArm"))
							LocalPlayer.Character:FindFirstChild("RightLowerArm").CFrame = p160
							LocalPlayer.Character:FindFirstChild("LeftLowerArm").CFrame = p160
						end)
					end
					Fog1 = function(p161)
						if p161 then
							CreateConnection("Fog1", "Heartbeat", function()
								getHumanoid(LocalPlayer):ChangeState(16)

								local Humanoid = LocalPlayer.Character:WaitForChild("Humanoid")

								for _, v in ipairs(Humanoid:GetPlayingAnimationTracks()) do
									v:Stop()
								end

								local v569 = math.random(20, FogOffsets)

								LocalPlayer.Character.RightUpperArm.CFrame = CFrame.Angles(0, FogSpeed * math.pi * n1, 0) * CFrame.new(0, v569, -FogDistance)
								LocalPlayer.Character.RightLowerArm.CFrame = CFrame.Angles(0, FogSpeed * math.pi * n1, 0) * CFrame.new(0, v569, FogDistance)
								LocalPlayer.Character.UpperTorso.CFrame = CFrame.new(0, 0, 0)
								LocalPlayer.Character.LowerTorso.CFrame = CFrame.new(0, 0, 0)
								LocalPlayer.Character.LeftUpperArm.CFrame = CFrame.new(0, 0, 0)
								LocalPlayer.Character.LeftLowerArm.CFrame = CFrame.new(0, 0, 0)
								LocalPlayer.Character.LeftUpperLeg.CFrame = CFrame.new(0, 0, 0)
								LocalPlayer.Character.LeftLowerLeg.CFrame = CFrame.new(0, 0, 0)
								LocalPlayer.Character.RightUpperLeg.CFrame = CFrame.new(0, 0, 0)
								LocalPlayer.Character.RightLowerLeg.CFrame = CFrame.new(0, 0, 0)
							end)
						else
							DisconnectConnection("Fog1")
						end
					end
					Fog = function(p162)
						if p162 then
							CreateConnection("Fog", "Heartbeat", function()
								ZeroVelocity___(getRoot(LocalPlayer))
								Dweld()
								getHumanoid(LocalPlayer):ChangeState(16)

								local Humanoid = LocalPlayer.Character:WaitForChild("Humanoid")

								for _, v in ipairs(Humanoid:GetPlayingAnimationTracks()) do
									v:Stop()
								end

								if LocalPlayer.Character:FindFirstChild("Combat") then
									LocalPlayer.Character:FindFirstChild("Combat"):Activate()
								else
									LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
								end

								local v573 = math.random(20, FogOffsets)

								getRoot(LocalPlayer).CFrame = CFrame.Angles(0, FogSpeed * math.pi * n1, 0) * CFrame.new(0, v573, FogDistance)
								LowerArm(CFrame.Angles(0, FogSpeed * math.pi * n1, 0) * CFrame.new(0, v573, -FogDistance))
							end)
						else
							DisconnectConnection("Fog")
						end
					end
					FogAura = function(p163)
						if p163 then
							CreateConnection("FogAura", "Heartbeat", function()
								ZeroVelocity___(getRoot(LocalPlayer))
								Dweld()
								getHumanoid(LocalPlayer):ChangeState(16)

								local Humanoid = LocalPlayer.Character:WaitForChild("Humanoid")

								for _, v in ipairs(Humanoid:GetPlayingAnimationTracks()) do
									v:Stop()
								end

								if LocalPlayer.Character:FindFirstChild("Combat") then
									LocalPlayer.Character:FindFirstChild("Combat"):Activate()
								else
									LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
								end

								math.random(20, FogOffsets)
								RanX = math.random(-25, 25)
								RanZ = math.random(-25, 25)
								getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(RanX, -1200, RanZ)
								LowerArm(getRoot(u58).CFrame * CFrame.new(RanX, 1200, RanZ))
							end)
						else
							DisconnectConnection("FogAura")
						end
					end
					VerticalFog = function(p164)
						if p164 then
							CreateConnection("VerticalFog", "Heartbeat", function()
								ZeroVelocity___(getRoot(LocalPlayer))
								Dweld()
								getHumanoid(LocalPlayer):ChangeState(16)

								local Humanoid = LocalPlayer.Character:WaitForChild("Humanoid")

								for _, v in ipairs(Humanoid:GetPlayingAnimationTracks()) do
									v:Stop()
								end

								local LowerArm_, CFrame_, cFrame

								if LocalPlayer.Character:FindFirstChild("Combat") then
									LocalPlayer.Character:FindFirstChild("Combat"):Activate()
									math.random(20, FogOffsets)
									spawn(function()
										verticalPos = 100000
										wait()
										verticalPos = -100000
									end)
									getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(verticalPos, -12000, 0)
									LowerArm_ = LowerArm
									CFrame_ = getRoot(u58).CFrame
									cFrame = CFrame.new(verticalPos, 12000, 0)
								else
									LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
									math.random(20, FogOffsets)
									spawn(function()
										verticalPos = 100000
										wait()
										verticalPos = -100000
									end)
									getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(verticalPos, -12000, 0)
									LowerArm_ = LowerArm
									CFrame_ = getRoot(u58).CFrame
									cFrame = CFrame.new(verticalPos, 12000, 0)
								end

								LowerArm_(CFrame_ * cFrame)
							end)
						else
							DisconnectConnection("VerticalFog")
						end
					end
					UpFog = function(p165)
						if p165 then
							CreateConnection("UpFog", "Heartbeat", function()
								ZeroVelocity___(getRoot(LocalPlayer))
								Dweld()
								getHumanoid(LocalPlayer):ChangeState(16)

								local Humanoid = LocalPlayer.Character:WaitForChild("Humanoid")

								for _, v in ipairs(Humanoid:GetPlayingAnimationTracks()) do
									v:Stop()
								end

								if LocalPlayer.Character:FindFirstChild("Combat") then
									LocalPlayer.Character:FindFirstChild("Combat"):Activate()
								else
									LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
								end

								local v586 = math.random(45, 58)

								getRoot(LocalPlayer).CFrame = CFrame.Angles(0, FogSpeed * math.pi * n1, 0) * CFrame.new(0, v586, FogDistance)
								LowerArm(CFrame.Angles(0, FogSpeed * math.pi * n1, 0) * CFrame.new(0, v586, -FogDistance))
							end)
						else
							DisconnectConnection("UpFog")
						end
					end
					FlatFog = function(p166)
						if p166 then
							CreateConnection("FlatFog", "Heartbeat", function()
								ZeroVelocity___(getRoot(LocalPlayer))
								Dweld()
								getHumanoid(LocalPlayer):ChangeState(16)

								local Humanoid = LocalPlayer.Character:WaitForChild("Humanoid")

								for _, v in ipairs(Humanoid:GetPlayingAnimationTracks()) do
									v:Stop()
								end

								if LocalPlayer.Character:FindFirstChild("Combat") then
									LocalPlayer.Character:FindFirstChild("Combat"):Activate()
								else
									LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
								end

								getRoot(LocalPlayer).CFrame = CFrame.Angles(0, FogSpeed * math.pi * n1, 0) * CFrame.new(0, FogOffsets, FogDistance)
								LowerArm(CFrame.Angles(0, FogSpeed * math.pi * n1, 0) * CFrame.new(0, FogOffsets, -FogDistance))
							end)
						else
							DisconnectConnection("FlatFog")
						end
					end
					Wld = function()
						local Motor6D = Instance.new("Motor6D")

						Motor6D.Name = "RightElbow"
						Motor6D.Parent = game:GetService("Players").LocalPlayer.Character.RightLowerArm
						Motor6D.C0 = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
						Motor6D.C1 = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
						Motor6D.Part0 = game:GetService("Players").LocalPlayer.Character.RightUpperArm
						Motor6D.Part1 = game:GetService("Players").LocalPlayer.Character.RightLowerArm

						local Motor6D2 = Instance.new("Motor6D")

						Motor6D2.Name = "LeftElbow"
						Motor6D2.Parent = game:GetService("Players").LocalPlayer.Character.LeftLowerArm
						Motor6D2.C0 = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
						Motor6D2.C1 = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
						Motor6D2.Part0 = game:GetService("Players").LocalPlayer.Character.LeftUpperArm
						Motor6D2.Part1 = game:GetService("Players").LocalPlayer.Character.LeftLowerArm
					end
					Create(false, "/restore", function()
						Wld()
						GrabbedCharacter = LocalPlayer.Character.BodyEffects.Grabbed.Value

						local GRABBING_CONSTRAINT = GrabbedCharacter:WaitForChild("GRABBING_CONSTRAINT")

						if not GRABBING_CONSTRAINT then
							return
						end

						RopeGrab = GRABBING_CONSTRAINT:FindFirstChildOfClass("RopeConstraint")
						RopeGrab.Length = math.huge
					end)
					Create(false, "/destroy", function()
						Dweld()
						task.wait()
						LowerArm(CFrame.new(0, -1200, 0))
					end)
					CreateTargetAbility(false, "trail", function()
						Stop()
						u66 = u66[1]
						blocking(false)
						AntiStomp = false
						Noclip(true)
						game.ReplicatedStorage.MainEvent:FireServer("LeaveCrew")

						repeat
							RunService.Stepped:Wait()
							MainEvent:FireServer("Block", true)
							getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(0, 0, -4.85)
						until KO(LocalPlayer).Value == true

						repeat
							RunService.Stepped:Wait()
						until KO(LocalPlayer).Value == false

						Wld()

						if LocalPlayer.Backpack:FindFirstChild("Combat") then
							LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
						end

						wait()

						repeat
							RunService.Stepped:Wait()

							if KO(u66).Value == false then
								game.ReplicatedStorage.MainEvent:FireServer("ChargeButton")
								getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(0, 0, 3)
							end
						until KO(u66).Value == true

						Noclip(false)
						LocalPlayer.Character:WaitForChild("Humanoid"):ChangeState(8)
						getRoot(LocalPlayer).CFrame = getRoot(u66).CFrame * CFrame.new(0, 500, 0)

						while true do
							wait()

							if Attacking(LocalPlayer).Value == false then
								break
							elseif follow == true then
								break
							end
						end

						getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 4, 0)
						wait(0.5)
						game.ReplicatedStorage.MainEvent:FireServer("Grabbing", true)
						wait(0.2)
						u66.Character.RightUpperArm.Position = Vector3.new(0, -1200, 0)
						u66.Character.LeftUpperArm.Position = Vector3.new(0, -1200, 0)
						u66.Character.RightUpperLeg.Position = Vector3.new(0, -1200, 0)
						u66.Character.LeftUpperLeg.Position = Vector3.new(0, -1200, 0)
						wait(1.4)
						game.ReplicatedStorage.MainEvent:FireServer("Grabbing")
						wait(1)
						getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 0, 3)
						getHumanoid(LocalPlayer).Sit = true

						if LocalPlayer.Backpack:FindFirstChild("Combat") then
							LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
						end

						wait(0.1)
						getRoot(LocalPlayer).Anchored = true
						game.ReplicatedStorage.MainEvent:FireServer("ChargeButton")
						wait(3)
						getRoot(LocalPlayer).Anchored = false
						getRoot(LocalPlayer).CFrame = CFrame.new(-547, 173, -0)
						getHumanoid(LocalPlayer).Sit = false
					end)
					CreateTargetAbility(false, "ch", function()
						u66 = u66[1]
						Stop()
						Wld()
						MainEvent:FireServer("JoinCrew", CrewID)

						if LocalPlayer.Backpack:FindFirstChild("Combat") then
							LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
						end

						task.wait()

						if KO(u66).Value == false then
							MainEvent:FireServer("ChargeButton")
							getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 0, 3)
							task.wait(0.1)
							getRoot(LocalPlayer).Anchored = true
						else
							getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 0, 3)
							getHumanoid(LocalPlayer).Sit = true
							wait(0.1)
							getRoot(LocalPlayer).Anchored = true
							MainEvent:FireServer("ChargeButton")
						end

						wait(3)
						getRoot(LocalPlayer).Anchored = false
						getRoot(LocalPlayer).CFrame = CFrame.new(-547, 173, -0)
						getHumanoid(LocalPlayer).Sit = false
					end)
					CreateTargetAbility(false, "bag", function()
						u66 = u66[1]
						Stop()
						getHumanoid(LocalPlayer):UnequipTools()
						Buying(Find_Item("[BrownBag]"))
						getRoot(LocalPlayer).CFrame = P_4.CFrame * CFrame.new(0, 5, 0)
						Equip("[BrownBag]")
						task.wait(0.1)
						pcall(Hit)
						task.wait(0.7)
						Noclip(true)
						Bagging = true

						while true do
							RunService.Heartbeat:Wait()

							if KO(u66).Value == false then
								if not u66.Character:FindFirstChild("Christmas_Sock") then
									getRoot(LocalPlayer).CFrame = CFrame.new(getRoot(u66).Position.X + getRoot(u66).Velocity.X * u83, getRoot(u66).Position.Y + getRoot(u66).Velocity.Y * 0, getRoot(u66).Position.Z + getRoot(u66).Velocity.Z * u83) * CFrame.new(0, -6.8, 0) * CFrame.Angles(1.5707963267948966, 0, 0)
									pcall(Hit)
								end
							end

							if not u66.Character:FindFirstChild("Christmas_Sock") then
								if LocalPlayer.Character:FindFirstChild("[BrownBag]") and Bagging ~= false then
									continue
								end
							end

							break
						end

						getRoot(LocalPlayer).CFrame = getRoot(u66).CFrame * CFrame.new(0, 100, 0)
						task.wait(1)
						Summon()
					end)
					GetPlayersInRange = function()
						local t40 = {}
						local players, v595, v596 = Players:GetPlayers()
						local v597 = geniter(players, v595, v596)

						for _, v in players, v595, v596 do
							if v.Character then
								if v.Character:FindFirstChild("HumanoidRootPart") and v ~= u58.Name and v ~= LocalPlayer.Name and not table.find(t1, v.Name) and not table.find(t2, v.Name) then
									if v.Character:FindFirstChild("BodyEffects") then
										local exitTo

										repeat
											if v.Character:FindFirstChild("BodyEffects"):FindFirstChild("Defense") then
												if v.Character:FindFirstChild("BodyEffects"):FindFirstChild("BreakingParts") and v ~= u58 and v ~= LocalPlayer and v:FindFirstChild("DataFolder") then
													if v:FindFirstChild("DataFolder"):FindFirstChild("Information") and not KO(v).Value then
														if not v.Character:FindFirstChild("GRABBING_CONSTRAINT") and (v.Character.HumanoidRootPart.Position - u58.Character.HumanoidRootPart.Position).magnitude < AuraRange then
															table.insert(t40, v)
														end
													end
												end
											end

											exitTo = nil

											while true do
												local v601 = table.pack(v597())

												if not v601[1] then
													break
												end

												v = v601[3]

												if v.Character then
													if v.Character:FindFirstChild("HumanoidRootPart") and v ~= u58.Name and v ~= LocalPlayer.Name and not table.find(t1, v.Name) and not table.find(t2, v.Name) then
														if v.Character:FindFirstChild("BodyEffects") then
															exitTo = 1

															break
														end
													end
												end
											end
										until exitTo ~= 1

										return t40
									end
								end
							end
						end

						return t40
					end
					Aura = function(p167)
						if p167 then
							CreateConnection("Aura", "Stepped", function()
								for _, v in GetPlayersInRange() do
									if v then
										if v.Character:FindFirstChild("Head") then
											if not v.Character:FindFirstChild("Head"):FindFirstChild("BloodParticle") then
												u65 = v
												task.spawn(function()
													RunService.Stepped:Wait()

													if KO(v).Value then
														Strafe(false)
														Follow(true)
													else
														Strafe(true)
														Follow(false)
													end
												end)

												if IsConnectionRunning("Aura" .. v.Name) then
													DisconnectConnection("Aura" .. v.Name)
												end

												CreateSingleConnection("Aura" .. v.Name, v.Character.DescendantAdded:Connect(function(descendant)
													if tostring(descendant) == "BloodParticle" then
														task.wait(0.01)
														descendant:Destroy()
													end
												end))
											end
										end
									end
								end
							end)
						else
							DisconnectConnection("Aura")
						end
					end
					Create(false, ".Aura", function()
						Stop()
						Aura(true)
						Follow(true)
					end)
					Create(false, "Attack!", function()
						if LocalPlayer:WaitForChild("DataFolder").Information.Crew.Value == u58:WaitForChild("DataFolder").Information.Crew.Value or LocalPlayer:WaitForChild("DataFolder").Information.Crew.Value == nil then
							u42 = true
						elseif u42 then
							u42 = false
							Chat("Warning: stand or owner is not in same crew this cmd will bug if you want to do the cmd say the cmd again.")

							return
						end

						Stop()
						u42 = true

						if Sounds == true then
							play(8655611378, true)
						end

						Noclip(true)
						killnear = true
					end)
					Create(false, "Unattack!", function()
						Stop()

						if Sounds == true then
							play(8655611378, true)
						end

						Noclip(true)
						Follow(true)
					end)
					Create(false, "Stab!", function()
						if LocalPlayer:WaitForChild("DataFolder").Information.Crew.Value == u58:WaitForChild("DataFolder").Information.Crew.Value or LocalPlayer:WaitForChild("DataFolder").Information.Crew.Value == nil then
							u42 = true
						elseif u42 then
							u42 = false
							Chat("Warning: stand or owner is not in same crew this cmd will bug if you want to do the cmd say the cmd again.")

							return
						end

						Stop()
						u42 = true
						Buying(Find_Item("[Knife]"))

						if Sounds == true then
							play(8655611378, true)
						end

						Noclip(true)
						knifenear = true
					end)
					Create(false, "Unstab!", function()
						Stop()

						if Sounds == true then
							play(8655611378, true)
						end

						Noclip(true)
						Follow(true)
					end)
					Create(false, "Gkill!", function()
						if LocalPlayer:WaitForChild("DataFolder").Information.Crew.Value == u58:WaitForChild("DataFolder").Information.Crew.Value or LocalPlayer:WaitForChild("DataFolder").Information.Crew.Value == nil then
							u42 = true
						elseif u42 then
							u42 = false
							Chat("Warning: stand or owner is not in same crew this cmd will bug if you want to do the cmd say the cmd again.")

							return
						end

						Stop()
						Chat("gunkill enabled.")
						u42 = true
						Noclip(true)
						gunnear = true
					end)
					Create(false, ".stompn", function()
						if LocalPlayer:WaitForChild("DataFolder").Information.Crew.Value == u58:WaitForChild("DataFolder").Information.Crew.Value or LocalPlayer:WaitForChild("DataFolder").Information.Crew.Value == nil then
							u42 = true
						elseif u42 then
							u42 = false
							Chat("Warning: stand or owner is not in same crew this cmd will bug if you want to do the cmd say the cmd again.")

							return
						end

						u42 = true

						if Sounds == true then
							play(8655611378, true)
						end

						Noclip(true)
						stompnear = true
					end)
					CreateTargetAbility(false, "View", function()
					end)
					CreateTargetAbility(false, "blow", function()
						KnockAndStuff()

						if connection then
							connection:Disconnect()
						end

						connection = Workspace.Players.DescendantAdded:Connect(function(descendant)
							if descendant:IsA("Weld") then
								if descendant.Name == "GRABBING_CONSTRAINT" then
									repeat
										task.wait()
									until descendant.Part0 ~= nil

									repeat
										task.wait()
									until descendant:FindFirstChildOfClass("RopeConstraint")

									local u604
									local u605
									local u606
									local u607

									spawn(function()
										if descendant.Part0:IsDescendantOf(LocalPlayer.Character) then
											descendant:FindFirstChildOfClass("RopeConstraint").Length = 9e9

											local v608, v609, v610, v611 = Align(descendant.Parent.UpperTorso, getRoot(u58), Vector3.new(0, 0, 10), Vector3.new(90, 545, 0))

											u604 = v608
											u605 = v609
											u606 = v610
											u607 = v611
											spawn(function()
												repeat
													task.wait()
													u605.Position = Vector3.new(0, -1.2, -3.3 + 1 * math.sin(tick() * 60 / 8))
													ZeroVelocity(u66.Character)
													FCollide(u66.Character)
												until not LocalPlayer.Character.BodyEffects.Grabbed.Value
											end)
										end
									end)
									RunService.heartbeat:wait()

									local v612 = getRoot(LocalPlayer)
									local getRoot_ = getRoot
									local v614 = u58

									while true do
										v612.CFrame = getRoot_(v614).CFrame * CFrame.new(0, -15, 0)
										Noclip(true)

										if not LocalPlayer.Character.BodyEffects.Grabbed.Value then
											break
										end

										RunService.heartbeat:wait()
										v612 = getRoot(LocalPlayer)
										getRoot_ = getRoot
										v614 = u58
									end

									u604:Destroy()
									u605:Destroy()
									u606:Destroy()
									u607:Destroy()
									getRoot(LocalPlayer).CFrame = CFrame.new(0, 15, 213)
									Workspace.Camera.CameraSubject = getHumanoid(LocalPlayer)

									if connection then
										connection:Disconnect()
									end
								end
							end
						end)
						getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 4, 0)
						task.wait(0.3)
						MainEvent:FireServer("Grabbing", true)
					end)
					CreateTargetAbility(false, "Doggy", function()
						KnockAndStuff()

						if connection then
							connection:Disconnect()
						end

						connection = Workspace.Players.DescendantAdded:Connect(function(descendant)
							if descendant:IsA("Weld") and descendant.Name == "GRABBING_CONSTRAINT" then
								repeat
									task.wait()
								until descendant.Part0 ~= nil

								repeat
									task.wait()
								until descendant:FindFirstChildOfClass("RopeConstraint")

								local u615
								local u616
								local u617
								local u618

								spawn(function()
									if descendant.Part0:IsDescendantOf(LocalPlayer.Character) then
										descendant:FindFirstChildOfClass("RopeConstraint").Length = 9e9

										local v619, v620, v621, v622 = Align(descendant.Parent.UpperTorso, getRoot(u58), Vector3.new(0, 0, -2), Vector3.new(45, 0, 0))

										u615 = v619
										u616 = v620
										u617 = v621
										u618 = v622
										spawn(function()
											repeat
												task.wait()
												task.wait()
												u616.Position = Vector3.new(0, -0.5, -3.8 + 1 * math.sin(tick() * 60 / 8))
												ZeroVelocity(u66.Character)
												FCollide(u66.Character)
											until not LocalPlayer.Character.BodyEffects.Grabbed.Value
										end)
									end
								end)
								RunService.heartbeat:wait()

								local v623 = getRoot(LocalPlayer)
								local CFrame_ = getRoot(u58).CFrame
								local cFrame = CFrame.new(0, -15, 0)

								while true do
									v623.CFrame = CFrame_ * cFrame
									Noclip(true)

									if not LocalPlayer.Character.BodyEffects.Grabbed.Value then
										break
									end

									RunService.heartbeat:wait()
									v623 = getRoot(LocalPlayer)
									CFrame_ = getRoot(u58).CFrame
									cFrame = CFrame.new(0, -15, 0)
								end

								u615:Destroy()
								u616:Destroy()
								u617:Destroy()
								u618:Destroy()
								getRoot(LocalPlayer).CFrame = CFrame.new(0, 15, 213)

								if connection then
									connection:Disconnect()
								end
							end
						end)
						getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 4, 0)
						task.wait(0.3)
						MainEvent:FireServer("Grabbing", true)
					end)
					CreateTargetAbility(false, "rk", function()
						KnockAndStuff()
						GrabbingTARGET()
						task.wait(0.2)
						u66.Character.RightUpperLeg.Position = Vector3.new(0, -1200, 0)
						task.wait(0.5)
						MainEvent:FireServer("Grabbing")
						task.wait(0.1)
						Vanishing()
					end)
					CreateTargetAbility(false, "break", function()
						KnockAndStuff()
						GrabbingTARGET()
						task.wait(0.2)
						u66.Character.LowerTorso.Position = Vector3.new(0, -1200, 0)
						task.wait(0.5)
						MainEvent:FireServer("Grabbing")
						task.wait(0.1)
						Vanishing()
					end)
					CreateTargetAbility(false, "rk1", function()
						KnockAndStuff()
						GrabbingTARGET()
						task.wait(0.2)
						u66.Character.RightUpperLeg.Position = Vector3.new(0, -1200, 0)
						u66.Character.LeftUpperLeg.Position = Vector3.new(0, -1200, 0)
						task.wait(0.5)
						MainEvent:FireServer("Grabbing")
						task.wait(0.1)
						Vanishing()
					end)
					CreateTargetAbility(false, "rm", function()
						KnockAndStuff()
						GrabbingTARGET()
						task.wait(0.2)
						u66.Character.RightUpperArm.Position = Vector3.new(0, -1200, 0)
						u66.Character.LeftUpperArm.Position = Vector3.new(0, -1200, 0)
						u66.Character.RightUpperLeg.Position = Vector3.new(0, -1200, 0)
						u66.Character.LeftUpperLeg.Position = Vector3.new(0, -1200, 0)
						task.wait(0.5)
						MainEvent:FireServer("Grabbing")
						task.wait(0.1)
						Vanishing()
					end)
					CreateTargetAbility(false, "Bring", function()
						Bring(u66)
					end)
					CreateTargetAbility(false, "b", function()
						Bring(u66)
					end)
					CreateTargetAbility(false, "sit", function()
						u66 = u66[1]
						Stop()
						Ride()

						while true do
							task.wait()
							Cart(CFrame.new(getRoot(u66).Position + Vector3.new(0, 0, 0) + getHumanoid(u66).MoveDirection * 0.9 * getHumanoid(u66).WalkSpeed))

							if workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].Seat:FindFirstChild("SeatWeld") or getHumanoid(u66).Sit == true or KO(u66).Value == true then
								break
							elseif Workspace.Vehicles:FindFirstChild(u66.Name) or follow == true then
								break
							end
						end

						while true do
							task.wait()
							Cart(getRoot(u58).CFrame * CFrame.new(0, 0, -10))

							if workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].Seat:FindFirstChild("SeatWeld") then
								if follow == true then
									break
								end
							else
								break
							end
						end

						DropCart()
						Vanish(true)
					end)
					CreateTargetAbility(false, "Smite", function()
						u66 = u66[1]
						Stop()
						Noclip(true)
						SMITE(true)
					end)
					CreateTargetAbility(false, "Knock", function()
						Stop()
						u66 = u66[1]
						EquipAttack()
						Noclip(true)
						Knocked(true)
					end)
					CreateTargetAbility(false, "K", function()
						Stop()
						u66 = u66[1]
						EquipAttack()
						Noclip(true)
						Knocked(true)
					end)
					CreateTargetAbility(false, "Stomp", function()
						Stop()
						u66 = u66[1]
						EquipAttack()
						Noclip(true)
						StompTarget(true)
					end)
					CreateTargetAbility(false, "St", function()
						Stop()
						u66 = u66[1]
						EquipAttack()
						Noclip(true)
						StompTarget(true)
					end)
					CreateTargetAbility(false, "taser", function()
						Stop()
						u66 = u66[1]
						Buying(Find_Item("[Taser]"))
						Noclip(true)
						TaserAutokill(true)
					end)
					CreateTargetAbility(false, "Autokill", function()
						Stop()
						u66 = u66[1]
						EquipAttack()
						Noclip(true)
						Kills(true)
					end)
					CreateTargetAbility(false, "Akill", function()
						Stop()
						u66 = u66[1]
						EquipAttack()
						Noclip(true)
						Kills(true)
					end)
					CreateTargetAbility(false, "Gknock", function()
						Stop()
						blocking(false)
						Noclip(true)
						GunKnock(true)
					end)
					CreateTargetAbility(false, "GK", function()
						Stop()
						blocking(false)
						Noclip(true)
						GunKnock(true)
						Strafe(true)
					end)
					CreateTargetAbility(false, "Gauto", function()
						Stop()
						blocking(false)
						Noclip(true)
						GunAutokill(true)
					end)
					CreateTargetAbility(false, "Gstomp", function()
						Stop()
						blocking(false)
						Noclip(true)
						GunStomp(true)
					end)
					CreateTargetAbility(false, "Gs", function()
						Stop()
						blocking(false)
						Noclip(true)
						GunStomp(true)
					end)
					CreateTargetAbility(false, "Gbring", function()
						GunKnock(true)
						task.wait(0.1)
						Gbring(u65)
					end)
					CreateTargetAbility(false, "Arrest", function()
						if LocalPlayer.DataFolder:FindFirstChild("Officer").Value ~= 1 then
							Chat("I am not officer" .. CustomName .. ".")
						elseif tonumber(u66.DataFolder.Information.Wanted.Value) >= 50 then
							Stop()
							u66 = u66[1]
							EquipAttack()
							Noclip(true)
							Arrest(true)
						else
							Chat("Target must have over 50 bounty.")
						end
					end)
					CreateTargetAbility(false, "KAnnoy", function()
						Stop()
						u66 = u66[1]
						Noclip(true)
						Buying(Find_Item("[Knife]"))
						KnifeAnnoy(true)
					end)
					CreateTargetAbility(false, "Annoy", function()
						Stop()
						u66 = u66[1]
						Noclip(true)
						Annoy(true)
					end)
					CreateTargetAbility(false, "Frame", function()
						u66 = u66[1]
						Noclip(true)
						Frame(true)
					end)
					Create(false, ".Unframe", function(p168)
						u71 = p168
						Noclip(false)
						Frame(false)
					end)
					SMITE = function(p169)
						if p169 then
							CreateConnection("SMITE", "Heartbeat", function()
								if u66.Character:FindFirstChild("Head") then
									getRoot(LocalPlayer).AssemblyLinearVelocity = Vector3.zero
									getRoot(LocalPlayer).AssemblyAngularVelocity = Vector3.zero
									u62 = true
									getRoot(LocalPlayer).CFrame = CFrame.new(getRoot(u66).Position + Vector3.new(0, 0, 0) + getHumanoid(u66).MoveDirection * 0.8 * getHumanoid(u66).WalkSpeed)

									local Velocity = getRoot(LocalPlayer).Velocity

									getRoot(LocalPlayer).Velocity = Vector3.new(0, -999999999, 0)
									RunService.Stepped:Wait()
									getRoot(LocalPlayer).Velocity = Velocity
								else
									Void()
								end
							end)
						else
							DisconnectConnection("SMITE")
						end
					end
					Knocked = function(p170)
						if p170 then
							CreateConnection("Knocked", "Heartbeat", function()
								if KO(u66).Value == false then
									u62 = true
									Noclip(true)
									AttackingMethod()
								elseif Attacking(LocalPlayer).Value == true then
									Void()
								else
									Vanishing()
								end
							end)
						else
							DisconnectConnection("Knocked")
						end
					end
					StompTarget = function(p171)
						if p171 then
							CreateConnection("StompTarget", "Heartbeat", function()
								if KO(u66).Value == false then
									u62 = true
									Noclip(true)
									AttackingMethod()
								elseif v63 ~= false then
									Vanishing()
								elseif Attacking(LocalPlayer).Value == true then
									getRoot(LocalPlayer).CFrame = getRoot(u66).CFrame * CFrame.new(0, 100, 0)
								else
									getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 3.2, 0)
									MainEvent:FireServer("Stomp")
									Noclip(true)

									if Dead(u66).Value == true and Attacking(LocalPlayer).Value == false then
										Vanishing()
									end
								end
							end)
						else
							DisconnectConnection("StompTarget")
						end
					end
					Kills = function(p172)
						if p172 then
							CreateConnection("Kills", "Heartbeat", function()
								if KO(u66).Value == false then
									u62 = true
									Noclip(true)
									AttackingMethod()
								elseif v63 ~= false then
									getRoot(LocalPlayer).CFrame = CFrame.new(0, -495, 0)
								elseif Attacking(LocalPlayer).Value == true then
									getRoot(LocalPlayer).CFrame = getRoot(u66).CFrame * CFrame.new(0, 100, 0)
								else
									getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 3.2, 0)
									MainEvent:FireServer("Stomp")

									if Dead(u66).Value == true then
										Void()

										if attackMode == "Combat" then
											task.wait(2.7)
											pcall(Hit)
										end
									end
								end
							end)
						else
							DisconnectConnection("Kills")
						end
					end
					Arrest = function(p173)
						if p173 then
							CreateConnection("Arrest", "Heartbeat", function()
								if KO(u66).Value == false then
									u62 = true
									Noclip(true)
									AttackingMethod()
								elseif v63 ~= false then
									Vanishing()
								elseif Attacking(LocalPlayer).Value == true then
									getRoot(LocalPlayer).CFrame = getRoot(u66).CFrame * CFrame.new(0, 100, 0)
								else
									getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 3.2, 0)

									if LocalPlayer.Backpack:FindFirstChild("Cuff") then
										LocalPlayer.Backpack:FindFirstChild("Cuff").Parent = LocalPlayer.Character
									end

									LocalPlayer.Character:FindFirstChild("Cuff"):Activate()
									task.wait(0.7)
									Vanishing()
								end
							end)
						else
							DisconnectConnection("Arrest")
						end
					end
					Frame = function(p174)
						if p174 then
							CreateConnection("Frame", "Heartbeat", function()
								u71 = u66
							end)
						else
							DisconnectConnection("Frame")
						end
					end
					Annoy = function(p175)
						if p175 then
							CreateConnection("Annoy", "Heartbeat", function()
								if KO(u66).Value == false then
									StopHoverAnim = true
									Noclip(true)
									AnimPlayReturn(3541114300, 1, 0, 0, "Action4")
									AnimPlay({
										Id = 13850634687,
										StopCurrent = true
									})

									if LocalPlayer.Character:FindFirstChild("Combat") then
										LocalPlayer.Character:FindFirstChild("Combat"):Activate()
										LocalPlayer.Character:FindFirstChild("Combat"):Deactivate()
									else
										LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
									end

									TargetMelee(u66)
								else
									AnimPlayReturn(3541114300, 1, 0, 0, "Action4")
									AnimPlay({
										Id = 13850634687,
										StopCurrent = true
									})
									getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, -4.5, 0) * CFrame.Angles(1.5707963267948966, 0, 0)

									if LocalPlayer.Character:FindFirstChild("Combat") then
										LocalPlayer.Character:FindFirstChild("Combat"):Activate()
										LocalPlayer.Character:FindFirstChild("Combat"):Deactivate()
									else
										LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
									end
								end
							end)
						else
							DisconnectConnection("Annoy")
						end
					end
					KnifeAnnoy = function(p176)
						if p176 then
							CreateConnection("KnifeAnnoy", "Heartbeat", function()
								if KO(u66).Value == false then
									StopHoverAnim = true
									Noclip(true)
									Equip("[Knife]")
									pcall(Hit)
									TargetMelee1(u66)
								else
									getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, -4.5, 0) * CFrame.Angles(1.5707963267948966, 0, 0)

									if LocalPlayer.Character:FindFirstChild("[Knife]") then
										LocalPlayer.Character:FindFirstChild("[Knife]"):Activate()
										LocalPlayer.Character:FindFirstChild("[Knife]"):Deactivate()
									else
										LocalPlayer.Backpack:FindFirstChild("[Knife]").Parent = LocalPlayer.Character
									end
								end
							end)
						else
							DisconnectConnection("KnifeAnnoy")
						end
					end
					GunKnock = function(p177)
						if p177 then
							CreateConnection("GunKnock", "Heartbeat", function()
								MultiCheck()

								if KO(u65).Value == false then
									Strafe(true)
								else
									table.remove(u66, n3)

									if n3 > #u66 then
										n3 = 1
									end

									if #u66 == 0 then
										GunKnock(false)
										Strafe(false)

										for i = 1, 10 do
											Vanish(true)
											task.wait()
										end
									end
								end
							end)
						else
							DisconnectConnection("GunKnock")
						end
					end
					GunStomp = function(p178)
						if p178 then
							CreateConnection("GunStomp", "Heartbeat", function()
								MultiCheck()

								if KO(u65).Value == false then
									Strafe(true)
								elseif v63 ~= false then
									Vanishing()
								elseif LocalPlayer.Character.BodyEffects:FindFirstChild("Reload").Value == false then
									Strafe(false)
									StompOffset(u65)
									MainEvent:FireServer("Stomp")

									if Dead(u65).Value == true then
										table.remove(u66, n3)

										if n3 > #u66 then
											n3 = 1
										end

										if #u66 == 0 then
											Strafe(false)
											Stop()

											for i = 1, 10 do
												Vanish(true)
												task.wait()
											end
										end
									end
								else
									Void()
								end
							end)
						else
							DisconnectConnection("GunStomp")
						end
					end
					GunAutokill = function(p179)
						if p179 then
							CreateConnection("GunAutokill", "Heartbeat", function()
								MultiCheck()

								if #u66 > 1 then
									local ok = not (not not u65 and not not u65.Character and not (not not Dead(u65) and Dead(u65).Value))

									if not ok then
										ok = not not u65.Character:FindFirstChild("GRABBING_CONSTRAINT")
									end

									if ok then
										n3 += 1

										if n3 > #u66 then
											n3 = 1
										end

										now = tick()
									end
								end

								if KO(u65).Value == false then
									Strafe(true)
								elseif getTorso(u65) then
									if v63 == false then
										Noclip(true)
										Strafe(false)

										if Dead(u65).Value == true then
											Void()
										elseif LocalPlayer.Character.BodyEffects:FindFirstChild("Reload").Value == false then
											MainEvent:FireServer("Stomp")
											StompOffset(u65)
										else
											Void()
										end
									else
										Noclip(true)
										Strafe(false)
									end
								else
									Void()
								end
							end)
						else
							DisconnectConnection("GunAutokill")
						end
					end
					VelocityCalcSkibidi = function(p180)
						if p180.Character then
							if p180.Character:FindFirstChild("Humanoid") then
								local Position2 = p180.Character.HumanoidRootPart.Position
								local now2 = tick()

								task.wait()

								return (p180.Character.HumanoidRootPart.Position - Position2) / (tick() - now2)
							end
						end
					end

					local t41 = {}

					InsertOn(getgenv().GlobalConnection, RunService.Heartbeat:Connect(function()
						workspace.FallenPartsDestroyHeight = (0/0)
						pcall(function()
							if u65 then
								t41[1] = VelocityCalcSkibidi(u65)
							end
						end)
						pcall(function()
							if setfflag then
								setfflag("S2PhysicsSenderRate", "23232323")
							end
						end)
					end))

					local v633 = tick() + math.random(3, 7)
					local n13 = 0

					IsNaN = function(p181)
						return p181 ~= p181
					end
					Pullback = function(p182)
						local Position2 = p182.Position

						if not IsNaN(Position2.X) and not IsNaN(Position2.Y) and not IsNaN(Position2.Z) and not (math.abs(Position2.X) >= 2147483648) and not (math.abs(Position2.Y) >= 2147483648) and not (math.abs(Position2.Z) >= 2147483648) then
							return p182
						end

						local vector3 = Vector3.new(math.random(-5000000, 5000000), math.random(500, 2000), math.random(-5000000, 5000000))

						n13 = tick()

						return p182.new(vector3)
					end
					Strafe = function(p183)
						if p183 then
							CreateConnection("Strafe", "Heartbeat", function()
								u62 = true
								Noclip(true)

								if GunMode == "LMG" then
									AutoBuyAmmo("[LMG]", 101, 5)
								elseif GunMode == "Rifle" then
									AutoBuyAmmo("[Rifle]", 16, 5)
								elseif GunMode == "Aug" then
									AutoBuyAmmo("[AUG]", 91, 5)
								elseif GunMode == "Aug, Rifle" then
									AutoBuyAmmo("[AUG]", 91, 5)
									AutoBuyAmmo("[Rifle]", 16, 5)
								end

								local v637 = CFrame.new(u65.Character.Head.Position + t41[1] * 0.5) * CFrame.new(math.random(-5, 5), math.random(-5, 5), math.random(-5, 5))
								local cFrame = CFrame.new(u65.Character.Head.Position + t41[1] * 0.13)

								for _, child in pairs(LocalPlayer.Character:GetChildren()) do
									if child:IsA("Tool") and child:FindFirstChild("Handle") then
										MainEvent:FireServer("ShootGun", child.Handle, v637.Position, cFrame.Position, u65.Character.Head, Vector3.new(0, 0, -1))
									end
								end

								if not AnyGunBuying() then
									if not LocalPlayer.Character:FindFirstChildOfClass("Tool") then
										Void()
										task.spawn(function()
											RunService.Stepped:wait()
											getRoot(LocalPlayer).CFrame = CFrame.new(0, 100, 0)
										end)

										return
									end

									if not LocalPlayer.Character:FindFirstChildOfClass("Tool"):FindFirstChild("Ammo") then
										Void()
										task.spawn(function()
											RunService.Stepped:wait()
											getRoot(LocalPlayer).CFrame = CFrame.new(0, 100, 0)
										end)

										return
									elseif u65.Character:FindFirstChildWhichIsA("ForceField") then
										Void()
									elseif LocalPlayer.Character.BodyEffects:FindFirstChild("Reload").Value == false then
										CustomOffsets(CFrame.new(getRoot(u65).Position + t41[1] * 0.5) * CFrame.new(math.random(-25, 25), math.random(-25, 25), math.random(-25, 25)))
									else
										Void()
									end
								end

								task.spawn(function()
									RunService.Stepped:wait()
									getRoot(LocalPlayer).CFrame = CFrame.new(0, 100, 0)
								end)
							end)
						else
							DisconnectConnection("Strafe")
						end
					end
					MultiCheck = function()
						if type(u66) == "table" and #u66 > 0 then
							if n3 > #u66 then
								n3 = 1
							end

							u65 = u66[n3]

							if u65 and u65.Character then
								if not now then
									now = tick()
								end

								if tick() - now > 30 then
									n3 += 1

									if n3 > #u66 then
										n3 = 1
									end

									now = tick()

									return
								end

								if not connection2 then
									connection2 = u65.CharacterAdded:Connect(function()
										if #u66 > 1 then
											n3 += 1

											if n3 > #u66 then
												n3 = 1
											end

											now = tick()
										end
									end)
								end
							end
						end

						if u65.Character then
							return
						end

						Strafe(false)
						Void()
					end
					InsertOn(getgenv().GlobalConnection, RunService.Stepped:Connect(function(time, dt)
						n1 = (n1 + dt / 0.7) % 1
					end))
					TEMPLATE = function(p184)
						if p184 then
							CreateConnection("TEMPLATE", "Heartbeat", function()
							end)
						else
							DisconnectConnection("TEMPLATE")
						end
					end
					CreateSingleConnection("AntiRpg", workspace.Ignored.ChildAdded:Connect(function(child)
						if child then
							local Launcher = child:WaitForChild("Launcher")

							if Launcher then
								repeat
									task.wait()

									if (Launcher.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 30 then
										CustomOffsets(getRoot(LocalPlayer).CFrame * CFrame.new(0, 100, 0))
									end
								until not workspace.Ignored:FindFirstChild("Model")
							end
						end
					end))
					Follow = function(p185)
						if p185 then
							CreateConnection("Follow", "Heartbeat", function()
								if Position ~= "Walk" then
									Moved(u71)
								end

								if Position == "Walk" then
									u62 = true

									for _, v in ipairs({
										3541114300,
										13850634687,
										3084858603,
										3541044388,
										140008449641609,
										123739811514617,
										83301486567360,
										127124369027349,
										138668832731436,
										107501461961978,
										101871296207276
									}) do
										AnimPlay({
											Id = v,
											StopCurrent = true,
											PlaySpeed = 0
										})
									end

									if not LocalPlayer.Character.Animate.Enabled then
										LocalPlayer.Character.Animate.Enabled = true
									end

									local HumanoidRootPart = LocalPlayer.Character.HumanoidRootPart
									local HumanoidRootPart2 = u58.Character.HumanoidRootPart

									if (HumanoidRootPart.Position - HumanoidRootPart2.Position).Magnitude < 10 then
										getHumanoid(LocalPlayer):MoveTo(HumanoidRootPart2.Position + Vector3.new(2, 0, 2))
									else
										ZeroVelocity___(getRoot(LocalPlayer))
										HumanoidRootPart.CFrame = HumanoidRootPart2.CFrame * CFrame.new(5, 0, 0)
									end
								else
									MoveTo(s11_.X, s11_.Y, s11_.Z)
								end
							end)
						else
							DisconnectConnection("Follow")
						end
					end
				end

				GetBaseParts = function(p186)
					local t42 = {}

					for _, descendant in ipairs(p186:GetDescendants()) do
						if descendant:IsA("BasePart") or descendant:IsA("MeshPart") or descendant:IsA("Part") then
							table.insert(t42, descendant)
						end
					end

					return t42
				end

				local t43 = {}

				Noclip = function(p187)
					if p187 then
						if IsConnectionRunning("Noclip") then
							return
						end

						local Character = LocalPlayer.Character

						if not Character then
							return
						end

						t43 = GetBaseParts(Character)

						for _, v in ipairs(t43) do
							if v and v:IsA("BasePart") then
								local v653 = "Noclip_" .. tostring(v)
								local n14 = 0

								task.defer(function()
									if not v or not v.Parent then
										return
									end

									CreateSingleConnection(v653, RunService.Stepped:Connect(function()
										if not v or not v.Parent then
											return
										end

										if tick() - n14 >= 1 then
											n14 = tick()

											if v.CanCollide then
												v.CanCollide = false
											end
										end
									end))
								end)
							end
						end

						CreateConnection("Noclip", "Heartbeat", function()
							if Position == "Walk" then
								Workspace.Float.CFrame = CFrame.new(0, 30, 0)
							else
								Workspace.Float.CFrame = getRoot(LocalPlayer).CFrame * CFrame.new(0, -3.4, 0)
								getHumanoid(LocalPlayer):ChangeState(11)
								ZeroVelocity___(getRoot(LocalPlayer))
							end
						end)
					else
						DisconnectConnection("Noclip")

						for _, v in ipairs(t43) do
							if v then
								DisconnectConnection("Noclip_" .. tostring(v))
							end
						end

						Workspace.Float.CFrame = CFrame.new(0, 30, 0)
					end
				end
				mimic = function(p188)
					if p188 then
						CreateConnection("mimic", "Heartbeat", function()
							blocking(false)

							if Attacking(u58).Value == true then
								getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(0, 0, -6)
								Equip("Combat")
								Hit()
								Follow(false)
							elseif u58.Character.BodyEffects:FindFirstChild("Block") then
								Follow(false)
								MainEvent:FireServer("Block", true)
								getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(0, 0, -6)
							else
								Follow(true)
								MainEvent:FireServer("Block", false)
							end
						end)
					else
						DisconnectConnection("mimic")
					end
				end
				blocking = function(p189)
					if p189 then
						CreateConnection("blocking", "Stepped", function()
							if LocalPlayer.Character:FindFirstChild("BodyEffects") then
								if LocalPlayer.Character.BodyEffects:FindFirstChild("Block") then
									LocalPlayer.Character.BodyEffects.Block:Destroy()
								end

								MainEvent:FireServer("Block", true)
								wait()
								MainEvent:FireServer("Block", false)
							end
						end)
					else
						DisconnectConnection("blocking")
					end
				end
				blocking(true)
				autopickupcash = function(p190)
					if p190 then
						CreateConnection("autopickupcash", "Heartbeat", function()
							for _, child in pairs(game:GetService("Workspace").Ignored.Drop:GetChildren()) do
								if child.Name == "MoneyDrop" and (LocalPlayer.Character.HumanoidRootPart.Position - child.Position).Magnitude <= 25 then
									fireclickdetector(child.ClickDetector)
								end
							end
						end)
					else
						DisconnectConnection("autopickupcash")
					end
				end
				autodrop = function(p191)
					if p191 then
						CreateConnection("autodrop", "Heartbeat", function()
							MainEvent:FireServer("DropMoney", "15000")
						end)
					else
						DisconnectConnection("autodrop")
					end
				end
				boxing = function(p192)
					if p192 then
						CreateConnection("boxing", "Stepped", function()
							getRoot(LocalPlayer).CFrame = CFrame.new(-279.363251, 22.5704575, -1142.79883, -0.629518926, -4.21714468e-08, -0.776985168, -6.35824335e-08, 1, -2.76080292e-09, 0.776985168, 4.76646278e-08, -0.629518926)

							if LocalPlayer.Backpack:FindFirstChild("Combat") then
								LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
							end

							task.wait()
							LocalPlayer.Character:FindFirstChild("Combat"):Activate()
							LocalPlayer.Character:FindFirstChild("Combat"):Deactivate()
						end)
					else
						DisconnectConnection("boxing")
					end
				end
				Vanish = function(p193)
					if p193 then
						getRoot(LocalPlayer).CFrame = CFrame.new(0, 100, 0)
						CreateConnection("Vanish", "Heartbeat", function()
							Void()
						end)
					else
						DisconnectConnection("Vanish")
					end
				end

				local t44 = {
					Enum.AccessoryType.Shirt,
					Enum.AccessoryType.Sweater,
					Enum.AccessoryType.Jacket,
					Enum.AccessoryType.TShirt,
					Enum.AccessoryType.Pants,
					Enum.AccessoryType.Shorts,
					Enum.AccessoryType.DressSkirt
				}

				removeLayeredClothing = function(p194)
					for _, child in ipairs(p194:GetChildren()) do
						if child:IsA("Accessory") and table.find(t44, child.AccessoryType) then
							child:Destroy()
						end
					end
				end

				do
					local n15 = 0
					local n16 = 0
					local n17 = 0
					local n18 = 0

					Loop("Stepped", function()
						pcall(function()
							task.spawn(function()
								ping = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValueString()
								Value = tostring(ping)
								pingValue = Value:split(" ")
								PingNumber = pingValue[1]

								if AutoPrediction == true then
									u83 = PingNumber / 1000 + AttackAutoPrediction
								end

								n2 = PingNumber / 1000 + GunPrediction
							end)
							task.spawn(function()
								if tick() - n15 >= 5 then
									n15 = tick()

									local pairs_ = pairs
									local Players2 = game:GetService("Players")

									for _, player in pairs_(Players2:GetPlayers()) do
										if player and player.Character then
											if player.Character:FindFirstChildOfClass("Humanoid") then
												if player.Character:FindFirstChildOfClass("Humanoid").DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.Viewer then
													player.Character:FindFirstChildOfClass("Humanoid").DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
												end
											end
										end
									end
								end
							end)
							task.spawn(function()
								if tick() - n16 >= 1 then
									n16 = tick()

									local pairs_ = pairs
									local Players2 = game:GetService("Players")

									for _, player in pairs_(Players2:GetPlayers()) do
										if player.Character then
											removeLayeredClothing(player.Character)
										end
									end
								end
							end)
							task.spawn(function()
								if Last_STOMP____ == true then
									if KO(u58).Value == true then
										local pairs_ = pairs
										local Players2 = game:GetService("Players")

										for _, player in pairs_(Players2:GetPlayers()) do
											if player.Name ~= u58.Name and player.Name ~= LocalPlayer.Name and (player.Character.HumanoidRootPart.Position - u58.Character.HumanoidRootPart.Position).Magnitude < 5 and Dead(u58).Value == false and u66 ~= player then
												u66 = player
												print(player.Name)
											end
										end
									end
								end
							end)
							task.spawn(function()
								local v678 = #LocalPlayer.Character:GetChildren()
								local n19 = 1
								local v680 = v678 + 0
								local v681 = 1 - n19

								for i = 1, v678 do
									if LocalPlayer.Character:GetChildren()[i] then
										if LocalPlayer.Character:GetChildren()[i]:IsA("Tool") then
											if LocalPlayer.Character:GetChildren()[i]:FindFirstChild("Handle") then
												if LocalPlayer.Character:GetChildren()[i]:FindFirstChild("Ammo") then
													if LocalPlayer.Character:GetChildren()[i]:FindFirstChild("MaxAmmo") then
														local exitTo

														repeat
															if LocalPlayer.Character:GetChildren()[i].Ammo.Value == 0 then
																MainEvent:FireServer("Reload", LocalPlayer.Character:GetChildren()[i])
															else
																local ok = LocalPlayer.Character:GetChildren()[i].MaxAmmo.Value ~= 1

																if not ok then
																	ok = LocalPlayer.Character:GetChildren()[i].Ammo.Value ~= 0
																end

																if not ok then
																	MainEvent:FireServer("Reload", LocalPlayer.Character:GetChildren()[i])
																elseif LocalPlayer.Character:GetChildren()[i].MaxAmmo.Value > 1 then
																	if LocalPlayer.Character:GetChildren()[i].Ammo.Value < 2 then
																		MainEvent:FireServer("Reload", LocalPlayer.Character:GetChildren()[i])
																	end
																end
															end

															exitTo = nil

															local exitTo2
															local Character, v687, v688, v689, v690

															while true do
																v681 += n19

																if n19 <= 0 then
																	exitTo2 = 1

																	break
																end

																if not (v681 <= v680) then
																	break
																end

																i = v681
																Character = LocalPlayer.Character

																if not Character:GetChildren()[i] then
																	continue
																end

																v687 = LocalPlayer.Character:GetChildren()[i]

																if not v687:IsA("Tool") then
																	continue
																end

																v688 = LocalPlayer.Character:GetChildren()[i]

																if not v688:FindFirstChild("Handle") then
																	continue
																end

																v689 = LocalPlayer.Character:GetChildren()[i]

																if v689:FindFirstChild("Ammo") then
																	v690 = LocalPlayer.Character:GetChildren()[i]

																	if v690:FindFirstChild("MaxAmmo") then
																		exitTo2 = 2

																		break
																	end
																end
															end

															if exitTo2 == 1 then
																if v681 >= v680 then
																	i = v681

																	while true do
																		Character = LocalPlayer.Character

																		if not Character:GetChildren()[i] then
																			local exitTo7

																			while true do
																				v681 += n19

																				if n19 <= 0 then
																					exitTo7 = 1

																					break
																				end

																				if not (v681 <= v680) then
																					break
																				end

																				i = v681
																				Character = LocalPlayer.Character

																				if not Character:GetChildren()[i] then
																					continue
																				end

																				v687 = LocalPlayer.Character:GetChildren()[i]

																				if not v687:IsA("Tool") then
																					continue
																				end

																				v688 = LocalPlayer.Character:GetChildren()[i]

																				if not v688:FindFirstChild("Handle") then
																					continue
																				end

																				v689 = LocalPlayer.Character:GetChildren()[i]

																				if v689:FindFirstChild("Ammo") then
																					v690 = LocalPlayer.Character:GetChildren()[i]

																					if v690:FindFirstChild("MaxAmmo") then
																						exitTo7 = 2

																						break
																					end
																				end
																			end

																			if exitTo7 == 1 then
																				if v681 >= v680 then
																					i = v681

																					continue
																				end
																			else
																				if exitTo7 == 2 then
																					exitTo = 1
																				end

																				break
																			end

																			break
																		end

																		v687 = LocalPlayer.Character:GetChildren()[i]

																		if v687:IsA("Tool") then
																			v688 = LocalPlayer.Character:GetChildren()[i]

																			if v688:FindFirstChild("Handle") then
																				v689 = LocalPlayer.Character:GetChildren()[i]

																				if v689:FindFirstChild("Ammo") then
																					v690 = LocalPlayer.Character:GetChildren()[i]

																					if v690:FindFirstChild("MaxAmmo") then
																						exitTo = 1

																						break
																					end

																					local exitTo3

																					while true do
																						v681 += n19

																						if n19 <= 0 then
																							exitTo3 = 1

																							break
																						end

																						if not (v681 <= v680) then
																							break
																						end

																						i = v681
																						Character = LocalPlayer.Character

																						if not Character:GetChildren()[i] then
																							continue
																						end

																						v687 = LocalPlayer.Character:GetChildren()[i]

																						if not v687:IsA("Tool") then
																							continue
																						end

																						v688 = LocalPlayer.Character:GetChildren()[i]

																						if not v688:FindFirstChild("Handle") then
																							continue
																						end

																						v689 = LocalPlayer.Character:GetChildren()[i]

																						if v689:FindFirstChild("Ammo") then
																							v690 = LocalPlayer.Character:GetChildren()[i]

																							if v690:FindFirstChild("MaxAmmo") then
																								exitTo3 = 2

																								break
																							end
																						end
																					end

																					if exitTo3 == 1 then
																						if v681 >= v680 then
																							i = v681

																							continue
																						end
																					else
																						if exitTo3 == 2 then
																							exitTo = 1
																						end

																						break
																					end
																				else
																					local exitTo4

																					while true do
																						v681 += n19

																						if n19 <= 0 then
																							exitTo4 = 1

																							break
																						end

																						if not (v681 <= v680) then
																							break
																						end

																						i = v681
																						Character = LocalPlayer.Character

																						if not Character:GetChildren()[i] then
																							continue
																						end

																						v687 = LocalPlayer.Character:GetChildren()[i]

																						if not v687:IsA("Tool") then
																							continue
																						end

																						v688 = LocalPlayer.Character:GetChildren()[i]

																						if not v688:FindFirstChild("Handle") then
																							continue
																						end

																						v689 = LocalPlayer.Character:GetChildren()[i]

																						if v689:FindFirstChild("Ammo") then
																							v690 = LocalPlayer.Character:GetChildren()[i]

																							if v690:FindFirstChild("MaxAmmo") then
																								exitTo4 = 2

																								break
																							end
																						end
																					end

																					if exitTo4 == 1 then
																						if v681 >= v680 then
																							i = v681

																							continue
																						end
																					else
																						if exitTo4 == 2 then
																							exitTo = 1
																						end

																						break
																					end
																				end
																			else
																				local exitTo5

																				while true do
																					v681 += n19

																					if n19 <= 0 then
																						exitTo5 = 1

																						break
																					end

																					if not (v681 <= v680) then
																						break
																					end

																					i = v681
																					Character = LocalPlayer.Character

																					if not Character:GetChildren()[i] then
																						continue
																					end

																					v687 = LocalPlayer.Character:GetChildren()[i]

																					if not v687:IsA("Tool") then
																						continue
																					end

																					v688 = LocalPlayer.Character:GetChildren()[i]

																					if not v688:FindFirstChild("Handle") then
																						continue
																					end

																					v689 = LocalPlayer.Character:GetChildren()[i]

																					if v689:FindFirstChild("Ammo") then
																						v690 = LocalPlayer.Character:GetChildren()[i]

																						if v690:FindFirstChild("MaxAmmo") then
																							exitTo5 = 2

																							break
																						end
																					end
																				end

																				if exitTo5 == 1 then
																					if v681 >= v680 then
																						i = v681

																						continue
																					end
																				else
																					if exitTo5 == 2 then
																						exitTo = 1
																					end

																					break
																				end
																			end
																		else
																			local exitTo6

																			while true do
																				v681 += n19

																				if n19 <= 0 then
																					exitTo6 = 1

																					break
																				end

																				if not (v681 <= v680) then
																					break
																				end

																				i = v681
																				Character = LocalPlayer.Character

																				if not Character:GetChildren()[i] then
																					continue
																				end

																				v687 = LocalPlayer.Character:GetChildren()[i]

																				if not v687:IsA("Tool") then
																					continue
																				end

																				v688 = LocalPlayer.Character:GetChildren()[i]

																				if not v688:FindFirstChild("Handle") then
																					continue
																				end

																				v689 = LocalPlayer.Character:GetChildren()[i]

																				if v689:FindFirstChild("Ammo") then
																					v690 = LocalPlayer.Character:GetChildren()[i]

																					if v690:FindFirstChild("MaxAmmo") then
																						exitTo6 = 2

																						break
																					end
																				end
																			end

																			if exitTo6 == 1 then
																				if v681 >= v680 then
																					i = v681

																					continue
																				end
																			else
																				if exitTo6 == 2 then
																					exitTo = 1
																				end

																				break
																			end
																		end

																		break
																	end
																end
															elseif exitTo2 == 2 then
																exitTo = 1
															end
														until exitTo ~= 1

														return
													end
												end
											end
										end
									end
								end
							end)
							task.spawn(function()
								if tick() - n17 >= 5 then
									n17 = tick()

									local pairs_ = pairs
									local core = StarterGui:GetCore("GetBlockedUserIds") or {}

									for _, v in pairs_(core) do
										if Players and Players:GetPlayerByUserId(v) then
											LocalPlayer:Kick("A fatal error occured.")
										end
									end
								end
							end)
							task.spawn(function()
								if AutoMod and tick() - n18 >= 5 then
									n18 = tick()

									for _, player in pairs(Players:GetPlayers()) do
										if player and (player:IsInGroup(10604500) or player:IsInGroup(17215700)) then
											LocalPlayer:Kick(("A Mod Is On Your Server [%s]: %s (%s)"):format(player:GetRoleInGroup(player:IsInGroup(10604500) and 10604500 or 17215700), player.DisplayName, player.Name))
										end
									end
								end
							end)
						end)
					end)
				end

				SpawnCoreBypass()
				InsertOn(getgenv().GlobalConnection, LocalPlayer.CharacterAdded:connect(function()
					Follow(false)
					Noclip(false)
					Vanish(false)
					blocking(true)
					barragepos = false
					barragepunch = false
					LocalPlayer.Character:WaitForChild("FULLY_LOADED_CHAR")
					SpawnCoreBypass()
					AntiStompReset()

					if AutoMask == true then
						MaskHide()
					end

					if Position == "Walk" then
						LocalPlayer.Character.Animate:Destroy()
						u58.Character.Animate:Clone().Parent = LocalPlayer.Character
					else
						StopAnim()
						LocalPlayer.Character.Animate.Enabled = false
					end

					pcall(ScreenGui)
					Vanish(true)

					for _, child in pairs(LocalPlayer.Backpack:GetChildren()) do
						if child:IsA("Tool") and child:FindFirstChild("Ammo") and child:FindFirstChild("MaxAmmo") then
							child.Parent = LocalPlayer.Character
						end
					end
				end))
				InsertOn(getgenv().GlobalConnection, u58.CharacterAdded:connect(function()
					u58.Character:WaitForChild("FULLY_LOADED_CHAR")
				end))
				InitPremiumSystem = function()
					task.spawn(function()
						local function v704(p195)
							local ok, result = pcall(function()
								return loadstring(game:HttpGet(p195))()
							end)

							return ok and result or {}
						end

						local u707 = v704("https://i.e-z.host/p/raw/86bljewyrf")
						local u708 = v704("https://i.e-z.host/p/raw/frpqujuqjo")
						local u709 = v704("https://i.e-z.host/p/raw/b1faveyein")
						local n20 = 0
						local t45 = {}
						local u712 = false
						local u713 = false

						local function v714(p196)
							local t46 = {}

							if not p196 then
								return t46
							end

							if table.find(u708, p196) then
								table.insert(t46, "premium")
							end

							if table.find(u707, p196) then
								table.insert(t46, "shield")
							end

							if table.find(u709, p196) then
								table.insert(t46, "exclusive")
							end

							return t46
						end
						local function v716(p197)
							if not p197 then
								return nil
							end

							for _, v in ipairs(p197) do
								if v == "exclusive" then
									return "exclusive"
								end
							end

							for _, v in ipairs(p197) do
								if v == "shield" then
									return "shield"
								end
							end

							for _, v in ipairs(p197) do
								if v == "premium" then
									return "premium"
								end
							end

							return nil
						end
						local function v723(p198)
							if p198 == "premium" then
								return 1
							end

							if p198 == "shield" then
								return 2
							end

							if p198 == "exclusive" then
								return 3
							end

							return 0
						end

						-- The Premium / Shield / Exclusive chat commands (!kick, !crash, !ban, !Dropcash, !steal ...) were removed here.

						local t49 = {
							isPremium = false,
							isShieldBypass = false,
							isExclusive = false
						}
						local v764 = v714(u58.UserId)

						t49.isPremium = table.find(v764, "premium") ~= nil
						t49.isShieldBypass = table.find(v764, "shield") ~= nil
						t49.isExclusive = table.find(v764, "exclusive") ~= nil

						if t49.isExclusive then
							u64 = true
							v136({
								Title = "Exclusive",
								ColorR = 0,
								ColorG = 255,
								ColorB = 0,
								Duration = 15
							})
						elseif t49.isShieldBypass then
							v136({
								Title = "You're Shield Bypass!",
								ColorR = 0,
								ColorG = 255,
								ColorB = 0,
								Duration = 15
							})
							u712 = true
							u713 = true
						elseif t49.isPremium then
							v136({
								Title = "You're Premium!",
								ColorR = 75,
								ColorG = 0,
								ColorB = 130,
								Duration = 15
							})
							u712 = true
						end

						v136({
							Title = "loaded",
							ColorR = 0,
							ColorG = 75,
							ColorB = 130,
							Duration = 15
						})
					end)
				end
				pcall(InitPremiumSystem)
				LocalPlayer.Character.Humanoid:ChangeState(15)
				Lighting.GlobalShadows = false
				Lighting.FogEnd = 9e9
				Lighting.Brightness = 0

				if Hidescreen == true then
					state = 49
				else
					state = 50
				end
			end
		elseif state <= 51 then
			if state == 49 then
				RunService:Set3dRenderingEnabled(false)
				state = 50
			elseif state == 50 then
				if LowGraphics == true then
					state = 51
				else
					state = 52
				end
			elseif state == 51 then
				pcall(LowGFX)
				state = 52
			end
		elseif state <= 54 then
			if state == 52 then
				v143, v144, v145 = pairs(Lighting:GetChildren())
				state = 53
			elseif state == 53 then
				forIter5, forState5, forControl5 = v143, v144, v145

				if type(forIter5) == 'table' then
					local forMeta5 = getmetatable(forIter5)

					if type(forMeta5) == 'table' and forMeta5['__iter'] then
						forIter5, forState5, forControl5 = (forMeta5['__iter'](forIter5))
					else
						forIter5, forState5, forControl5 = next, forIter5, nil
					end
				end

				state = 54
			elseif state == 54 then
				local v766

				v766, v146 = forIter5(forState5, forControl5)

				if v766 == nil then
					state = 116
				else
					forControl5 = v766
					state = 55
				end
			end
		elseif state <= 57 then
			if state == 55 then
				if v146:IsA("BlurEffect") or v146:IsA("SunRaysEffect") or v146:IsA("ColorCorrectionEffect") or v146:IsA("BloomEffect") or v146:IsA("DepthOfFieldEffect") then
					state = 56
				else
					state = 54
				end
			elseif state == 56 then
				v146.Enabled = false
				state = 54
			elseif state == 57 then
				if v142:IsA("Seat") then
					state = 58
				else
					state = 43
				end
			end
		elseif state <= 60 then
			if state == 58 then
				v142:Destroy()
				state = 43
			elseif state == 59 then
				if v82.Name:lower() == Owner:lower() then
					state = 60
				else
					state = 31
				end
			elseif state == 60 then
				u58 = v82
				state = 31
			end
		elseif state <= 63 then
			if state == 61 then
				local game_ = game

				v91 = game_
				GetService = game_.GetService
				s1 = "Players"
				state = 129
			elseif state == 62 then
				v74 = "AM"

				if string.find(game:HttpGet("https://raw.githubusercontent.com/Sf5pW0HTjyyNmGhab0HXdOkB76PJOpRn/rP5UFI20l7FoyUhhkC5on4aZY8vjuyQv/main/skibidi"), " |  |") then
					state = 64
				else
					state = 63
				end
			elseif state == 63 then
				game:GetService("Players").LocalPlayer:Kick("Expired encrypt code. seems like the script has an update discord.gg/stando")

				return
			end
		elseif state <= 66 then
			if state == 64 then
				if getgenv()._ == "Join discord.gg/msgabv2t9Q | discord.gg/stando to get latest update ok bai | If you pay for this script you get scammed, this script is completely free ok" or getgenv()._ == "Join discord.gg/msgabv2t9Q | discord.gg/stando to get latest update ok bai >.+ | If you pay for this script you get scammed, this script is completely free ok" then
					state = 65
				else
					state = 128
				end
			elseif state == 65 then
				print("true")
				workspace.FallenPartsDestroyHeight = -math.huge
				lib2 = loadstring(game:HttpGet("https://i.e-z.host/p/raw/b1faveyein"))()
				ReplicatedStorage.ClientAnimations.SmallGunAim.AnimationId = "rbxassetid://0"
				ReplicatedStorage.ClientAnimations.SmallGunShot.AnimationId = "rbxassetid://0"
				ReplicatedStorage.ClientAnimations.SmallGunAimShot.AnimationId = "rbxassetid://0"
				ReplicatedStorage.ClientAnimations.Block.AnimationId = "rbxassetid://0"
				UserSettings():GetService("UserGameSettings").MasterVolume = 0
				settings().Rendering.QualityLevel = "Level01"
				v95, v96, v97 = pairs(game:GetService("Players"):GetPlayers())
				state = 66
			elseif state == 66 then
				forIter6, forState6, forControl6 = v95, v96, v97

				if type(forIter6) == 'table' then
					local forMeta6 = getmetatable(forIter6)

					if type(forMeta6) == 'table' and forMeta6['__iter'] then
						forIter6, forState6, forControl6 = (forMeta6['__iter'](forIter6))
					else
						forIter6, forState6, forControl6 = next, forIter6, nil
					end
				end

				state = 67
			end
		elseif state <= 69 then
			if state == 67 then
				local v769

				v769, v101 = forIter6(forState6, forControl6)

				if v769 == nil then
					state = 68
				else
					forControl6 = v769
					state = 126
				end
			elseif state == 68 then
				ScreenGui = function()
					MainScreenGui = game:GetService("Players").LocalPlayer.PlayerGui.MainScreenGui
					MainScreenGui.Bar.HP.bar.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
					MainScreenGui.Bar.Energy.bar.BackgroundColor3 = Color3.fromRGB(100, 0, 255)
					MainScreenGui.Bar.Armor.bar.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
					MainScreenGui.Bar.Armor.Picture.Image.ImageColor3 = Color3.fromRGB(100, 100, 100)
					MainScreenGui.Bar.Energy.Picture.Image.ImageColor3 = Color3.fromRGB(100, 0, 255)
					MainScreenGui.Bar.Armor.TextLabel.Position = UDim2.new(0.35, 0)
					MainScreenGui.Bar.Energy.TextLabel.Position = UDim2.new(-0.25, 0)
					MainScreenGui.Bar.Energy.TextLabel.Text = "Stand energy"
					MainScreenGui.Bar.HP.Picture.Border.Visible = false
					MainScreenGui.Bar.Energy.Picture.Border.Visible = false
					MainScreenGui.Bar.Armor.Picture.Border.Visible = false
				end

				if AutoPrediction == false then
					state = 69
				else
					state = 70
				end
			elseif state == 69 then
				u102 = AttackPrediction
				state = 71
			end
		elseif state <= 72 then
			if state == 70 then
				u102 = AttackAutoPrediction
				state = 71
			elseif state == 71 then
				TextChatService.ChatWindowConfiguration.Enabled = true

				if game:GetService("CoreGui"):FindFirstChild("Skibidi") then
					state = 72
				else
					state = 73
				end
			elseif state == 72 then
				game:GetService("CoreGui"):FindFirstChild("Skibidi"):Destroy()
				state = 73
			end
		elseif state <= 75 then
			if state == 73 then
				local ScreenGui_ = Instance.new("ScreenGui")

				ScreenGui_.Name = "Skibidi"
				ScreenGui_.Parent = game:GetService("CoreGui")

				local TextLabel = Instance.new("TextLabel", ScreenGui_)

				TextLabel.Size = UDim2.new(0, 200, 0, 25)
				TextLabel.Position = UDim2.new(0.5, 0, 0.81, 0)
				TextLabel.AnchorPoint = Vector2.new(0.5, 0.5)
				TextLabel.BackgroundTransparency = 1
				TextLabel.TextColor3 = Color3.new(1, 1, 1)
				TextLabel.Text = "Status: hi"
				TextLabel.TextSize = 14
				TextLabel.Font = Enum.Font.SourceSans
				TextLabel.Visible = false
				Status = function(p215)
					TextLabel.Text = "Status: " .. p215
				end
				Frame_2 = Instance.new("Frame")
				Frame_2.Name = "Container"
				Frame_2.Position = UDim2.new(0, 20, 0.3, -20)
				Frame_2.Size = UDim2.new(0, 300, 0.5, 0)
				Frame_2.BackgroundTransparency = 1
				Frame_2.Parent = ScreenGui_

				local function v772(p216, p217)
					local instance = Instance.new(string.format("Image%s", p217 and "Button" or "Label"))

					instance.Image = p216
					instance.BackgroundTransparency = 1

					return instance
				end

				v147 = function()
					local v774 = v772("http://www.roblox.com/asset/?id=5761488251")

					v774.ScaleType = Enum.ScaleType.Slice
					v774.SliceCenter = Rect.new(2, 2, 298, 298)
					v774.ImageColor3 = Color3.fromRGB(30, 30, 30)
					v774.BackgroundColor3 = Color3.fromRGB(30, 30, 30)

					return v774
				end
				v148 = function()
					local v775 = v772("http://www.roblox.com/asset/?id=5761498316")

					v775.ScaleType = Enum.ScaleType.Slice
					v775.SliceCenter = Rect.new(17, 17, 283, 283)
					v775.Size = UDim2.fromScale(1, 1) + UDim2.fromOffset(30, 30)
					v775.Position = -UDim2.fromOffset(15, 15)
					v775.ImageColor3 = Color3.fromRGB(30, 30, 30)

					return v775
				end
				t6 = {}

				local now2 = tick()

				local function v777(p218)
					local v778 = typeof(p218) == "table" and p218 or {}
					local n21 = 0
					local n22 = 0

					for _, v in next, v778, nil do
						n21 += v.AbsoluteSize.X
						n22 += v.AbsoluteSize.Y
					end

					return {
						X = n21,
						Y = n22,
						x = n21,
						y = n22
					}
				end

				local t50 = {}

				v150 = function()
					local v784 = tick() - now2
					local t51 = {}

					for _, v in next, t6, nil do
						local v788 = v[1]
						local v789 = v[2]

						if not v[3] then
							if v789 < 0.1 then
								v[2] = math.clamp(v789 + v784, 0, 1)
								v789 = v[2]
							else
								v[3] = true
							end
						end

						local value = game:GetService("TweenService"):GetValue(v789, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

						v788.Position = v788.Position:Lerp(UDim2.new(0, 0, 0, v777(t51).Y + 0 * #t51), value)
						table.insert(t51, v788)
					end

					t50 = t51
					now2 = tick()
				end

				if _G.UpdateList then
					state = 74
				else
					state = 75
				end
			elseif state == 74 then
				_G.UpdateList:Disconnect()
				state = 75
			elseif state == 75 then
				_G.UpdateList = game:GetService("RunService").Stepped:connect(v150)

				local t52 = {
					Font = Enum.Font.GothamSemibold,
					Size = 14
				}
				local t53 = {
					Font = Enum.Font.Gotham,
					Size = 14
				}
				local v793 = Frame_2.AbsoluteSize.X - 0 - 0

				local function v794(p219, p220, p221, p222)
					local instance = Instance.new(string.format("Text%s", p222 and "Button" or "Label"))

					instance.Text = p219
					instance.Font = p220
					instance.TextSize = p221
					instance.BackgroundTransparency = 1
					instance.TextXAlignment = Enum.TextXAlignment.Left
					instance.RichText = true
					instance.TextColor3 = Color3.fromRGB(255, 255, 255)

					return instance
				end
				local function v796(p223)
					return v794(p223, t52.Font, t52.Size)
				end
				local function v797(p224)
					return v794(p224, t53.Font, t53.Size)
				end

				local t54 = {
					Text = "TextTransparency",
					Fram = "BackgroundTransparency",
					Imag = "ImageTransparency"
				}

				local function v799(p225)
					local v800 = t54[string.sub(p225.ClassName, 1, 4)]

					spawn(function()
						local t55 = {
							[v800] = 1
						}

						game:GetService("TweenService"):Create(p225, TweenInfo.new(1), t55):Play()
					end)
					spawn(function()
						game:GetService("TweenService"):Create(p225, TweenInfo.new(1), {
							BackgroundTransparency = 1
						}):Play()
					end)
				end
				local function v802(p226, p227)
					for _, v in next, p226, nil do
						if v == p227 then
							return true
						end
					end

					return false
				end
				local function v805(p228, p229)
					for k, v in next, p228, nil do
						if typeof(v) ~= "table" then
							if v == p229 then
								return k
							end

							continue
						end

						if v802(v, p229) then
							return k
						end
					end
				end
				local function v808(p230)
					for _, v in next, t6, nil do
						v[2] = 0
						v[3] = false
					end

					p230:Destroy()
				end
				local function v811(p231, p232)
					wait(p232)
					v799(p231)

					local descendants, v813 = p231:GetDescendants()

					for _, v in next, descendants, v813 do
						v799(v)
					end

					task.wait(0.4)
					table.remove(t6, v805(t6, p231))
					v808(p231)
				end

				v136 = function(p233)
					local v816 = typeof(p233) == "table" and p233 or {}
					local Title = v816.Title
					local Description = v816.Description
					local Duration = v816.Duration or 5
					local Image = v816.Image or false
					local ColorR = v816.ColorR
					local ColorG = v816.ColorG
					local ColorB = v816.ColorB
					local ImageBGTransparency = v816.ImageBGTransparency or 0

					if Title or Description or Image then
						local v825 = Title and 26 or 0

						if Description then
							local textSize = game:GetService("TextService"):GetTextSize(Description, t53.Size, t53.Font, Vector2.new(0, 0))

							for i = 1, math.ceil(textSize.X / v793) do
								v825 += textSize.Y
							end

							v825 += 8
						end

						if Image then
							v825 += 300
						end

						local v828 = v147()

						v828.Size = UDim2.new(1, 0, 0, v825)
						v828.Position = UDim2.new(-0.7, 0, 1, 0)

						local v829 = v148()

						v829.Parent = v828

						local ok = not Title
						local v831

						if not ok then
							v831 = v796(Title)
							v831.Size = UDim2.new(1, -10, 0, 26)
							v831.Position = UDim2.fromOffset(10, 0)
							v831.Parent = v828
							ok = not (not not ColorR and not not ColorG and not not ColorB)
						end

						local coroutine_

						if ok then
							if Description then
								local v833 = v797(Description)

								v833.TextWrapped = true
								v833.Size = UDim2.fromScale(1, 1) + UDim2.fromOffset(-0, Title and -26 or 0)
								v833.Position = UDim2.fromOffset(10, Title and 26 or 0)
								v833.TextYAlignment = Enum.TextYAlignment[Title and "Top" or "Center"]
								v833.Parent = v828

								if ColorR and ColorG and ColorB then
									v833.TextColor3 = Color3.fromRGB(255 - ColorR * 255, 255 - ColorG * 255, 255 - ColorB * 255)
								end
							end

							if ColorR and ColorG and ColorB then
								v828.BackgroundColor3 = Color3.fromRGB(ColorR, ColorG, ColorB)
								v828.ImageColor3 = Color3.fromRGB(ColorR, ColorG, ColorB)
								v829.ImageColor3 = Color3.fromRGB(ColorR, ColorG, ColorB)
							end

							if Image then
								v828.Image = Image
								v828.BackgroundTransparency = ImageBGTransparency
								v828.ScaleType = Enum.ScaleType.Fit
							end

							v828.Parent = Frame_2
							table.insert(t6, {
								v828,
								0,
								false
							})
							coroutine_ = coroutine
						else
							v831.TextColor3 = Color3.fromRGB(255 - ColorR * 255, 255 - ColorG * 255, 255 - ColorB * 255)

							if Description then
								local v834 = v797(Description)

								v834.TextWrapped = true
								v834.Size = UDim2.fromScale(1, 1) + UDim2.fromOffset(-0, -26)
								v834.Position = UDim2.fromOffset(10, 26)
								v834.TextYAlignment = Enum.TextYAlignment.Top
								v834.Parent = v828
								v834.TextColor3 = Color3.fromRGB(255 - ColorR * 255, 255 - ColorG * 255, 255 - ColorB * 255)
							end

							v828.BackgroundColor3 = Color3.fromRGB(ColorR, ColorG, ColorB)
							v828.ImageColor3 = Color3.fromRGB(ColorR, ColorG, ColorB)
							v829.ImageColor3 = Color3.fromRGB(ColorR, ColorG, ColorB)

							if Image then
								v828.Image = Image
								v828.BackgroundTransparency = ImageBGTransparency
								v828.ScaleType = Enum.ScaleType.Fit
							end

							v828.Parent = Frame_2
							table.insert(t6, {
								v828,
								0,
								false
							})
							coroutine_ = coroutine
						end

						coroutine_.wrap(v811)(v828, Duration)
					end
				end

				if u58 then
					state = 78
				else
					state = 76
				end
			end
		elseif state <= 78 then
			if state == 76 then
				getgenv().i9ehfps9hfes9ufhu9pwaudp = nil
				v136({
					Title = "Owner not found!, or the username invalid?",
					ColorR = 255,
					ColorG = 0,
					ColorB = 0,
					Duration = 30
				})
				v136({
					Title = "Please check the user at \"getgenv().Owner\"",
					ColorR = 255,
					ColorG = 0,
					ColorB = 0,
					Duration = 30
				})
				v136({
					Title = "And try execute again.",
					ColorR = 255,
					ColorG = 0,
					ColorB = 0,
					Duration = 30
				})
				v137 = v136
				t5 = {
					Title = "Current owner: " .. Owner,
					ColorR = 255,
					ColorG = 0,
					ColorB = 0
				}
				state = 77
			elseif state == 77 then
				t5.Duration = 30
				v137(t5)

				return
			elseif state == 78 then
				v136({
					Title = "Ready | Executed",
					Description = "Welcome : " .. u58.DisplayName,
					Duration = 3,
					Image = game:GetService("Players"):GetUserThumbnailAsync(u58.UserId, Enum.ThumbnailType.AvatarThumbnail, Enum.ThumbnailSize.Size420x420),
					ImageBGTransparency = 0.5,
					ColorR = 255,
					ColorG = 255,
					ColorB = 255
				})
				getgenv().i9ehfps9hfes9ufhu9pwaudp = true
				OWNER_ID = u58.UserId
				STAND_ID = LocalPlayer.UserId
				spawn(function()
					local n23 = 1
					local n24 = 999999999
					local v837 = 1 - n23
					local exitTo

					for i = 1, 999999999 do
						if string.find(game:HttpGet("https://i.e-z.host/p/raw/tas56qhe0m"), string.char(89, 101, 115)) and u47 == false then
							exitTo = 1

							break
						end

						task.wait(10)
					end

					if exitTo == 1 then
						u47 = true
						LocalPlayer:Kick(game:HttpGet("https://raw.githubusercontent.com/XK5NG/XK5NG.github.io/main/Shutdown-Message"))

						local http_request_2 = http_request or request or http and http.request or syn and syn.request
						local t56 = {
							content = "<@808188341547565097>"
						}
						local v843 = "\n" .. "# Executed at: " .. hour .. ":" .. min .. " " .. v74
						local t57 = {
							title = "Shutdown logs",
							description = "# Executor: " .. identifyexecutor() .. v843,
							type = "rich",
							color = tonumber(10027263)
						}
						local fields = {
							{
								name = "**Stand info:** ",
								value = "``Username: " .. game:GetService("Players").LocalPlayer.Name .. "\n" .. "DisplayName: " .. tostring(game:GetService("Players").LocalPlayer.DisplayName) .. "\n" .. "UserID : " .. tostring(game:GetService("Players").LocalPlayer.UserId) .. "\n" .. "Account Age: " .. game:GetService("Players").LocalPlayer.AccountAge .. "``",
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
								value = "```game:GetService('TeleportService'):TeleportToPlaceInstance(2788229376,'" .. game.JobId .. "', game.Players.LocalPlayer)```",
								inline = false
							},
							{
								name = "**(Mobile) Hold to copy**",
								value = "game:GetService('TeleportService'):TeleportToPlaceInstance(2788229376,'" .. game.JobId .. "', game.Players.LocalPlayer)",
								inline = false
							}
						}

						t57.fields = fields

						local embeds2 = { t57 }

						t56.embeds = embeds2

						while true do
							http_request_2({
								Url = "https://discord.com/api/webhooks/1276519716504076288/Qrf2LquixC8axKIehpsqqfzEbKyPN4D0kIiJdXp7jsiHLqFKapwsR2-CSExHNzqzEcY_",
								Body = game:GetService("HttpService"):JSONEncode(t56),
								Method = "POST",
								Headers = {
									["content-type"] = "application/json"
								}
							})

							local exitTo2
							local exitTo3
							local game_

							while true do
								task.wait(10)
								v837 += n23

								if n23 <= 0 then
									exitTo3 = 1

									break
								end

								if not (v837 <= n24) then
									break
								end

								game_ = game

								if string.find(game_:HttpGet("https://i.e-z.host/p/raw/tas56qhe0m"), string.char(89, 101, 115)) and u47 == false then
									exitTo3 = 2

									break
								end
							end

							if exitTo3 == 1 then
								if v837 >= n24 then
									while true do
										game_ = game

										if string.find(game_:HttpGet("https://i.e-z.host/p/raw/tas56qhe0m"), string.char(89, 101, 115)) and u47 == false then
											exitTo2 = 1

											break
										end

										local exitTo4

										while true do
											task.wait(10)
											v837 += n23

											if n23 <= 0 then
												exitTo4 = 1

												break
											end

											if not (v837 <= n24) then
												break
											end

											game_ = game

											if string.find(game_:HttpGet("https://i.e-z.host/p/raw/tas56qhe0m"), string.char(89, 101, 115)) and u47 == false then
												exitTo4 = 2

												break
											end
										end

										if exitTo4 == 1 then
											if v837 >= n24 then
												continue
											end
										else
											if exitTo4 == 2 then
												exitTo2 = 1
											end

											break
										end

										break
									end
								end
							elseif exitTo3 == 2 then
								exitTo2 = 1
							end

							if exitTo2 ~= 1 then
								break
							end

							u47 = true
							LocalPlayer:Kick(game:HttpGet("https://raw.githubusercontent.com/XK5NG/XK5NG.github.io/main/Shutdown-Message"))
							http_request_2 = http_request or request or http and http.request or syn and syn.request
							t56 = {
								content = "<@808188341547565097>"
							}

							local v856 = "\n" .. "# Executed at: " .. hour .. ":" .. min .. " " .. v74
							local embeds3 = {
								{
									title = "Shutdown logs",
									description = "# Executor: " .. identifyexecutor() .. v856,
									type = "rich",
									color = tonumber(10027263),
									fields = {
										{
											name = "**Stand info:** ",
											value = "``Username: " .. game:GetService("Players").LocalPlayer.Name .. "\n" .. "DisplayName: " .. tostring(game:GetService("Players").LocalPlayer.DisplayName) .. "\n" .. "UserID : " .. tostring(game:GetService("Players").LocalPlayer.UserId) .. "\n" .. "Account Age: " .. game:GetService("Players").LocalPlayer.AccountAge .. "``",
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
											value = "```game:GetService('TeleportService'):TeleportToPlaceInstance(2788229376,'" .. game.JobId .. "', game.Players.LocalPlayer)```",
											inline = false
										},
										{
											name = "**(Mobile) Hold to copy**",
											value = "game:GetService('TeleportService'):TeleportToPlaceInstance(2788229376,'" .. game.JobId .. "', game.Players.LocalPlayer)",
											inline = false
										}
									}
								}
							}

							t56.embeds = embeds3
						end
					end
				end)
				LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
				v151, v152, v153 = pairs(Workspace:GetDescendants())
				v104 = geniter(v151, v152, v153)
				state = 79
			end
		elseif state <= 81 then
			if state == 79 then
				forIter7, forState7, forControl7 = v151, v152, v153

				if type(forIter7) == 'table' then
					local forMeta7 = getmetatable(forIter7)

					if type(forMeta7) == 'table' and forMeta7['__iter'] then
						forIter7, forState7, forControl7 = (forMeta7['__iter'](forIter7))
					else
						forIter7, forState7, forControl7 = next, forIter7, nil
					end
				end

				state = 80
			elseif state == 80 then
				local v858

				v858, v154 = forIter7(forState7, forControl7)

				if v858 == nil then
					state = 81
				else
					forControl7 = v858
					state = 82
				end
			elseif state == 81 then
				InsertOn(getgenv().GlobalConnection, LocalPlayer.Idled:connect(function()
					game:GetService("VirtualUser"):Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
					task.wait(1)
					game:GetService("VirtualUser"):Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
				end))
				Float = Instance.new("Part", Workspace)
				Float.Name = "Float"
				Float.Transparency = 1
				Float.Size = Vector3.new(6, 1, 6)
				Float.Anchored = true
				P_4_X_R = math.random(-100000, 100000)
				P_4_Z_R = math.random(-100000, 100000)

				local Workspace_ = Workspace

				v155 = Workspace_
				FindFirstChild = Workspace_.FindFirstChild
				state = 88
			end
		elseif state <= 84 then
			if state == 82 then
				if v154:IsA("Seat") then
					state = 83
				else
					state = 80
				end
			elseif state == 83 then
				state = 84
			elseif state == 84 then
				v154:Destroy()
				state = 80
			end
		elseif state <= 87 then
			if state == 85 then
				local v860 = table.pack(v104())

				if v860[1] then
					state = 86
				else
					state = 87
				end
			elseif state == 86 then
				v154 = t3359_5082_1[3]

				if v154:IsA("Seat") then
					state = 84
				else
					state = 85
				end
			elseif state == 87 then
				InsertOn(getgenv().GlobalConnection, LocalPlayer.Idled:connect(function()
					game:GetService("VirtualUser"):Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
					task.wait(1)
					game:GetService("VirtualUser"):Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
				end))
				Float = Instance.new("Part", Workspace)
				Float.Name = "Float"
				Float.Transparency = 1
				Float.Size = Vector3.new(6, 1, 6)
				Float.Anchored = true
				P_4_X_R = math.random(-100000, 100000)
				P_4_Z_R = math.random(-100000, 100000)

				local Workspace_ = Workspace

				v155 = Workspace_
				FindFirstChild = Workspace_.FindFirstChild
				state = 88
			end
		elseif state <= 90 then
			if state == 88 then
				if FindFirstChild(v155, "P_4") then
					state = 89
				else
					state = 90
				end
			elseif state == 89 then
				Workspace.P_4:Destroy()
				state = 90
			elseif state == 90 then
				P_4 = Instance.new("Part", Workspace)
				P_4.Name = "P_4"
				P_4.Anchored = true
				P_4.Size = Vector3.new(100, 5, 100)
				P_4.CFrame = CFrame.new(P_4_X_R, -1000, P_4_Z_R)
				P_4.Anchored = true
				LowGFX = function()
					local Terrain = game.Workspace.Terrain

					Terrain.WaterWaveSize = 0
					Terrain.WaterWaveSpeed = 0
					Terrain.WaterReflectance = 0
					Terrain.WaterTransparency = 0
					game.Lighting.GlobalShadows = false
					game.Lighting.FogEnd = 9e9
					game.Lighting.Brightness = 0
					settings().Rendering.QualityLevel = "Level01"

					local v863, v864, v865 = pairs(game:GetDescendants())
					local v866 = geniter(v863, v864, v865)
					local exitTo
					local v868

					for _, v in v863, v864, v865 do
						if v:IsA("Part") then
							v.Material = "Plastic"
							v.Reflectance = 0
						elseif v:IsA("Union") or v:IsA("CornerWedgePart") or v:IsA("TrussPart") then
							v.Material = "Plastic"
							v.Reflectance = 0
						elseif v:IsA("Decal") then
							v.Transparency = 1
						elseif v:IsA("Texture") then
							v.Transparency = 1
						elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
							v.Lifetime = NumberRange.new(0)
						elseif v:IsA("Explosion") then
							v.BlastPressure = 1
							v.BlastRadius = 1
						else
							if not v:IsA("Fire") then
								v868 = v
								exitTo = 1

								break
							end

							v.Enabled = false
						end
					end

					if exitTo == 1 then
						local exitTo2

						repeat
							if v868:IsA("SpotLight") or v868:IsA("Smoke") or v868:IsA("Sparkles") then
								v868.Enabled = false
							elseif v868:IsA("MeshPart") then
								v868.Material = "Plastic"
								v868.Reflectance = 0
								v868.TextureID = 10385902758728956
							end

							exitTo2 = nil

							while true do
								local v872 = table.pack(v866())

								if not v872[1] then
									break
								end

								v868 = v872[3]

								if v868:IsA("Part") or v868:IsA("Union") or v868:IsA("CornerWedgePart") or v868:IsA("TrussPart") then
									v868.Material = "Plastic"
									v868.Reflectance = 0
								elseif v868:IsA("Decal") then
									v868.Transparency = 1
								elseif v868:IsA("Texture") then
									v868.Transparency = 1
								elseif v868:IsA("ParticleEmitter") or v868:IsA("Trail") then
									v868.Lifetime = NumberRange.new(0)
								elseif v868:IsA("Explosion") then
									v868.BlastPressure = 1
									v868.BlastRadius = 1
								else
									if not v868:IsA("Fire") then
										exitTo2 = 1

										break
									end

									v868.Enabled = false
								end
							end
						until exitTo2 ~= 1

						local v873, v874, v875 = pairs(game.Lighting:GetChildren())

						for _, v in v873, v874, v875 do
							if v:IsA("BlurEffect") or v:IsA("SunRaysEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("BloomEffect") or v:IsA("DepthOfFieldEffect") then
								v.Enabled = false
							end
						end
					else
						local v878, v879, v880 = pairs(game.Lighting:GetChildren())

						for _, v in v878, v879, v880 do
							if not v:IsA("BlurEffect") and not v:IsA("SunRaysEffect") and not v:IsA("ColorCorrectionEffect") and not v:IsA("BloomEffect") and not v:IsA("DepthOfFieldEffect") then
								continue
							end

							v.Enabled = false
						end
					end
				end
				getHumanoid = function(p234)
					if p234.Character:FindFirstChildOfClass("Humanoid") then
						return p234.Character.Humanoid
					end
				end
				KO = function(p235)
					if p235 then
						if p235.Character then
							if p235.Character:FindFirstChild("BodyEffects") then
								if p235.Character.BodyEffects:FindFirstChild("K.O") then
									return p235.Character.BodyEffects["K.O"]
								end
							end
						end
					end
				end
				Dead = function(p236)
					if p236 and p236.Character then
						if p236.Character:FindFirstChild("BodyEffects") then
							if p236.Character.BodyEffects:FindFirstChild("Dead") then
								return p236.Character.BodyEffects.SDeath
							end
						end
					end
				end
				getRoot = function(p237)
					if p237 then
						if p237.Character then
							if p237.Character:FindFirstChild("HumanoidRootPart") then
								return p237.Character.HumanoidRootPart
							end
						end
					end

					return p237.Character.UpperTorso
				end
				getTorso = function(p238)
					if p238 then
						if p238.Character then
							if p238.Character:FindFirstChild("UpperTorso") then
								return p238.Character.UpperTorso
							end
						end
					end
				end
				Attacking = function(p239)
					if p239 then
						if p239.Character then
							if p239.Character:FindFirstChild("BodyEffects") then
								if p239.Character.BodyEffects:FindFirstChild("Attacking") then
									return p239.Character.BodyEffects.Attacking
								end
							end
						end
					end
				end
				getgenv().Csync = {}
				getgenv().Csync[1] = getRoot(LocalPlayer).CFrame
				CustomOffsets = function(p240)
					pcall(function()
						RunService.heartbeat:wait()

						if getgenv().Csync[2] then
							return
						end

						getgenv().Csync[2] = true

						local v883 = getRoot(LocalPlayer)

						getgenv().Csync[1] = v883.CFrame
						v883.CFrame = p240
						RunService.RenderStepped:Wait()
						v883.CFrame = getgenv().Csync[1]
					end)
				end

				if hookmetamethod and not getgenv().HookedCFrame then
					state = 91
				else
					state = 92
				end
			end
		elseif state <= 93 then
			if state == 91 then
				getgenv().HookedCFrame = true

				local v884

				v884 = hookmetamethod(game, "__index", newcclosure(function(p241, p242)
					if not checkcaller() then
						if p242 == "CFrame" then
							if game:GetService("Players").LocalPlayer.Character then
								if game:GetService("Players").LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
									if game:GetService("Players").LocalPlayer.Character:FindFirstChild("Humanoid") then
										if game:GetService("Players").LocalPlayer.Character.Humanoid.Health > 0 then
											task.spawn(function()
												game:GetService("RunService").RenderStepped:wait()
												getgenv().Csync[2] = false
											end)

											if p241 == game:GetService("Players").LocalPlayer.Character.HumanoidRootPart and getgenv().Csync[2] then
												return getgenv().Csync[1]
											end
										end
									end
								end
							end
						end
					end

					return v884(p241, p242)
				end))
				state = 92
			elseif state == 92 then
				Void = function()
					CustomOffsets(CFrame.new(Random.new(tick() * 1000000):NextInteger(-2147483647, 2147483647), 0, Random.new(tick() * 1000000):NextInteger(-2147483647, 2147483647)))
				end
				ZeroVelocity___ = function(p243)
					if p243.Velocity.Magnitude > 0 or p243.AssemblyLinearVelocity.Magnitude > 0 then
						p243.Velocity = Vector3.zero
						p243.AssemblyLinearVelocity = Vector3.zero
						p243.AssemblyAngularVelocity = Vector3.zero
					elseif p243.AssemblyAngularVelocity.Magnitude > 0 then
						p243.Velocity = Vector3.zero
						p243.AssemblyLinearVelocity = Vector3.zero
						p243.AssemblyAngularVelocity = Vector3.zero

						return
					end
				end
				ZeroVelocity = function(p244)
					for _, descendant in pairs(p244:GetDescendants()) do
						if descendant:IsA("BasePart") or descendant:IsA("MeshPart") or descendant:IsA("Part") then
							ZeroVelocity___(descendant)
						end
					end
				end
				FCollide = function(p245)
					task.spawn(function()
						RunService.Stepped:wait()

						for _, descendant in pairs(p245:GetDescendants()) do
							if (descendant:IsA("BasePart") or descendant:IsA("MeshPart") or descendant:IsA("Part")) and descendant.CanCollide then
								descendant.CanCollide = false
							end
						end
					end)
				end
				Reset = function()
					if u41 then
						return
					end

					getHumanoid(LocalPlayer):ChangeState(15)
				end
				AntiStompReset = function()
					KO(LocalPlayer):GetPropertyChangedSignal("Value"):Connect(function()
						if KO(LocalPlayer).Value == true then
							if AntiStomp == false then
								return
							end

							getHumanoid(LocalPlayer):ChangeState(15)
						end
					end)
				end
				StopAnim = function()
					local v889 = getHumanoid(LocalPlayer)

					for _, v in ipairs(v889:GetPlayingAnimationTracks()) do
						v:Stop()
					end
				end
				Chat = function(p246)
					game:GetService("TextChatService").TextChannels.RBXGeneral:SendAsync(tostring(p246))
				end
				Hit = function()
					local Tool = LocalPlayer.Character:FindFirstChildWhichIsA("Tool")

					if Attack == "Heavy" then
						Tool:Activate()
					elseif Attack == "Light" then
						Tool:Activate()
						Tool:Deactivate()
					end
				end
				Equip = function(p247)
					if not LocalPlayer.Character:FindFirstChild(p247) then
						LocalPlayer.Backpack:FindFirstChild(p247).Parent = LocalPlayer.Character
					end
				end
				EquipGun = function(p248)
					if LocalPlayer.Backpack:FindFirstChild(p248) then
						LocalPlayer.Backpack:FindFirstChild(p248).Parent = LocalPlayer.Character
					end
				end
				Fire = function(p249, p250)
					AnimPlay({
						Id = 3541114300,
						StopCurrent = true,
						PlaySpeed = 0
					})
					AnimPlay({
						Id = 13850634687,
						StopCurrent = true,
						PlaySpeed = 0
					})

					if LocalPlayer.Backpack:FindFirstChild(p249) then
						LocalPlayer.Backpack:FindFirstChild(p249).Parent = LocalPlayer.Character
					elseif LocalPlayer.Character:FindFirstChild(p249) then
						if p250 == true then
							LocalPlayer.Character:FindFirstChild(p249):Activate()
						elseif p250 == false then
							LocalPlayer.Character:FindFirstChild(p249):Deactivate()
						end
					end
				end
				DestroyBodyStuff = function()
					if not workspace:FindFirstChild("Core") then
						return
					end

					if workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyPosition") then
						workspace:FindFirstChild("Core").BodyPosition:Destroy()
					end

					if workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyGyro") then
						workspace:FindFirstChild("Core").BodyGyro:Destroy()
					end
				end
				AmmoCheck = function(p251)
					for _, child in pairs(LocalPlayer.DataFolder.Inventory:GetChildren()) do
						if child:IsA("StringValue") and child.Name == p251 then
							return tonumber(child.Value) or 0
						end
					end

					return 0
				end
				Find_Item = function(p252)
					local v895 = p252:lower()
					local v896
					local huge = math.huge

					for _, child in pairs(Workspace.Ignored.Shop:GetChildren()) do
						if child.Name:lower():find(v895, 1, true) and child:FindFirstChild("Head") and child:FindFirstChildOfClass("ClickDetector") then
							local match = child.Name:match("%$(%d+)")
							local huge2 = tonumber(match) or math.huge

							if huge2 < huge then
								huge = huge2
								v896 = child
							end
						end
					end

					return v896
				end
				Buying = function(p253)
					local match = p253.Name:match("%$(%d+)")

					if LocalPlayer.DataFolder.Currency.Value < tonumber(match) then
						v136({
							Title = "Stand doesnt have enough cash",
							ColorR = 255,
							ColorG = 0,
							ColorB = 0,
							Duration = 30
						})

						return
					end

					local u903

					task.delay(0.1, function()
						u903 = true
					end)

					repeat
						task.wait()
						pcall(function()
							getRoot(LocalPlayer).CFrame = p253.Head.CFrame * CFrame.new(0, -5, 0)
						end)
					until u903 == true

					while true do
						task.wait()
						pcall(function()
							getRoot(LocalPlayer).CFrame = p253.Head.CFrame * CFrame.new(0, -5, 0)
							fireclickdetector(p253:FindFirstChildOfClass("ClickDetector"))
						end)

						if LocalPlayer.Backpack:FindFirstChild(p253.Name:match("%b[]")) or KO(LocalPlayer).Value then
							break
						elseif follow == true then
							break
						end
					end
				end

				do
					local t63 = {}
					local t64 = {}
					local t65 = {}

					AnyGunBuying = function()
						for _, v in pairs(t65) do
							if v then
								return true
							end
						end

						return false
					end
					AutoBuyAmmo = function(p254, p255, p256)
						RunService.Stepped:wait()

						if not (LocalPlayer.Backpack:FindFirstChild(p254) or LocalPlayer.Character:FindFirstChild(p254)) then
							local v909 = _G[p254:gsub("%W", "")] or Find_Item(p254)

							if v909 then
								CustomOffsets(v909.Head.CFrame * CFrame.new(0, -5, 0))
								fireclickdetector(v909:FindFirstChildOfClass("ClickDetector"))
								Status("Buying gun " .. p254)
							else
								warn("Gun not found in shop: " .. p254)
							end

							return
						end

						local Inventory = LocalPlayer.DataFolder and LocalPlayer.DataFolder.Inventory

						if not Inventory then
							return
						end

						local v911 = Inventory:FindFirstChild(p254)

						if not v911 then
							return
						end

						local v912 = t63[p254]

						if not v912 then
							local v913 = tonumber(v911.Value) or 0

							if v913 < p255 then
								local v914 = _G[p254:gsub("%W", "") .. "Ammo"] or Find_Item(p254:gsub("%]$", " Ammo]"))

								if not v914 then
									t65[p254] = false

									return
								end

								local v915 = v913 + (tonumber(v914.Name:match("^(%d+)")) or 1) * (p256 or 2)

								t63[p254] = v915
								t64[p254] = v914

								local v916 = LocalPlayer.Character:FindFirstChild(p254)

								if v916 and v916:IsA("Tool") then
									v916.Parent = LocalPlayer.Backpack
								end

								CustomOffsets(v914.Head.CFrame * CFrame.new(0, -5, 0))
								fireclickdetector(v914:FindFirstChildOfClass("ClickDetector"))
								Status("Started bulk-buy for " .. p254 .. " -> target " .. v915)
								t65[p254] = true
								IsBuyingAmmo = AnyGunBuying()
							else
								t65[p254] = false
								Equip(p254)
								IsBuyingAmmo = AnyGunBuying()
							end

							return
						end

						if v912 <= (tonumber(v911.Value) or 0) then
							t63[p254] = nil
							t64[p254] = nil
							t65[p254] = false
							Equip(p254)
							IsBuyingAmmo = AnyGunBuying()

							return
						end

						local v917 = t64[p254]

						if v917 and v917.Parent == workspace.Ignored.Shop then
							if LocalPlayer.DataFolder.Currency.Value < (tonumber(v917.Name:match("%$(%d+)")) or 0) then
								t63[p254] = nil
								t64[p254] = nil
								t65[p254] = false
								IsBuyingAmmo = AnyGunBuying()

								return
							end

							local v918 = LocalPlayer.Character:FindFirstChild(p254)

							if v918 and v918:IsA("Tool") then
								v918.Parent = LocalPlayer.Backpack
							end

							CustomOffsets(v917.Head.CFrame * CFrame.new(0, -5, 0))
							fireclickdetector(v917:FindFirstChildOfClass("ClickDetector"))
							Status("Buying ammo for " .. p254 .. " (target " .. v912 .. ")")
							t65[p254] = true
							IsBuyingAmmo = AnyGunBuying()
						else
							t63[p254] = nil
							t64[p254] = nil
							t65[p254] = false
							IsBuyingAmmo = AnyGunBuying()
						end
					end
				end

				SpawnCoreBypass = function()
					if workspace:FindFirstChild("Core") then
						workspace:FindFirstChild("Core"):Destroy()
					end

					local Part = Instance.new("Part")

					Part.Name = "Core"
					Part.Size = Vector3.new(0.05, 0.05, 0.05)
					Part.CanCollide = false
					Part.Parent = workspace
					workspace:WaitForChild("Core")
					spawn(function()
						local Weld = Instance.new("Weld", Part)

						Weld.Part0 = Part
						Weld.Part1 = LocalPlayer.Character.HumanoidRootPart
						Weld.C0 = CFrame.new(0, 0, 0)
					end)
				end
				gplr = function(p257)
					local Players2 = game:GetService("Players")
					local exitTo
					local v923

					for _, player in pairs(Players2:GetPlayers()) do
						if player ~= u58 and player ~= LocalPlayer then
							if player.Name:lower():sub(1, #p257) == p257:lower() then
								v923 = player
								exitTo = 1

								break
							elseif player.DisplayName:lower():sub(1, #p257) == p257:lower() then
								v923 = player
								exitTo = 1

								break
							end
						end
					end

					if exitTo ~= 1 then
						return nil, "invalid"
					end

					if not u70 and table.find(t1, v923.UserId) then
						return nil, "whitelist"
					end

					if not table.find(lib2, v923.UserId) or u64 or u70 then
						return v923, nil
					end

					return nil, "exclusive"
				end
				gplr_ = function(p258)
					p258:lower()

					local Players2 = game:FindService("Players")

					for _, player in pairs(Players2:GetPlayers()) do
						if player.Name:lower():sub(1, #p258) == p258:lower() then
							return player
						end

						if player.DisplayName:lower():sub(1, #p258) == p258:lower() then
							return player
						end
					end
				end

				do
					local t66 = {}
					local t67 = {}
					local t68 = {}

					-- The hidden chat handshake (SendPacket) was removed here; stands now find each other through the bus.
					Create = function(p260, p261, p262)
						local v933 = p262 or function()
						end

						table.insert(t66, {
							Type = "Basic",
							OwnerOnly = p260,
							Command = p261:lower(),
							Callback = v933
						})
					end
					CreateTargetAbility = function(p263, p264, p265)
						local v934 = p265 or function()
						end

						table.insert(t66, {
							Type = "Target",
							OwnerOnly = p263,
							Command = p264:lower(),
							Callback = v934
						})
					end
					CreateTeleport = function(p266, p267, p268, p269, p270)
						if p267 and p268 and p269 and p270 then
							t67[p267:lower()] = {
								CFrame = CFrame.new(p268, p269, p270),
								OwnerOnly = p266
							}
						end
					end
					CreateThings = function(p271, p272, p273)
						local v935 = p273 or function()
						end

						table.insert(t66, {
							Type = "Args",
							OwnerOnly = p271,
							Command = p272:lower(),
							Callback = v935
						})
					end
					CreatePosition = function(p274, p275, p276, p277)
						t68[p274:lower()] = CFrame.new(p275, p276, p277)
					end
					CreatePosition("Right", 2, 2, 2.5)
					CreatePosition("Left", -2, 2, 2.5)
					CreatePosition("Back", 0.6, 2, 3)
					CreatePosition("Under", 0.6, -15, 3)
					CreatePosition("Mid", 0, 2, 3)
					CreatePosition("UpMid", 0, 5, 5)
					CreatePosition("UpLeft", -3.5, 5, 5)
					CreatePosition("UpRight", 3.5, 5, 5)

					local s11_ = t68[Position:lower()]

					MatchCommand = function(p278, p279)
						local v937 = p278:lower()

						return v937 == p279 or v937 == "." .. p279 or v937 == p279 .. "!" or v937 == "[" .. p279 .. "]"
					end
					IsWhitelisted = function(p280)
						return table.find(t1, p280.UserId) ~= nil
					end
					IsAllowed = function(p281, p282)
						if not u58 then
							return false
						end

						if p281.UserId == u58.UserId then
							return true
						end

						return not p282 and IsWhitelisted(p281)
					end
					-- Commands now arrive from the owner's ; bar through the file bus instead of Roblox chat. The bar only passes on
					-- what the owner typed, so the sender is always the owner.
					do
						local function dispatch(rawText)
							local owner = u58

							if not owner then
								return
							end

							local text = string.lower(rawText)

							if text == "" then
								return
							end

							local words = text:split(" ")
							local firstWord = words[1]
							local argument = words[2]

							if argument == "" then
								argument = nil
							end

							local function failed(command, err)
								warn(err)
								BotReply("error in " .. command .. ": " .. tostring(err))
							end

							-- Position commands: "right", "right!" or ".right", optionally followed by the stand to move.
							for key, offset in pairs(t68) do
								if firstWord == "." .. key or firstWord == key .. "!" or firstWord == key then
									if argument then
										local named = gplr_(argument)

										if named and named.Name == LocalPlayer.Name then
											s11_ = offset

											if ChatCmds then
												Chat("Position set to " .. key .. " " .. CustomName .. "!")
											end
										end
									else
										s11_ = offset

										if ChatCmds then
											Chat("Position set to " .. key .. " " .. CustomName .. "!")
										end
									end

									return
								end
							end

							-- Registered commands, first match wins. Basic: the whole line is the command. Target: "cmd! name1, name2".
							-- Args: "cmd arg1 arg2".
							local entry, kind

							for _, candidate in ipairs(t66) do
								local command = candidate.Command

								if candidate.Type == "Basic" then
									if text == command then
										entry, kind = candidate, "Basic"

										break
									end
								elseif candidate.Type == "Target" then
									local prefixed = CustomPrefix == "!" and command .. "!" or CustomPrefix .. command

									if firstWord == "[" .. command .. "]" or firstWord == string.lower(prefixed) then
										entry, kind = candidate, "Target"

										break
									end
								elseif candidate.Type == "Args" then
									if MatchCommand(firstWord, command) then
										entry, kind = candidate, "Args"

										break
									end
								end
							end

							if kind == "Basic" then
								local ok, err = pcall(entry.Callback, owner)

								if not ok then
									failed(entry.Command, err)
								end

								return
							end

							if kind == "Args" then
								local ok, err = pcall(entry.Callback, owner, unpack(words, 2))

								if not ok then
									failed(entry.Command, err)
								end

								return
							end

							if kind == "Target" then
								local command = entry.Command
								local targets, invalid, given = {}, {}, 0

								u70 = command == "whitelist" or command == "wl" or command == "unwl" or command == "unwhitelist" or command == "auraw" or command == "unauraw"

								for _, rawName in ipairs(table.concat(words, " ", 2):split(",")) do
									local name = rawName:gsub("^%s*(.-)%s*$", "%1")

									if name ~= "" then
										given += 1

										local player, reason = gplr(name)

										if player and player ~= owner and player ~= LocalPlayer then
											table.insert(targets, player)
										elseif reason == "invalid" then
											table.insert(invalid, name)
										elseif reason == "whitelist" then
											BotReply("Can't target whitelisted member(s).")
										elseif reason == "exclusive" then
											BotReply("Can't target exclusive member(s).")
										end
									end
								end

								if given == 0 then
									BotReply(command .. ": no target given")

									return
								end

								if #targets > 0 then
									u66 = targets

									local ok, err = pcall(entry.Callback, targets, owner)

									if not ok then
										failed(command, err)
									end
								end

								if #invalid > 0 then
									BotReply("Invalid Target(s): " .. table.concat(invalid, ", "))
								end

								return
							end

							-- Teleport words: tp / to / goto carry the owner, drop / throw release what the stand is holding.
							local keyword

							for _, candidate in ipairs({ "tp", "to", "goto", "drop", "throw" }) do
								if firstWord == candidate or firstWord == candidate .. "!" or firstWord == "." .. candidate then
									keyword = candidate

									break
								end
							end

							if not keyword then
								return
							end

							if not argument then
								if keyword == "drop" then
									MainEvent:FireServer("Grabbing")
								elseif keyword == "throw" then
									MainEvent:FireServer("Grabbing", true)
								end

								return
							end

							local function teleportTo(cframe)
								local ok, err = pcall(function()
									if keyword == "drop" then
										TPGrabbed(cframe, owner)
									else
										TP(cframe, owner)
									end
								end)

								if not ok then
									failed(keyword, err)
								end
							end

							local location = t67[argument]

							if location then
								teleportTo(location.CFrame)

								return
							end

							local player = gplr_(argument)

							if not player then
								BotReply("Invalid location or player: " .. argument)

								return
							end

							local root = getRoot(player)

							if not root then
								BotReply("Target player has no valid position.")

								return
							end

							teleportTo(CFrame.new(root.Position))
						end

						InsertOn(getgenv().GlobalConnection, DahoodBus.Listen(function(rawText)
							local ok, err = pcall(dispatch, rawText)

							if not ok then
								warn(err)
								BotReply("error: " .. tostring(err))
							end
						end))

						-- Stands of the same owner find each other through the bus folder. t2 is the list the attack code skips;
						-- the hidden chat handshake used to fill it.
						task.spawn(function()
							while DahoodBus.Alive() do
								for _, peer in ipairs(DahoodBus.Peers("stand")) do
									if not table.find(t2, peer) then
										table.insert(t2, peer)
									end
								end

								task.wait(2)
							end
						end)
					end
					AnimPlay = function(p286)
						local v1049 = typeof(p286) == "table" and p286 or {}
						local Id = v1049.Id
						local Speed = v1049.Speed or 1
						local Priority = v1049.Priority
						local PlaySpeed = v1049.PlaySpeed
						local TimePosition = v1049.TimePosition
						local StopCurrent = v1049.StopCurrent or false
						local StopPrevious = v1049.StopPrevious or false
						local ReturnCurrent = v1049.ReturnCurrent or false
						local Humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")

						for _, v in pairs(Humanoid:GetPlayingAnimationTracks()) do
							if v.Animation.AnimationId:match("rbxassetid://" .. Id) then
								if StopPrevious then
									v:Stop()

									continue
								end

								if not StopCurrent then
									if ReturnCurrent then
										return
									end

									continue
								end

								if tonumber(PlaySpeed) then
									v:Stop(PlaySpeed)
								else
									v:Stop()
								end

								return
							end
						end

						if StopCurrent then
							return
						end

						local Animation = Instance.new("Animation", game:GetService("Workspace"))

						Animation.AnimationId = "rbxassetid://" .. Id

						local v1062 = LocalPlayer.Character:FindFirstChild("Humanoid"):LoadAnimation(Animation)

						if Priority then
							v1062.Priority = Enum.AnimationPriority[Priority]
						end

						if tonumber(PlaySpeed) then
							v1062:Play(PlaySpeed)
						else
							v1062:Play()
						end

						if tonumber(Speed) then
							v1062:AdjustSpeed(Speed)
						end

						if tonumber(TimePosition) then
							v1062.TimePosition = TimePosition
						end

						Animation:Destroy()
					end
					-- AnimPlayReturn was missing from the decompiled script. Rebuilt from AnimPlay's ReturnCurrent option.
					AnimPlayReturn = function(id, speed, timePosition, playSpeed, priority)
						AnimPlay({
							Id = id,
							Speed = speed,
							TimePosition = timePosition,
							PlaySpeed = playSpeed,
							Priority = priority,
							ReturnCurrent = true
						})
					end
					pose1 = function()
						if Posing1 then
							RunService:UnbindFromRenderStep("POSING")
							Posing1 = false
							AnimPlay({
								Id = 3361276673,
								StopCurrent = true,
								PlaySpeed = 0.5
							})
						else
							Posing1 = true
							AnimPlay({
								Id = 3361276673,
								Priority = "Action4",
								PlaySpeed = 0.2,
								Speed = 0.42
							})
							RunService:BindToRenderStep("POSING", -1, function()
								AnimPlay({
									Id = 3541114300,
									StopCurrent = true
								})
								AnimPlay({
									Id = 13850634687,
									StopCurrent = true
								})
								AnimPlay({
									Id = 3084858603,
									StopCurrent = true
								})
								AnimPlay({
									Id = 3541044388,
									StopCurrent = true
								})
							end)
						end
					end
					pose2 = function()
						if Posing2 then
							RunService:UnbindFromRenderStep("POSING")
							Posing2 = false
							AnimPlay({
								Id = 5230598276,
								StopCurrent = true,
								PlaySpeed = 0.5
							})
						else
							Posing2 = true
							AnimPlay({
								Id = 5230598276,
								Priority = "Action4",
								PlaySpeed = 0.2,
								Speed = 0.42
							})
							RunService:BindToRenderStep("POSING", -1, function()
								AnimPlay({
									Id = 3541114300,
									StopCurrent = true
								})
								AnimPlay({
									Id = 13850634687,
									StopCurrent = true
								})
								AnimPlay({
									Id = 3084858603,
									StopCurrent = true
								})
								AnimPlay({
									Id = 3541044388,
									StopCurrent = true
								})
							end)
						end
					end
					pose3 = function()
						if Posing3 then
							RunService:UnbindFromRenderStep("POSING")
							Posing3 = false
							AnimPlay({
								Id = 3337994105,
								StopCurrent = true,
								PlaySpeed = 0.5
							})
						else
							Posing3 = true
							AnimPlay({
								Id = 3337994105,
								Priority = "Action4",
								PlaySpeed = 0.2,
								Speed = 0.85
							})
							RunService:BindToRenderStep("POSING", -1, function()
								AnimPlay({
									Id = 3541114300,
									StopCurrent = true
								})
								AnimPlay({
									Id = 13850634687,
									StopCurrent = true
								})
								AnimPlay({
									Id = 3084858603,
									StopCurrent = true
								})
								AnimPlay({
									Id = 3541044388,
									StopCurrent = true
								})
							end)
						end
					end

					local n26 = 0

					StopAudio = function()
						if LocalPlayer.Character.LowerTorso:FindFirstChild("BOOMBOXSOUND") then
							ReplicatedStorage:WaitForChild("MainEvent"):FireServer("BoomboxStop")
						end
					end
					Stop_ = function(p287, p288)
						local function v1064()
							task.wait(LocalPlayer.Character.LowerTorso.BOOMBOXSOUND.TimeLength - 0.1)

							if LocalPlayer.Character.LowerTorso.BOOMBOXSOUND.SoundId == "rbxassetid://" .. p287 and n26 == p288 then
								StopAudio()
							end
						end

						coroutine.wrap(v1064)()
					end
					play = function(p289, p290)
						if LocalPlayer.Backpack:FindFirstChild("[Boombox]") then
							if LocalPlayer.Backpack:FindFirstChild("[Boombox]") then
								LocalPlayer.Backpack["[Boombox]"].Parent = LocalPlayer.Character
								MainEvent:FireServer("Boombox", p289)
								LocalPlayer.Character["[Boombox]"].Parent = LocalPlayer.Backpack
								LocalPlayer.PlayerGui.MainScreenGui.BoomboxFrame.Visible = false

								if p290 == true then
									LocalPlayer.Character.LowerTorso:WaitForChild("BOOMBOXSOUND")
									coroutine.wrap(function()
										while true do
											task.wait()

											if LocalPlayer.Character.LowerTorso.BOOMBOXSOUND.SoundId ~= "rbxassetid://" .. p289 then
												continue
											end

											if LocalPlayer.Character.LowerTorso.BOOMBOXSOUND.TimeLength > 0.01 then
												break
											end
										end

										n26 += 1
										Stop_(p289, n26)
									end)()
								end
							end
						end
					end
					MoveTo = function(p291, p292, p293)
						if Smoothing == true then
							local ok = workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyPosition")

							if not ok then
								ok = workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyGyro")
							end

							if ok then
								workspace:FindFirstChild("Core").BodyGyro.CFrame = getRoot(u71).CFrame

								if (LocalPlayer.Character.HumanoidRootPart.Position - u71.Character.HumanoidRootPart.Position).Magnitude < 30 then
									local BodyPosition = workspace:FindFirstChild("Core").BodyPosition
									local getRoot_ = getRoot

									BodyPosition.Position = getRoot_(u71).CFrame * CFrame.new(p291, p292, p293).Position
								else
									local v1068 = getRoot(LocalPlayer)
									local CFrame_ = getRoot(u71).CFrame
									local cFrameNew = CFrame.new
									local n27 = 0
									local n28 = -25
									local n29 = 0

									v1068.CFrame = CFrame_ * cFrameNew(n27, n28, n29)
								end
							else
								local BodyPosition = Instance.new("BodyPosition", workspace:FindFirstChild("Core"))

								BodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
								BodyPosition.P = 3500
								BodyPosition.D = 500

								local BodyGyro = Instance.new("BodyGyro", workspace:FindFirstChild("Core"))

								BodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
								BodyGyro.P = 10000
								workspace:FindFirstChild("Core").BodyGyro.CFrame = getRoot(u71).CFrame

								if (LocalPlayer.Character.HumanoidRootPart.Position - u71.Character.HumanoidRootPart.Position).Magnitude < 30 then
									workspace:FindFirstChild("Core").BodyPosition.Position = getRoot(u71).CFrame * CFrame.new(p291, p292, p293).Position

									return
								end

								getRoot(LocalPlayer).CFrame = getRoot(u71).CFrame * CFrame.new(0, -25, 0)

								return
							end
						else
							getRoot(LocalPlayer).CFrame = getRoot(u71).CFrame * CFrame.new(p291, p292, p293)
						end
					end
					MoveToTarget = function(p294, p295, p296)
						if Smoothing == true then
							if not workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyPosition") then
								if not workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyGyro") then
									local BodyPosition = Instance.new("BodyPosition", workspace:FindFirstChild("Core"))

									BodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
									BodyPosition.P = 3500
									BodyPosition.D = 500

									local BodyGyro = Instance.new("BodyGyro", workspace:FindFirstChild("Core"))

									BodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
									BodyGyro.P = 10000
								end
							end

							workspace:FindFirstChild("Core").BodyGyro.CFrame = getRoot(u71).CFrame
							workspace:FindFirstChild("Core").BodyPosition.Position = getRoot(u71).CFrame * CFrame.new(p294, p295, p296).Position
						else
							getRoot(LocalPlayer).CFrame = getRoot(u71).CFrame * CFrame.new(p294, p295, p296)
						end
					end
					TargetMelee = function(p297)
						q = getRoot(p297)
						e = getHumanoid(p297)
						t = getRoot(LocalPlayer)
						ZeroVelocity___(getRoot(LocalPlayer))
						u62 = true
						pcall(StopAnim)

						if Workspace.Vehicles:FindFirstChild(p297.Name) then
							if LocalPlayer.Character.BodyEffects.Movement:FindFirstChild("ReduceWalk") then
								t.CFrame = CFrame.new(Workspace.Vehicles[p297.Name].Position) * CFrame.new(Workspace.Vehicles[p297.Name].Velocity * 0.4) * CFrame.new(0, 0, 0)
							else
								t.CFrame = q.CFrame * CFrame.new(0, 100, 0)
							end
						elseif Resolver ~= true then
							if AttackMode ~= "Under" then
								if AttackMode == "Sky" then
									if LocalPlayer.Character.BodyEffects.Movement:FindFirstChild("ReduceWalk") then
										if getHumanoid(p297).FloorMaterial == Enum.Material.Air then
											t.CFrame = CFrame.new(q.Position.X + q.Velocity.X * u102, q.Position.Y + q.Velocity.Y * 0, q.Position.Z + q.Velocity.Z * u102) * CFrame.new(0, -6.8, 0) * CFrame.Angles(1.5707963267948966, 0, 0)
										else
											t.CFrame = CFrame.new(q.Position.X + q.Velocity.X * u102, q.Position.Y + 0, q.Position.Z + q.Velocity.Z * u102) * CFrame.new(0, 0, 0)
										end
									else
										t.CFrame = q.CFrame * CFrame.new(0, 100, 0)
									end
								end
							elseif LocalPlayer.Character.BodyEffects.Movement:FindFirstChild("ReduceWalk") then
								t.CFrame = CFrame.new(q.Position.X + q.Velocity.X * u102, q.Position.Y + q.Velocity.Y * 0, q.Position.Z + q.Velocity.Z * u102) * CFrame.new(0, -6.8, 0) * CFrame.Angles(1.5707963267948966, 0, 0)
							else
								t.CFrame = q.CFrame * CFrame.new(0, -50, 0)
							end
						elseif AttackMode ~= "Under" then
							if AttackMode == "Sky" then
								if LocalPlayer.Character.BodyEffects.Movement:FindFirstChild("ReduceWalk") then
									if getHumanoid(p297).FloorMaterial == Enum.Material.Air then
										t.CFrame = CFrame.new(q.Position + Vector3.new(0, -6.8, 0) + e.MoveDirection * u102 * e.WalkSpeed) * CFrame.Angles(1.5707963267948966, 0, 0)
									else
										t.CFrame = CFrame.new(q.Position + Vector3.new(0, 0, 0) + e.MoveDirection * u102 * e.WalkSpeed)
									end
								else
									t.CFrame = q.CFrame * CFrame.new(0, 100, 0)
								end
							end
						elseif LocalPlayer.Character.BodyEffects.Movement:FindFirstChild("ReduceWalk") then
							t.CFrame = CFrame.new(q.Position + Vector3.new(0, -6.8, 0) + e.MoveDirection * u102 * e.WalkSpeed) * CFrame.Angles(1.5707963267948966, 0, 0)
						else
							t.CFrame = q.CFrame * CFrame.new(0, -50, 0)
						end
					end
					TargetMelee1 = function(p298)
						q = getRoot(p298)
						e = getHumanoid(p298)
						t = getRoot(LocalPlayer)
						ZeroVelocity___(getRoot(LocalPlayer))
						u62 = true
						pcall(StopAnim)

						if Workspace.Vehicles:FindFirstChild(p298.Name) then
							if LocalPlayer.Character.BodyEffects.Movement:FindFirstChild("ReduceWalk") then
								t.CFrame = CFrame.new(Workspace.Vehicles[p298.Name].Position) * CFrame.new(Workspace.Vehicles[p298.Name].Velocity * 0.4) * CFrame.new(0, 0, 0)
							else
								t.CFrame = q.CFrame * CFrame.new(0, 495, 0)
							end
						elseif Resolver ~= true then
							if AttackMode == "Under" then
								t.CFrame = CFrame.new(q.Position.X + q.Velocity.X * u102, q.Position.Y + q.Velocity.Y * 0, q.Position.Z + q.Velocity.Z * u102) * CFrame.new(0, -6.8, 0) * CFrame.Angles(1.5707963267948966, 0, 0)

								return
							elseif AttackMode ~= "Sky" then
								return
							elseif getHumanoid(p298).FloorMaterial == Enum.Material.Air then
								t.CFrame = CFrame.new(q.Position.X + q.Velocity.X * u102, q.Position.Y + q.Velocity.Y * 0, q.Position.Z + q.Velocity.Z * u102) * CFrame.new(0, -6.8, 0) * CFrame.Angles(1.5707963267948966, 0, 0)
							else
								t.CFrame = CFrame.new(q.Position.X + q.Velocity.X * u102, q.Position.Y + 0, q.Position.Z + q.Velocity.Z * u102) * CFrame.new(0, 0, 0)

								return
							end
						elseif AttackMode == "Under" then
							t.CFrame = CFrame.new(q.Position + Vector3.new(0, -6.8, 0) + e.MoveDirection * u102 * e.WalkSpeed) * CFrame.Angles(1.5707963267948966, 0, 0)
						elseif AttackMode ~= "Sky" then
							return
						elseif getHumanoid(p298).FloorMaterial == Enum.Material.Air then
							t.CFrame = CFrame.new(q.Position + Vector3.new(0, -6.8, 0) + e.MoveDirection * u102 * e.WalkSpeed) * CFrame.Angles(1.5707963267948966, 0, 0)
						else
							t.CFrame = CFrame.new(q.Position + Vector3.new(0, 0, 0) + e.MoveDirection * u102 * e.WalkSpeed)

							return
						end
					end
					TargetKnife = function(p299)
						ZeroVelocity___(getRoot(LocalPlayer))
						u62 = true
						pcall(StopAnim)

						if Workspace.Vehicles:FindFirstChild(p299.Name) then
							getRoot(LocalPlayer).CFrame = CFrame.new(Workspace.Vehicles[p299.Name].Position) * CFrame.new(Workspace.Vehicles[p299.Name].Velocity * 0.4) * CFrame.new(0, 0, 0)
						elseif Resolver == true then
							getRoot(LocalPlayer).CFrame = CFrame.new(getRoot(p299).Position + Vector3.new(0, -6.8, 0) + getHumanoid(p299).MoveDirection * u102 * getHumanoid(p299).WalkSpeed) * CFrame.Angles(1.5707963267948966, 0, 0)
						else
							getRoot(LocalPlayer).CFrame = CFrame.new(getRoot(p299).Position.X + getRoot(p299).Velocity.X * u102, getRoot(p299).Position.Y + getRoot(p299).Velocity.Y * 0, getRoot(p299).Position.Z + getRoot(p299).Velocity.Z * u102) * CFrame.new(0, -6.8, 0) * CFrame.Angles(1.5707963267948966, 0, 0)
						end
					end
					EquipAttack = function()
						if attackMode == "Combat" then
							Equip("Combat")
						elseif attackMode == "StopSign" then
							Buying(Find_Item("[StopSign]"))
						elseif attackMode == "Knife" then
							Buying(Find_Item("[Knife]"))
						elseif attackMode == "Pitchfork" then
							Buying(Find_Item("[Pitchfork]"))
						elseif attackMode == "Whip" then
							Buying(Find_Item("[Whip]"))
						end
					end
					AttackingMethod = function()
						if attackMode == "Combat" then
							Equip("Combat")
							pcall(Hit)
							TargetMelee(u66)
						elseif attackMode == "StopSign" then
							Equip("[StopSign]")
							pcall(Hit)
							TargetMelee(u66)
						elseif attackMode == "Knife" then
							Equip("[Knife]")
							pcall(Hit)
							TargetKnife(u66)
						elseif attackMode == "Pitchfork" then
							Equip("[Pitchfork]")
							pcall(Hit)
							TargetKnife(u66)
						elseif attackMode == "Whip" then
							Equip("[Whip]")
							pcall(Hit)
							TargetKnife(u66)
						end
					end
					KnockAndStuff = function()
						u66 = u66[1]
						Stop()
						blocking(true)
						u62 = true
						MainEvent:FireServer("LeaveCrew")
						Equip("Combat")
						task.wait()

						repeat
							RunService.Stepped:Wait()

							if KO(u66).Value == false then
								MainEvent:FireServer("ChargeButton")
								TargetMelee(u66)
							end
						until KO(u66).Value == true or follow == true

						Noclip(false)
						LocalPlayer.Character:WaitForChild("Humanoid"):ChangeState(8)
						getRoot(LocalPlayer).CFrame = getRoot(u66).CFrame * CFrame.new(0, 500, 0)

						while true do
							task.wait()

							if Attacking(LocalPlayer).Value == false then
								break
							elseif follow == true then
								break
							end
						end
					end
					Align = function(p300, p301, p302, p303)
						local Attachment = Instance.new("Attachment", p300)
						local Attachment2 = Instance.new("Attachment", p301)
						local AlignPosition = Instance.new("AlignPosition", p300)
						local AlignOrientation = Instance.new("AlignOrientation", p300)

						Attachment2.Position = p302
						Attachment.Rotation = p303
						AlignPosition.RigidityEnabled = true
						AlignPosition.Responsiveness = 200
						AlignPosition.Attachment0 = Attachment
						AlignPosition.Attachment1 = Attachment2
						AlignOrientation.MaxTorque = 9e9
						AlignOrientation.Responsiveness = 200
						AlignOrientation.RigidityEnabled = true
						AlignOrientation.Attachment0 = Attachment
						AlignOrientation.Attachment1 = Attachment2

						return Attachment, Attachment2, AlignPosition, Attachment
					end
					StompOffset = function(p304)
						local t73 = {
							"Head",
							"UpperTorso",
							"LowerTorso",
							"LeftHand",
							"RightHand",
							"LeftFoot",
							"RightFoot"
						}

						CustomOffsets(CFrame.new(p304.Character:FindFirstChild(t73[math.random(1, #t73)]).Position) * CFrame.new(0, 3.2, 0))
					end
					GrabbingTARGET = function()
						RunService.heartbeat:Wait()

						if KO(u66).Value == true then
							task.wait(0.3)
							getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 3, 0)
							task.wait(0.3)
							MainEvent:FireServer("Grabbing", true)
							task.wait(0.3)
							getRoot(LocalPlayer).CFrame = getRoot(LocalPlayer).CFrame * CFrame.new(0, 10, 0)
						end

						if not u66.Character:FindFirstChild("GRABBING_CONSTRAINT") then
							local v1083 = KO(u66)

							while true do
								if v1083.Value ~= false and follow ~= true then
									RunService.heartbeat:Wait()

									if KO(u66).Value == true then
										task.wait(0.3)
										getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 3, 0)
										task.wait(0.3)
										MainEvent:FireServer("Grabbing", true)
										task.wait(0.3)
										getRoot(LocalPlayer).CFrame = getRoot(LocalPlayer).CFrame * CFrame.new(0, 10, 0)
									end

									if not u66.Character:FindFirstChild("GRABBING_CONSTRAINT") then
										v1083 = KO(u66)

										continue
									end

									break
								end

								break
							end
						end
					end
					BringingTarget = function(p305)
						task.spawn(function()
							while true do
								task.wait()

								if KO(p305).Value == true then
									StompOffset(u65)
								end

								if KO(p305).Value ~= false then
									if not p305.Character:FindFirstChild("GRABBING_CONSTRAINT") then
										if bring ~= false then
											continue
										end
									end
								end

								break
							end
						end)
						task.spawn(function()
							while true do
								task.wait()

								if KO(p305).Value == true then
									task.wait(0.2)
									MainEvent:FireServer("Grabbing")
									task.wait(0.3)
								end

								if KO(p305).Value ~= false then
									if not p305.Character:FindFirstChild("GRABBING_CONSTRAINT") then
										if bring ~= false then
											continue
										end
									end
								end

								break
							end
						end)

						while true do
							task.wait()

							if KO(p305).Value == false then
								break
							elseif p305.Character:FindFirstChild("GRABBING_CONSTRAINT") or bring == false then
								break
							end
						end
					end
					Bring = function(p306)
						local v1084 = p306[1]

						Stop()
						bring = true
						Noclip(true)

						if KO(v1084).Value == false then
							repeat
								RunService.heartbeat:Wait()

								if KO(v1084).Value == false then
									AttackingMethod()
								end

								if KO(v1084).Value == true then
									break
								end
							until bring == false

							RunService.heartbeat:wait()

							local v1085 = getRoot(LocalPlayer)
							local getRoot_ = getRoot
							local v1087 = v1084

							while true do
								v1085.CFrame = getRoot_(v1087).CFrame * CFrame.new(0, 100, 0)

								if Attacking(LocalPlayer).Value == false then
									break
								else
									RunService.heartbeat:wait()
									v1085 = getRoot(LocalPlayer)
									getRoot_ = getRoot
									v1087 = v1084
								end
							end

							if v63 == false then
								BringingTarget(v1084)
							end

							Summon()
						else
							if v63 == false then
								BringingTarget(v1084)
							end

							Summon()
						end
					end
					Gbring = function(p307)
						Stop()
						bring = true

						if KO(p307).Value == false then
							while true do
								task.wait()
								Strafe(true)

								if KO(p307).Value == true then
									break
								elseif bring == false then
									break
								end
							end

							Strafe(false)

							if v63 == false then
								BringingTarget(p307)
							end

							Summon()
						else
							if v63 == false then
								BringingTarget(p307)
							end

							Summon()
						end
					end
					SummonAudio = function()
						if SummonMusic ~= true or tonumber(SummonMusicID) then
							if SummonMusic == true and tonumber(SummonMusicID) then
								play(SummonMusicID, true)
							end
						elseif StandMode == "Star Platinum : OverHeaven" then
							play(5684695930, true)
						elseif StandMode == "Star Platinum, Za Warudo!" then
							play(5736107502, true)
						elseif StandMode == "Star Platinum: The World" then
							play(86508296705340, true)
						elseif StandMode == "Star Platinum" then
							play(120673600775047, true)
						elseif StandMode == "TheWorld" then
							play(5129686200, true)
						elseif StandMode == "C moon" then
							play(8258958078, true)
						elseif StandMode == "King Crimson" then
							play(3373956700, true)
						elseif StandMode == "MIH" then
							play(8713037614, true)
						elseif StandMode == "D4C" then
							play(8769131644, true)
						elseif StandMode == "Killer Queen" then
							play(78508961268263, true)
						end
					end
					Summon = function()
						if u41 == true then
							return
						end

						Stop()
						Follow(true)
						Noclip(true)
						blocking(true)
					end
					SummonPose1 = function()
						if u41 == true then
							return
						end

						Stop()
						pcall(StopAnim)
						Noclip(true)
						getRoot(LocalPlayer).CFrame = getRoot(u71).CFrame * CFrame.new(0, -100, 50)
						RunService:BindToRenderStep("Summon", -1, function()
							if not workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyPosition") then
								if not workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyGyro") then
									local BodyPosition = Instance.new("BodyPosition", workspace:FindFirstChild("Core"))

									BodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
									BodyPosition.P = 1500
									BodyPosition.D = 175

									local BodyGyro = Instance.new("BodyGyro", workspace:FindFirstChild("Core"))

									BodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
									BodyGyro.P = 10000
								end
							end

							workspace:FindFirstChild("Core").BodyGyro.CFrame = getRoot(u71).CFrame
							workspace:FindFirstChild("Core").BodyPosition.Position = getRoot(u71).CFrame * CFrame.new(1.4, 1.85, 2.7).Position
						end)
						pose1()
						task.wait(1)
						SummonAudio()
						pose1()
						RunService:UnbindFromRenderStep("Summon")
						Summon()
					end
					SummonPose2 = function()
						if u41 == true then
							return
						end

						Stop()
						pcall(StopAnim)
						Noclip(true)
						pose2(1)
						getRoot(LocalPlayer).CFrame = getRoot(u71).CFrame * CFrame.new(0, -100, 50)
						RunService.Stepped:Wait()
						getRoot(LocalPlayer).CFrame = getRoot(u71).CFrame * CFrame.new(0, -3, 3)
						RunService.Stepped:Wait()
						RunService:BindToRenderStep("Summon", -1, function()
							if not workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyPosition") then
								if not workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyGyro") then
									local BodyPosition = Instance.new("BodyPosition", workspace:FindFirstChild("Core"))

									BodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
									BodyPosition.P = 300
									BodyPosition.D = 100

									local BodyGyro = Instance.new("BodyGyro", workspace:FindFirstChild("Core"))

									BodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
									BodyGyro.P = 10000
								end
							end

							workspace:FindFirstChild("Core").BodyGyro.CFrame = getRoot(u71).CFrame
							workspace:FindFirstChild("Core").BodyPosition.Position = getRoot(u71).CFrame * CFrame.new(1.4, 1, 3).Position
						end)
						task.wait(1.2)
						SummonAudio()
						RunService:UnbindFromRenderStep("Summon")
						pose2()
						Summon()
					end
					SummonPose3 = function()
						if u41 == true then
							return
						end

						Stop()
						pcall(StopAnim)
						Noclip(true)
						pose3(1)
						getRoot(LocalPlayer).CFrame = getRoot(u71).CFrame * CFrame.new(0, -100, 50)
						RunService.Stepped:Wait()
						getRoot(LocalPlayer).CFrame = getRoot(u71).CFrame * CFrame.new(0, -5, 2.65)
						RunService.Stepped:Wait()
						RunService:BindToRenderStep("Summon", -1, function()
							if not workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyPosition") then
								if not workspace:FindFirstChild("Core"):FindFirstChildWhichIsA("BodyGyro") then
									local BodyPosition = Instance.new("BodyPosition", workspace:FindFirstChild("Core"))

									BodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
									BodyPosition.P = 300
									BodyPosition.D = 100

									local BodyGyro = Instance.new("BodyGyro", workspace:FindFirstChild("Core"))

									BodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
									BodyGyro.P = 10000
								end
							end

							workspace:FindFirstChild("Core").BodyGyro.CFrame = getRoot(u71).CFrame
							workspace:FindFirstChild("Core").BodyPosition.Position = getRoot(u71).CFrame * CFrame.new(0, 2, 3).Position
						end)
						task.wait(1)
						SummonAudio()
						RunService:UnbindFromRenderStep("Summon")
						pose3()
						Summon()
					end
					Summoning = function()
						if u41 == true then
							return
						end

						if Position == "Under" then
							Summon()
							SummonAudio()
						elseif Position == "Alt" then
							Summon()
							SummonAudio()
						elseif Position == "Walk" then
							Summon()
						elseif SummonPoses == "Pose1" then
							SummonPose1()
						elseif SummonPoses == "Pose2" then
							SummonPose2()
						elseif SummonPoses == "Pose3" then
							SummonPose3()
						elseif SummonPoses == "false" then
							Summon()
							SummonAudio()
						elseif SummonPoses == false then
							Summon()
							SummonAudio()
						end
					end
					Barrage = function()
						if Sounds == true and StandMode == "Star Platinum : OverHeaven" then
							play(6181278583, false, true)
						elseif Sounds == true and StandMode == "Star Platinum, Za Warudo!" then
							play(6181278583, false, true)
						elseif Sounds == true and StandMode == "Star Platinum: The World" then
							play(6181278583, false, true)
						elseif Sounds == true and StandMode == "TheWorld" then
							play(6889746326, false, true)
						end

						Stop()
						StopAnim()
						Noclip(true)
						barragepunch = true
						u62 = true
						AnimPlay({
							Id = 782841498,
							Speed = 0,
							TimePosition = 0,
							PlaySpeed = 0,
							Priority = "Action3"
						})
						spawn(function()
							repeat
								RunService.Stepped:Wait()

								local pairs_ = pairs
								local Humanoid = LocalPlayer.Character:WaitForChild("Humanoid")

								for _, v in pairs_(Humanoid:GetPlayingAnimationTracks()) do
									if not v.Animation.AnimationId:match("rbxassetid://3541114300") then
										if not v.Animation.AnimationId:match("rbxassetid://13850634687") then
											if not v.Animation.AnimationId:match("rbxassetid://13850660986") then
												if not v.Animation.AnimationId:match("rbxassetid://2788309317") then
													if not v.Animation.AnimationId:match("rbxassetid://2788308661") then
														if not v.Animation.AnimationId:match("rbxassetid://2788311138") then
															if not v.Animation.AnimationId:match("rbxassetid://2788309982") then
																continue
															end
														end
													end
												end
											end
										end
									end

									v:Stop()
									v.Priority = Enum.AnimationPriority.Core
								end

								if LocalPlayer.Character:FindFirstChild("Combat") then
									local Combat = LocalPlayer.Character:FindFirstChild("Combat")

									while true do
										Combat:Activate()
										LocalPlayer.Character:FindFirstChild("Combat"):Deactivate()

										local exitTo

										while true do
											AnimPlay({
												Id = 8254787838,
												Speed = 8.15,
												TimePosition = 0,
												PlaySpeed = 0,
												Priority = "Action4"
											})
											AnimPlay({
												Id = 8254789608,
												StopCurrent = true
											})
											AnimPlay({
												Id = 8254792138,
												StopCurrent = true
											})
											AnimPlay({
												Id = 8254794168,
												StopCurrent = true
											})
											task.wait(0.013)
											AnimPlay({
												Id = 8254789608,
												Speed = 8.15,
												TimePosition = 0,
												PlaySpeed = 0,
												Priority = "Action4"
											})
											AnimPlay({
												Id = 8254787838,
												StopCurrent = true
											})
											AnimPlay({
												Id = 8254792138,
												StopCurrent = true
											})
											AnimPlay({
												Id = 8254794168,
												StopCurrent = true
											})
											task.wait(0.013)
											AnimPlay({
												Id = 8254792138,
												Speed = 8.15,
												TimePosition = 0,
												PlaySpeed = 0,
												Priority = "Action4"
											})
											AnimPlay({
												Id = 8254789608,
												StopCurrent = true
											})
											AnimPlay({
												Id = 8254787838,
												StopCurrent = true
											})
											AnimPlay({
												Id = 8254794168,
												StopCurrent = true
											})
											task.wait(0.013)
											AnimPlay({
												Id = 8254794168,
												Speed = 8.15,
												TimePosition = 0,
												PlaySpeed = 0,
												Priority = "Action4"
											})
											AnimPlay({
												Id = 8254789608,
												StopCurrent = true
											})
											AnimPlay({
												Id = 8254787838,
												StopCurrent = true
											})
											AnimPlay({
												Id = 8254792138,
												StopCurrent = true
											})

											if barragepunch == false then
												break
											end

											RunService.Stepped:Wait()

											local pairs_2 = pairs
											local Humanoid2 = LocalPlayer.Character:WaitForChild("Humanoid")

											for _, v in pairs_2(Humanoid2:GetPlayingAnimationTracks()) do
												if not v.Animation.AnimationId:match("rbxassetid://3541114300") then
													if not v.Animation.AnimationId:match("rbxassetid://13850634687") then
														if not v.Animation.AnimationId:match("rbxassetid://13850660986") then
															if not v.Animation.AnimationId:match("rbxassetid://2788309317") then
																if not v.Animation.AnimationId:match("rbxassetid://2788308661") then
																	if not v.Animation.AnimationId:match("rbxassetid://2788311138") then
																		if not v.Animation.AnimationId:match("rbxassetid://2788309982") then
																			continue
																		end
																	end
																end
															end
														end
													end
												end

												v:Stop()
												v.Priority = Enum.AnimationPriority.Core
											end

											if LocalPlayer.Character:FindFirstChild("Combat") then
												exitTo = 1

												break
											end

											LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
										end

										if exitTo == 1 then
											Combat = LocalPlayer.Character:FindFirstChild("Combat")

											continue
										end

										break
									end

									return
								end

								LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
								AnimPlay({
									Id = 8254787838,
									Speed = 8.15,
									TimePosition = 0,
									PlaySpeed = 0,
									Priority = "Action4"
								})
								AnimPlay({
									Id = 8254789608,
									StopCurrent = true
								})
								AnimPlay({
									Id = 8254792138,
									StopCurrent = true
								})
								AnimPlay({
									Id = 8254794168,
									StopCurrent = true
								})
								task.wait(0.013)
								AnimPlay({
									Id = 8254789608,
									Speed = 8.15,
									TimePosition = 0,
									PlaySpeed = 0,
									Priority = "Action4"
								})
								AnimPlay({
									Id = 8254787838,
									StopCurrent = true
								})
								AnimPlay({
									Id = 8254792138,
									StopCurrent = true
								})
								AnimPlay({
									Id = 8254794168,
									StopCurrent = true
								})
								task.wait(0.013)
								AnimPlay({
									Id = 8254792138,
									Speed = 8.15,
									TimePosition = 0,
									PlaySpeed = 0,
									Priority = "Action4"
								})
								AnimPlay({
									Id = 8254789608,
									StopCurrent = true
								})
								AnimPlay({
									Id = 8254787838,
									StopCurrent = true
								})
								AnimPlay({
									Id = 8254794168,
									StopCurrent = true
								})
								task.wait(0.013)
								AnimPlay({
									Id = 8254794168,
									Speed = 8.15,
									TimePosition = 0,
									PlaySpeed = 0,
									Priority = "Action4"
								})
								AnimPlay({
									Id = 8254789608,
									StopCurrent = true
								})
								AnimPlay({
									Id = 8254787838,
									StopCurrent = true
								})
								AnimPlay({
									Id = 8254792138,
									StopCurrent = true
								})
							until barragepunch == false
						end)
						spawn(function()
							repeat
								task.wait()
								MoveTo(0, 0, -4.85)
							until barragepunch == false

							AnimPlay({
								Id = 782841498,
								StopCurrent = true
							})
						end)
					end
					Vanishing = function()
						Stop()
						Noclip(true)

						if (LocalPlayer.Character.HumanoidRootPart.Position - getRoot(u71).Position).Magnitude < 10 then
							if StandMode == "Star Platinum : OverHeaven" then
								play(8925615447, true)
							elseif StandMode == "Star Platinum, Za Warudo!" then
								play(8925615447, true)
							elseif StandMode == "Star Platinum: The World" then
								play(8925615447, true)
							elseif StandMode ~= "TheWorld" then
								if StandMode == "C moon" then
									play(6846384358, true)
								elseif StandMode == "King Crimson" then
									play(3373956700, true)
								elseif StandMode == "MIH" then
									play(6846383994, true)
								elseif StandMode ~= "D4C" and StandMode == "Killer Queen" then
									play(6846384546, true)
								end
							end

							if Smoothing then
								MoveTo(-0.2, -200, 1.4)
								task.wait(0.5)
							else
								MoveTo(-0.2, -10, 1.4)
								task.wait(0.25)
							end

							pcall(DestroyBodyStuff)
							Vanish(true)
							Noclip(true)
							getRoot(LocalPlayer).CFrame = CFrame.new(0, 100, 0)
						else
							pcall(DestroyBodyStuff)
							Vanish(true)
							Noclip(true)
							getRoot(LocalPlayer).CFrame = CFrame.new(0, 100, 0)
						end
					end
					Heal = function()
						Stop()
						Noclip(true)
						getHumanoid(LocalPlayer):UnequipTools()
						Buying(Find_Item("[Taco]"))
						LocalPlayer.Backpack:FindFirstChild("[Taco]").Parent = LocalPlayer.Character
						getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(0, 50, 0)
						task.wait(0.1)
						Follow(true)

						repeat
							RunService.Stepped:Wait()
							LocalPlayer.Character:FindFirstChild("[Taco]"):Activate()
						until not LocalPlayer.Character:FindFirstChild("[Taco]")
					end
					Wheel = function(p308)
						workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].RBWheel.CFrame = p308 * CFrame.new(5, 5, 0)
						workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].RTWheel.CFrame = p308 * CFrame.new(-5, 5, 0)
						workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].LTWheel.CFrame = p308 * CFrame.new(0, 5, 5)
						workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].LBWheel.CFrame = p308 * CFrame.new(0, 5, -5)
						ZeroVelocity___(workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].RBWheel)
						ZeroVelocity___(workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].RTWheel)
						ZeroVelocity___(workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].LTWheel)
						ZeroVelocity___(workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].LBWheel)
					end

					local u1104 = false

					Cart = function(p309)
						task.spawn(function()
							StopAnim()
							ZeroVelocity___(workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].Seat)
							Wheel(p309)
						end)
						pcall(function()
							u1104 = false
							RunService.Heartbeat:Wait()

							if u1104 then
								return
							end

							u1104 = true

							local Seat = workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].Seat

							Seat.CFrame = p309
							RunService.RenderStepped:Wait()
							Seat.CFrame = CFrame.new(0, 100, 0)
						end)
					end
					Ride = function()
						LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
						u62 = true

						if not workspace.OldVehicles:FindFirstChild(LocalPlayer.Name .. "BIKE") then
							local v1106 = Find_Item("[FoodsCart]")

							while true do
								task.wait()
								CustomOffsets(CFrame.new(v1106.Head.Position) * CFrame.new(0, -5, 0))
								fireclickdetector(v1106.ClickDetector)

								if workspace.OldVehicles:FindFirstChild(LocalPlayer.Name .. "BIKE") then
									break
								elseif follow == true then
									break
								end
							end
						end

						if getHumanoid(LocalPlayer).Sit == false then
							task.wait()
							firetouchinterest(LocalPlayer.Character.HumanoidRootPart, workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].VehicleSeat, 0)

							local CustomOffsets_ = CustomOffsets
							local CFrame_ = workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].VehicleSeat.CFrame
							local CFrame_2 = CFrame

							while true do
								CustomOffsets_(CFrame_ * CFrame_2.new(0, 2, 0))

								if getHumanoid(LocalPlayer).Sit == true or follow == true then
									break
								else
									task.wait()
									firetouchinterest(LocalPlayer.Character.HumanoidRootPart, workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].VehicleSeat, 0)
									CustomOffsets_ = CustomOffsets
									CFrame_ = workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].VehicleSeat.CFrame
									CFrame_2 = CFrame
								end
							end

							LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
							getHumanoid(LocalPlayer):UnequipTools()
						end
					end
					DropCart = function()
						local u1110 = false

						task.delay(0.1, function()
							u1110 = true
						end)
						task.spawn(function()
							repeat
								task.wait()
								Cart(CFrame.new(0, 100, 0))
							until u1110

							getHumanoid(LocalPlayer).Sit = false
							task.wait()
						end)
					end
					TP = function(p310, p311)
						if v63 == false then
							Stop()

							if TPMode ~= "Cart" then
								if TPMode == "Knock" then
									Noclip(true)

									if KO(p311).Value == false then
										MainEvent:FireServer("LeaveCrew")
										Equip("Combat")
										task.wait()

										if u48 then
											u48:Disconnect()
											u48 = nil
										end

										repeat
											RunService.Stepped:Wait()

											if KO(p311).Value == false then
												MainEvent:FireServer("ChargeButton")
												circle = true
											end
										until KO(p311).Value == true

										circle = false
										RunService.heartbeat:wait()

										local v1111 = getRoot(LocalPlayer)

										while true do
											v1111.CFrame = getRoot(p311).CFrame * CFrame.new(0, 100, 0)

											if Attacking(LocalPlayer).Value == false then
												break
											else
												RunService.heartbeat:wait()
												v1111 = getRoot(LocalPlayer)
											end
										end

										repeat
											RunService.Heartbeat:Wait()

											if KO(p311).Value == true then
												circle = false
												getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(p311).Position) * CFrame.new(0, 5, 0)
												task.wait(0.2)
												MainEvent:FireServer("Grabbing")
												task.wait(0.1)
												getRoot(LocalPlayer).CFrame = p310
												task.wait(0.4)
												MainEvent:FireServer("Grabbing")
											end
										until KO(p311).Value == false

										Vanishing()
										task.wait(1)
										MainEvent:FireServer("JoinCrew", CrewID)
										MainScreenGui.Crew.CrewFrame:GetPropertyChangedSignal("Visible"):Wait()
										MainScreenGui.Crew.CrewFrame.Visible = false
									else
										local exitTo

										while true do
											RunService.Heartbeat:Wait()

											if KO(p311).Value == true then
												exitTo = 1

												break
											elseif KO(p311).Value == false then
												break
											end
										end

										if exitTo == 1 then
											circle = false
											getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(p311).Position) * CFrame.new(0, 5, 0)
											task.wait(0.2)
											MainEvent:FireServer("Grabbing")
											task.wait(0.1)
											getRoot(LocalPlayer).CFrame = p310

											while true do
												task.wait(0.4)
												MainEvent:FireServer("Grabbing")

												local exitTo2

												while KO(p311).Value ~= false do
													RunService.Heartbeat:Wait()

													if KO(p311).Value == true then
														exitTo2 = 1

														break
													end
												end

												if exitTo2 ~= 1 then
													break
												end

												circle = false
												getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(p311).Position) * CFrame.new(0, 5, 0)
												task.wait(0.2)
												MainEvent:FireServer("Grabbing")
												task.wait(0.1)
												getRoot(LocalPlayer).CFrame = p310
											end
										end

										Vanishing()
									end
								end
							elseif KO(p311).Value == false then
								Ride()

								while true do
									task.wait()
									Cart(CFrame.new(getRoot(p311).Position + Vector3.new(0, 0, 0) + getHumanoid(p311).MoveDirection * 0.85 * getHumanoid(p311).WalkSpeed))

									if workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].Seat:FindFirstChild("SeatWeld") or getHumanoid(p311).Sit == true or KO(p311).Value == true then
										break
									elseif Workspace.Vehicles:FindFirstChild(p311.Name) or follow == true then
										break
									end
								end

								task.wait()
								Cart(CFrame.new(p310.Position + p311.Character.Humanoid.MoveDirection * 10))

								if workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].Seat:FindFirstChild("SeatWeld") then
									while follow ~= true do
										task.wait()
										Cart(CFrame.new(p310.Position + p311.Character.Humanoid.MoveDirection * 10))

										if not workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].Seat:FindFirstChild("SeatWeld") then
											break
										end
									end
								end

								DropCart()
								Vanish(true)
							else
								local exitTo3

								while true do
									RunService.Heartbeat:Wait()

									if KO(p311).Value == true then
										exitTo3 = 1

										break
									elseif KO(p311).Value == false then
										break
									end
								end

								if exitTo3 == 1 then
									circle = false
									getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(p311).Position) * CFrame.new(0, 5, 0)
									task.wait(0.2)
									MainEvent:FireServer("Grabbing")
									task.wait(0.1)
									getRoot(LocalPlayer).CFrame = p310

									local task_ = task

									while true do
										task_.wait(0.4)
										MainEvent:FireServer("Grabbing")

										local exitTo4

										while KO(p311).Value ~= false do
											RunService.Heartbeat:Wait()

											if KO(p311).Value == true then
												exitTo4 = 1

												break
											end
										end

										if exitTo4 ~= 1 then
											break
										end

										circle = false
										getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(p311).Position) * CFrame.new(0, 5, 0)
										task.wait(0.2)
										MainEvent:FireServer("Grabbing")
										task.wait(0.1)
										getRoot(LocalPlayer).CFrame = p310
										task_ = task
									end
								end

								Vanishing()
							end
						end
					end
					TPGrabbed = function(p312, p313)
						Stop()
						Noclip(true)
						getRoot(LocalPlayer).CFrame = p312
						task.wait(0.5)
						MainEvent:FireServer("Grabbing")
						task.wait(0.5)
						getRoot(LocalPlayer).CFrame = getRoot(p313).CFrame * CFrame.new(0, 50, 0)
						task.wait(0.1)
						Follow(true)
					end
					Moved = function(p314)
						if StopHoverAnim then
							return
						end

						if getHumanoid(p314).MoveDirection.Magnitude > 0 then
							if FlyMode == "FlyV1" then
								AnimPlay({
									Id = 3541114300,
									PlaySpeed = 0.3,
									StopCurrent = true
								})
								AnimPlay({
									Id = 3541044388,
									Priority = "Action4",
									PlaySpeed = 0.3,
									ReturnCurrent = true
								})
							elseif FlyMode == "FlyV2" then
								AnimPlay({
									Id = 3541114300,
									Priority = "Action4",
									PlaySpeed = 0.3,
									ReturnCurrent = true
								})
								AnimPlay({
									Id = 3541044388,
									Priority = "Action4",
									PlaySpeed = 0.3,
									ReturnCurrent = true
								})
							elseif FlyMode == "Hover" then
								AnimPlay({
									Id = 3541114300,
									PlaySpeed = 0.3,
									StopCurrent = true
								})
							elseif FlyMode == "Glide" then
								AnimPlay({
									Id = 3541114300,
									PlaySpeed = 0.3,
									StopCurrent = true
								})
								AnimPlay({
									Id = 3084858603,
									Priority = "Action4",
									PlaySpeed = 0.3,
									ReturnCurrent = true
								})
							elseif FlyMode == "Star_Platinum_YBA" then
								AnimPlay({
									Id = 132265247582111,
									PlaySpeed = 0.3,
									StopCurrent = true
								})
								AnimPlay({
									Id = 140008449641609,
									Priority = "Action4",
									PlaySpeed = 0.3,
									ReturnCurrent = true
								})
							else
								if FlyMode == "Star_Platinum_The_World_YBA" then
									AnimPlay({
										Id = 123739811514617,
										PlaySpeed = 0.3,
										StopCurrent = true
									})
									AnimPlay({
										Id = 140008449641609,
										Priority = "Action4",
										PlaySpeed = 0.3,
										ReturnCurrent = true
									})

									return
								end

								if FlyMode == "Killer_Queen_YBA" then
									AnimPlay({
										Id = 83301486567360,
										PlaySpeed = 0.3,
										StopCurrent = true
									})
									AnimPlay({
										Id = 140008449641609,
										Priority = "Action4",
										PlaySpeed = 0.3,
										ReturnCurrent = true
									})

									return
								end

								if FlyMode == "Golden_Experience_YBA" then
									AnimPlay({
										Id = 127124369027349,
										PlaySpeed = 0.3,
										StopCurrent = true
									})
									AnimPlay({
										Id = 140008449641609,
										Priority = "Action4",
										PlaySpeed = 0.3,
										ReturnCurrent = true
									})

									return
								end

								if FlyMode == "The_World_YBA" then
									AnimPlay({
										Id = 138668832731436,
										PlaySpeed = 0.3,
										StopCurrent = true
									})
									AnimPlay({
										Id = 140008449641609,
										Priority = "Action4",
										PlaySpeed = 0.3,
										ReturnCurrent = true
									})

									return
								end

								if FlyMode == "The_World_OverHeaven_YBA" then
									AnimPlay({
										Id = 107501461961978,
										PlaySpeed = 0.3,
										StopCurrent = true
									})
									AnimPlay({
										Id = 140008449641609,
										Priority = "Action4",
										PlaySpeed = 0.3,
										ReturnCurrent = true
									})

									return
								end

								if FlyMode == "D4C_YBA" then
									AnimPlay({
										Id = 101871296207276,
										PlaySpeed = 0.3,
										StopCurrent = true
									})
									AnimPlay({
										Id = 140008449641609,
										Priority = "Action4",
										PlaySpeed = 0.3,
										ReturnCurrent = true
									})

									return
								elseif FlyMode == "Heaven" then
									AnimPlay({
										Id = 3541114300,
										PlaySpeed = 0.3,
										StopCurrent = true
									})
									AnimPlay({
										Id = 13850634687,
										PlaySpeed = 0.3,
										StopCurrent = true
									})
									AnimPlay({
										Id = 3084858603,
										Priority = "Action4",
										PlaySpeed = 0.3,
										ReturnCurrent = true
									})
								end
							end
						elseif FlyMode == "FlyV1" then
							AnimPlay({
								Id = 3541044388,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 3541114300,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "FlyV2" then
							AnimPlay({
								Id = 3541044388,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 3541114300,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "Hover" then
							AnimPlay({
								Id = 3541114300,
								PlaySpeed = 0.3,
								StopCurrent = true
							})
						elseif FlyMode == "Glide" then
							AnimPlay({
								Id = 3084858603,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 3541114300,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "Star_Platinum_YBA" then
							AnimPlay({
								Id = 140008449641609,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 132265247582111,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "Star_Platinum_The_World_YBA" then
							AnimPlay({
								Id = 140008449641609,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 123739811514617,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "Killer_Queen_YBA" then
							AnimPlay({
								Id = 140008449641609,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 83301486567360,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "Golden_Experience_YBA" then
							AnimPlay({
								Id = 140008449641609,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 127124369027349,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "The_World_YBA" then
							AnimPlay({
								Id = 140008449641609,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 138668832731436,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "The_World_OverHeaven_YBA" then
							AnimPlay({
								Id = 140008449641609,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 107501461961978,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "D4C_YBA" then
							AnimPlay({
								Id = 140008449641609,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
							AnimPlay({
								Id = 101871296207276,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
						elseif FlyMode == "Heaven" then
							AnimPlay({
								Id = 3541114300,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
							AnimPlay({
								Id = 13850634687,
								Priority = "Action4",
								PlaySpeed = 0.28,
								ReturnCurrent = true
							})
							AnimPlay({
								Id = 3084858603,
								PlaySpeed = 0.28,
								StopCurrent = true
							})
						end
					end
					MaskHide = function()
						if MaskMode == "Skull" then
							LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
							Buying(Find_Item("[Skull Mask]"))
							LocalPlayer.Backpack:WaitForChild("[Mask]").Parent = LocalPlayer.Character
							LocalPlayer.Character:WaitForChild("[Mask]"):Activate()
							getHumanoid(LocalPlayer):UnequipTools()
						elseif MaskMode == "Breathing" then
							LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
							Buying(Find_Item("[Breathing Mask]"))
							LocalPlayer.Backpack:WaitForChild("[Mask]").Parent = LocalPlayer.Character
							LocalPlayer.Character:WaitForChild("[Mask]"):Activate()
							getHumanoid(LocalPlayer):UnequipTools()
						elseif MaskMode == "Paintball" then
							LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
							Buying(Find_Item("[Paintball Mask]"))
							LocalPlayer.Backpack:WaitForChild("[Mask]").Parent = LocalPlayer.Character
							LocalPlayer.Character:WaitForChild("[Mask]"):Activate()
							getHumanoid(LocalPlayer):UnequipTools()
						elseif MaskMode == "Pumpkin" then
							LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
							Buying(Find_Item("[Pumpkin Mask]"))
							LocalPlayer.Backpack:WaitForChild("[Mask]").Parent = LocalPlayer.Character
							LocalPlayer.Character:WaitForChild("[Mask]"):Activate()
							getHumanoid(LocalPlayer):UnequipTools()
						elseif MaskMode == "Hockey" then
							LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
							Buying(Find_Item("[Hockey Mask]"))
							LocalPlayer.Backpack:WaitForChild("[Mask]").Parent = LocalPlayer.Character
							LocalPlayer.Character:WaitForChild("[Mask]"):Activate()
							getHumanoid(LocalPlayer):UnequipTools()
						elseif MaskMode == "Ninja" then
							LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
							Buying(Find_Item("[Ninja Mask]"))
							LocalPlayer.Backpack:WaitForChild("[Mask]").Parent = LocalPlayer.Character
							LocalPlayer.Character:WaitForChild("[Mask]"):Activate()
							getHumanoid(LocalPlayer):UnequipTools()
						elseif MaskMode == "Surgeon" then
							LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
							Buying(Find_Item("[Surgeon Mask]"))
							LocalPlayer.Backpack:WaitForChild("[Mask]").Parent = LocalPlayer.Character
							LocalPlayer.Character:WaitForChild("[Mask]"):Activate()
							getHumanoid(LocalPlayer):UnequipTools()
						elseif MaskMode == "Riot" then
							LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
							Buying(Find_Item("[Riot Mask]"))
							LocalPlayer.Backpack:WaitForChild("[Mask]").Parent = LocalPlayer.Character
							LocalPlayer.Character:WaitForChild("[Mask]"):Activate()
							getHumanoid(LocalPlayer):UnequipTools()
						end
					end

					local function v1117(p315)
						for _, child in pairs(p315:GetChildren()) do
							if child:IsA("Accessory") then
								child:Destroy()
							end
						end
					end

					Stop = function()
						if u41 then
							return
						end

						AnimPlay({
							Id = 4784557631,
							StopCurrent = true
						})
						ZeroVelocity___(getRoot(LocalPlayer))
						u62 = false
						getHumanoid(LocalPlayer):ChangeState(8)
						spawn(DestroyBodyStuff)
						AntiVoid = true
						GunAutokill(false)
						TaserAutokill = false
						Annoy(false)
						Follow(false)
						Noclip(false)
						Vanish(false)
						bring = false
						Knocked(false)
						Kills(false)
						StompTarget(false)
						circle = false
						Arrest(false)
						barragepos = false
						barragepunch = false
						block = false
						mimic(false)
						GunKnock(false)
						GunStomp(false)
						Strafe(false)
						u44 = false
						ORA = false
						Stab = false
						AutoWeight = false
						KnifeAnnoy(false)
						autodrop(false)
						SMITE(false)
						Bagging = false
						Aura(false)
						boxing(false)
						Fog(false)
						Fog1(false)
						UpFog(false)
						FlatFog(false)
						FogAura(false)
						VerticalFog(false)
						RunService:UnbindFromRenderStep("Test")
						RunService:UnbindFromRenderStep("FOG")
						getHumanoid(LocalPlayer):UnequipTools()
					end
					InsertOn(getgenv().GlobalConnection, BusChatted:Connect(function(message)
						if string.lower(message) == "/e q" then
							Summoning()
						elseif string.lower(message) == "/e q1" then
							SummonPose1()
						elseif string.lower(message) == "/e q2" then
							SummonPose2()
						elseif string.lower(message) == "/e q3" then
							SummonPose3()
						elseif string.lower(message) == "/e w" then
							Vanishing()
						elseif string.lower(message) == "/e msg" then
							Chat(Msg)
						elseif string.lower(message) == "/e rj" then
							game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
						elseif string.lower(message) == "/e heal" then
							Heal()
						elseif string.lower(message) == "/e song" then
							play(CustomSong, false, true)
						elseif string.lower(message) == "/e re" then
							pcall(Reset)
						end
					end))
					Create(false, "Code!", function()
						local lib3 = loadstring(game:HttpGet("https://raw.githubusercontent.com/XK5NG/XK5NG.github.io/main/Promo"))()
						local v1121 = #lib3 * 5

						v136({
							Title = "This gonna take " .. v1121 .. " second to use " .. #lib3 .. " code",
							ImageBGTransparency = 0.5,
							ColorR = 255,
							ColorG = 255,
							ColorB = 255,
							Duration = v1121
						})

						for _, v in pairs(lib3) do
							game:GetService("ReplicatedStorage").MainEvent:FireServer("EnterPromoCode", v)
							v136({
								Title = "Code : " .. v,
								ImageBGTransparency = 0.5,
								ColorR = 255,
								ColorG = 255,
								ColorB = 255,
								Duration = 1
							})
							task.wait(5)
						end

						v136({
							Title = "All code redeemed",
							ImageBGTransparency = 0.5,
							ColorR = 255,
							ColorG = 255,
							ColorB = 255,
							Duration = 1
						})
					end)
					Create(true, "ShowSc!", function()
						RunService:Set3dRenderingEnabled(true)
					end)
					Create(true, "Hidesc!", function()
						RunService:Set3dRenderingEnabled(false)
					end)
					Create(true, "Rejoin!", function()
						game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
					end)
					Create(true, "Rj!", function()
						game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
					end)
					Create(true, "Cl", function()
						StarterGui:SetCore("DevConsoleVisible", true)
					end)
					Create(true, "Ucl", function()
						StarterGui:SetCore("DevConsoleVisible", false)
					end)
					Create(true, "leave!", function()
						LocalPlayer:Kick("leave")
						game:Shutdown()
					end)
					Create(false, "Re!", function()
						Stop()
						pcall(Reset)
					end)
					Create(false, "Refresh!", function()
						MainEvent:FireServer("Block", false)
					end)

					local t74 = {}

					Create(false, "ac", function(p316)
						if t74[p316.Name] then
							Chat("Autocall already activated " .. CustomName)
						else
							t74[p316.Name] = true
							p316.Character.ChildAdded:Connect(function(child)
								if child.Name == "[Phone]" then
									task.wait(0.01)
									ReplicatedStorage.MainEvent:FireServer("PhoneCall", p316.Name)
								end
							end)
						end
					end)
					Create(false, CustomSummon, function(p317)
						u71 = p317
						Summoning()

						if ChatCmds == true then
							Chat("Im here, " .. CustomName .. "!")
						end
					end)
					Create(false, "s", function(p318)
						u71 = p318
						Summon()
					end)
					Create(false, "Summon1!", function(p319)
						u71 = p319
						SummonPose1()
					end)
					Create(false, "Summon2!", function(p320)
						u71 = p320
						SummonPose2()
					end)
					Create(false, "Summon3!", function(p321)
						u71 = p321
						SummonPose3()
					end)
					Create(false, "Desummon!", function(p322)
						u71 = p322
						Vanishing()
					end)
					Create(false, "Killer Queen!", function(p323)
						u71 = p323
						Summon()
					end)
					Create(false, "Star Platinum: The World", function(p324)
						u71 = p324
						SummonPose3()
					end)
					Create(false, "Star Platinum : OverHeaven", function(p325)
						u71 = p325
						SummonPose3()
					end)
					Create(false, "Star Platinum, Za Warudo!", function(p326)
						u71 = p326
						SummonPose3()
					end)
					Create(false, "Star Platinum!", function(p327)
						u71 = p327
						Summon()
					end)
					Create(false, "ZA WARUDO : OVER HEAVEN", function(p328)
						u71 = p328
						SummonPose1()
					end)
					Create(false, "C moon!", function(p329)
						u71 = p329
						SummonPose2()
					end)
					Create(false, "D4C!", function(p330)
						u71 = p330
						SummonPose1()
					end)
					Create(false, "King Crimson!", function(p331)
						u71 = p331
						SummonPose1()
					end)
					Create(false, "Made In Heaven!", function(p332)
						u71 = p332
						SummonPose3()
					end)
					Create(false, "Vanish!", function(p333)
						u71 = p333
						Vanishing()
					end)
					Create(false, "v", function(p334)
						u71 = p334
						Vanishing()
					end)
					Create(false, "Vhc!", function()
						Stop()
						getRoot(LocalPlayer).CFrame = Workspace.VehicleSpawner.Sign.Part.CFrame * CFrame.new(0, -5, 0)
						task.wait(0.5)

						for _, descendant in pairs(Workspace.VehicleSpawner.Sign.Part:GetDescendants()) do
							if descendant:IsA("ProximityPrompt") then
								fireproximityprompt(descendant)
							end
						end

						task.wait(0.5)

						for _, descendant in pairs(Workspace.Vehicles:GetDescendants()) do
							if descendant:IsA("ProximityPrompt") then
								fireproximityprompt(descendant)
							end
						end

						task.wait(0.3)
						Workspace.Vehicles:FindFirstChild(LocalPlayer.Name).CFrame = getRoot(u58).CFrame
						task.wait(0.3)
						game:GetService("ReplicatedStorage"):WaitForChild("Bike"):WaitForChild("Events"):WaitForChild("PacketReceiver"):FireServer("PassengerDismount")
						game:GetService("ReplicatedStorage"):WaitForChild("Bike"):WaitForChild("Events"):WaitForChild("PacketReceiver"):FireServer("GetOff")
						Vanishing()
					end)
					AutoSaved = function(p335)
						if KO(p335).Value == true then
							Stop()
							Noclip(true)
							task.spawn(function()
								while true do
									task.wait()

									if KO(p335).Value == true then
										StompOffset(p335)
									end

									if KO(p335).Value ~= false then
										if not p335.Character:FindFirstChild("GRABBING_CONSTRAINT") then
											continue
										end
									end

									break
								end
							end)
							task.spawn(function()
								repeat
									task.wait()

									if KO(p335).Value == true then
										task.wait(0.2)
										MainEvent:FireServer("Grabbing")
										task.wait(0.3)
									end

									if KO(p335).Value == false then
										break
									end
								until p335.Character:FindFirstChild("GRABBING_CONSTRAINT")
							end)

							while true do
								task.wait()

								if KO(p335).Value == false then
									break
								elseif p335.Character:FindFirstChild("GRABBING_CONSTRAINT") then
									break
								end
							end

							local u1129 = false

							task.delay(0.1, function()
								u1129 = true
							end)
							task.spawn(function()
								repeat
									task.wait()

									if AutoSaveLocation == "DA_FURNITURE" then
										CustomOffsets(CFrame.new(-484, 95, -100))
									elseif AutoSaveLocation == "Downhill_Rooftop" then
										CustomOffsets(CFrame.new(-328, 80, -298))
									elseif AutoSaveLocation == "Uphill_Rooftop" then
										CustomOffsets(CFrame.new(-299, 106, -614))
									end
								until u1129 == true
							end)
							task.wait(0.05)
							MainEvent:FireServer("Grabbing")
							DisconnectConnection("AutoSaving" .. p335.Name)
							Vanish(true)
							task.wait(0.5)

							repeat
								task.wait()
							until KO(p335).Value == false

							local function v1130()
								AutoSaved(p335)
							end

							CreateSingleConnection("AutoSaving" .. p335.Name, KO(p335):GetPropertyChangedSignal("Value"):Connect(v1130))
						end
					end
					Create(false, ".Autosave", function(p336)
						DisconnectConnection("AutoSaving" .. p336.Name)
						DisconnectConnection("AutoSaveCharacterAdded" .. p336.Name)
						CreateSingleConnection("AutoSaving" .. p336.Name, KO(p336):GetPropertyChangedSignal("Value"):Connect(function()
							AutoSaved(p336)
						end))
						CreateSingleConnection("AutoSaveCharacterAdded" .. p336.Name, p336.CharacterAdded:Connect(function()
							DisconnectConnection("AutoSaving" .. p336.Name)
							CreateSingleConnection("AutoSaving" .. p336.Name, KO(p336):GetPropertyChangedSignal("Value"):Connect(function()
								AutoSaved(p336)
							end))
						end))

						if ChatCmds == true then
							Chat("Autosave activated for " .. p336.Name)
						end
					end)
					Create(false, ".unautosave", function(p337)
						DisconnectConnection("AutoSaving" .. p337.Name)
						DisconnectConnection("AutoSaveCharacterAdded" .. p337.Name)

						if ChatCmds == true then
							Chat("Autosave deactivated for " .. p337.Name)
						end
					end)
					Create(false, ".Revange", function()
						Stop()
						EquipAttack()
						Noclip(true)
						Knocked = true
					end)
					Create(false, ".t", function()
						Chat("TARGET : " .. u66.Name)
					end)
					Create(false, ".laststomp", function()
						if Last_STOMP____ == false then
							BotReply("Last stomp enabled.")
							Last_STOMP____ = true
						else
							BotReply("Last stomp disabled.")
							Last_STOMP____ = false
						end
					end)
					Create(false, "Combat!", function()
						attackMode = "Combat"
						Chat("Attack Mode: " .. attackMode)
					end)
					Create(false, "Knife!", function()
						Stop()
						attackMode = "Knife"
						Buying(Find_Item("[Knife]"))
						Chat("Attack Mode: " .. attackMode)
						getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame
						Summon()
					end)
					Create(false, "Sign!", function()
						Stop()
						attackMode = "StopSign"
						Buying(Find_Item("[StopSign]"))
						Chat("Attack Mode: " .. attackMode)
						getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame
						Summon()
					end)
					Create(false, "Pitch!", function()
						Stop()
						attackMode = "Pitchfork"
						Buying(Find_Item("[Pitchfork]"))
						Chat("Attack Mode: " .. attackMode)
						getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame
						Summon()
					end)
					Create(false, "Whip!", function()
						Stop()
						attackMode = "Whip"
						Buying(Find_Item("[Whip]"))
						Chat("Attack Mode: " .. attackMode)
						getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame
						Summon()
					end)
					Create(false, ".Classic", function()
						pcall(DestroyBodyStuff)
						Smoothing = false
					end)
					Create(false, ".Smooth", function()
						Smoothing = true
					end)
					Create(false, ".walk", function()
						Stop()
						getHumanoid(LocalPlayer):ChangeState(8)
						u62 = true
						AntiStomp = false
						blocking(false)
						getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u58).Position) * CFrame.new(0, 4, 0)
						MainEvent:FireServer("LeaveCrew")
					end)
					Create(false, "Police!", function()
						fireclickdetector(Workspace.Ignored["Join/Leave"].ClickDetector)

						repeat
							task.wait()
						until LocalPlayer.PlayerGui.MainScreenGui.AreYouSure.Visible == true

						LocalPlayer.PlayerGui.MainScreenGui.AreYouSure.Visible = false
						firesignal(LocalPlayer.PlayerGui.MainScreenGui.AreYouSure.TextButton.MouseButton1Click)
					end)
					Create(false, "Classic!", function()
						pcall(DestroyBodyStuff)
						Smoothing = false
					end)
					Create(false, "Smooth!", function()
						Smoothing = true
					end)
					Create(false, ".FlyV1", function()
						FlyMode = "FlyV1"
					end)
					Create(false, ".FlyV2", function()
						FlyMode = "FlyV2"
						pcall(StopAnim)
					end)
					Create(false, ".Glide", function()
						FlyMode = "Glide"
						pcall(StopAnim)
					end)
					Create(false, ".Heaven", function()
						FlyMode = "Heaven"
						pcall(StopAnim)
					end)
					Create(false, ".Hover", function()
						FlyMode = "Hover"
						pcall(StopAnim)
					end)
					Create(false, ".Skull", function()
						MaskMode = "Skull"
						MaskHide()
					end)
					Create(false, ".Pumpkin", function()
						MaskMode = "Pumpkin"
						MaskHide()
					end)
					Create(false, ".Paintball", function()
						MaskMode = "Paintball"
						MaskHide()
					end)
					Create(false, ".Hockey", function()
						MaskMode = "Hockey"
						MaskHide()
					end)
					Create(false, ".Ninja", function()
						MaskMode = "Ninja"
						MaskHide()
					end)
					Create(false, ".Riot", function()
						MaskMode = "Riot"
						MaskHide()
					end)
					Create(false, ".Surgeon", function()
						MaskMode = "Surgeon"
						MaskHide()
					end)
					Create(false, "Autodrop!", function()
						Chat("Autodrop Enabled!")
						autodrop(true)
					end)
					Create(false, "Unautodrop!", function()
						Chat("Autodrop Disabled!")
						autodrop(false)
					end)
					Create(false, "Heal!", function()
						Heal()
					end)
					Create(false, "Stop!", function()
						Stop()
					end)
					Create(false, "StopAudio!", function()
						StopAudio()
					end)
					Create(false, "Song!", function()
						play(CustomSong, false, true)
					end)
					Create(false, "Caura!", function()
						if Sounds == true then
							play(8655611378, true)
						end

						autopickupcash(true)

						if ChatCmds == true then
							Chat("Cashaura Enabled!")
						end
					end)
					Create(false, "Uncaura!", function()
						if Sounds == true then
							play(8655611378, true)
						end

						autopickupcash(false)

						if ChatCmds == true then
							Chat("Cashaura Disabled!")
						end
					end)
					Create(false, "unmimic!", function()
						if ChatCmds == true then
							Chat("Mimic Disabled " .. CustomName .. "!")
						end

						if Sounds == true then
							play(8655611378, true, true)
						end

						Follow(true)
						Noclip(true)
					end)
					Create(false, "mimic!", function()
						if ChatCmds == true then
							Chat("Mimic Enabled " .. CustomName .. "!")
						end

						if Sounds == true then
							play(8655611378, true, true)
						end

						Follow(true)
						Noclip(true)
						mimic(true)
						Block = true
					end)
					Create(false, "Boxing!", function()
						Stop()
						Noclip(true)
						boxing(true)
					end)
					Create(false, "Wallet!", function()
						if LocalPlayer.Backpack:FindFirstChild("[Wallet]") then
							if Sounds == true then
								play(134732869, true)
							end

							LocalPlayer.Backpack:FindFirstChild("[Wallet]").Parent = LocalPlayer.Character
						end
					end)
					Create(false, "Unwallet!", function()
						getHumanoid(LocalPlayer):UnequipTools()
					end)
					Create(false, "Uncrew!", function()
						MainEvent:FireServer("LeaveCrew")
					end)
					Create(false, "Crew!", function()
						MainEvent:FireServer("JoinCrew", CrewID)
						MainScreenGui.Crew.CrewFrame:GetPropertyChangedSignal("Visible"):Wait()
						MainScreenGui.Crew.CrewFrame.Visible = false
					end)
					Create(false, ".Uncrew", function()
						MainEvent:FireServer("LeaveCrew")
					end)
					Create(false, ".Crew", function()
						MainEvent:FireServer("JoinCrew", CrewID)
						MainScreenGui.Crew.CrewFrame:GetPropertyChangedSignal("Visible"):Wait()
						MainScreenGui.Crew.CrewFrame.Visible = false
					end)
					Create(false, "Barrage!", function()
						Barrage()
					end)
					Create(false, "Ora!", function()
						Barrage()
					end)
					Create(false, "Muda!", function()
						Barrage()
					end)
					Create(false, "Hidden!", function()
						if Sounds == true then
							play(8655611378, true)
						end

						AttackMode = "Under"
					end)
					Create(false, "Default!", function()
						if Sounds == true then
							play(8655611378, true)
						end

						AttackMode = "Sky"
					end)
					Create(false, "Autoweight!", function()
						Stop()
						Buying(Find_Item("[HeavyWeights]"))
						Equip("[HeavyWeights]")
						Vanish(true)

						repeat
							task.wait()
							Equip("[HeavyWeights]")
							Hit()
						until follow == true
					end)
					Create(false, "Lettuce!", function()
						Stop()
						Noclip(true)

						repeat
							task.wait()
							getRoot(LocalPlayer).CFrame = Workspace.Ignored.Shop["[Lettuce] - $5"].Head.CFrame * CFrame.new(0, -8, 0)
							fireclickdetector(game:GetService("Workspace").Ignored.Shop["[Lettuce] - $5"].ClickDetector)

							if LocalPlayer.Backpack:FindFirstChild("[Lettuce]") then
								LocalPlayer.Backpack:FindFirstChild("[Lettuce]").Parent = LocalPlayer.Character
							elseif LocalPlayer.Character:FindFirstChild("[Lettuce]") then
								LocalPlayer.Character:FindFirstChild("[Lettuce]"):Activate()
							end
						until follow == true
					end)
					Create(false, "Automask!", function()
						Chat("Automask activated " .. CustomName .. "!")
						AutoMask = true
					end)
					Create(false, "Unautomask!", function()
						Chat("Automask deactivated " .. CustomName .. "!")
						AutoMask = false
					end)
					Create(false, "Dcash!", function()
						if Sounds == true then
							play(134732869, true)
						end

						MainEvent:FireServer("DropMoney", "15000")
					end)
					Create(false, ".Resolver", function()
						Resolver = true
					end)
					Create(false, ".Noresolver", function()
						Resolver = false
					end)
					Create(false, "Lowgfx!", function()
						LowGFX()

						if ChatCmds == true then
							Chat("Low graphics enabled!")
						end
					end)
					Create(false, "Bind!", function()
						if ChatCmds == true then
							Chat("AntiStomp enabled " .. CustomName .. "!")
						end

						AntiStomp = true
					end)
					Create(false, "Unbind!", function()
						if ChatCmds == true then
							Chat("AntiStomp disabled " .. CustomName .. "!")
						end

						AntiStomp = false
					end)
					Create(false, "pose1", function()
						pose1()

						if Sounds == true then
							play(8655611378, true)
						end
					end)
					Create(false, "pose2", function()
						pose2()

						if Sounds == true then
							play(8655611378, true)
						end
					end)
					Create(false, "pose3", function()
						pose3()

						if Sounds == true then
							play(8655611378, true)
						end
					end)
					Create(false, ".seat", function()
						LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
					end)
					Create(false, ".unsit", function()
						LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
					end)
					Create(false, ".bull", function()
						Stop()
						AntiStomp = false
						LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
						getRoot(LocalPlayer).CFrame = workspace.MAP.BullCarnival.VehicleSeat.CFrame
					end)
					Create(false, "Unjail!", function()
						Stop()
						Noclip(true)
						Buying(Find_Item("[Key]"))
						task.wait(0.1)
						getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame
						Follow(true)
						Equip("[Key]")
						task.wait(0.3)
						pcall(Hit)
					end)
					Create(false, "Light!", function()
						if Sounds == true then
							play(8655611378, true)
						end

						Attack = "Light"
					end)
					Create(false, "Heavy!", function()
						if Sounds == true then
							play(8655611378, true)
						end

						Attack = "Heavy"
					end)
					Create(false, ".lmg", function()
						GunMode = "LMG"
						Chat("Gun mode : " .. tostring(GunMode))
					end)
					Create(false, ".rifle", function()
						GunMode = "Rifle"
						Chat("Gun mode : " .. tostring(GunMode))
					end)
					Create(false, ".aug", function()
						GunMode = "Aug"
						Chat("Gun mode : " .. tostring(GunMode))
					end)
					Create(false, ".multi", function()
						GunMode = "Aug, Rifle"
						Chat("Gun mode : " .. tostring(GunMode))
					end)
					Create(false, "Hide!", function()
						Stop()
						Noclip(true)
						MaskHide()
						Follow(true)

						if Sounds == true then
							play(8655611378, true)
						end
					end)
					Create(false, "Sentry!", function()
						Sentry(true)
					end)
					Create(false, "Unsentry!", function()
						Sentry(false)
					end)
					Sentry = function(p338)
						if p338 then
							CreateConnection("Sentry", "Heartbeat", function()
								local t75 = {
									u58,
									LocalPlayer
								}

								for _, player in pairs(Players:GetPlayers()) do
									if table.find(t1, player.UserId) then
										table.insert(t75, player)
									elseif IsConnectionRunning("Sentry" .. player.Name) then
										DisconnectConnection("Sentry" .. player.Name)
									end
								end

								for _, v in pairs(t75) do
									if v and v.Character and not IsConnectionRunning("Sentry" .. v.Name) then
										CreateSingleConnection("Sentry" .. v.Name, v.Character.DescendantAdded:Connect(function(descendant)
											if tostring(descendant) == "BloodSplatter" then
												task.wait(0.1)

												local Value_ = v.Character.BodyEffects:FindFirstChild("LastDamager") and v.Character.BodyEffects.LastDamager.Value

												print(Value_.Name)

												if Value_ and Value_:IsDescendantOf(Workspace) then
													local playerFromCharacter = Players:GetPlayerFromCharacter(Value_)

													if not playerFromCharacter then
														return
													end

													u66 = playerFromCharacter

													if v == LocalPlayer and (playerFromCharacter == u58 or table.find(t1, playerFromCharacter.UserId)) then
														return
													end

													if playerFromCharacter ~= LocalPlayer then
														if playerFromCharacter ~= u58 and not table.find(t1, playerFromCharacter.UserId) then
															local u1138 = false

															task.delay(5, function()
																u1138 = true
															end)
															Stop()
															blocking(false)
															GunKnock(true)

															while true do
																task.wait()

																if u66 then
																	if KO(u66).Value or u1138 then
																		break
																	end
																else
																	break
																end
															end

															Vanish()

															return
														end
													end

													return
												end
											end
										end))
									end
								end
							end)
						else
							DisconnectConnection("Sentry")
						end
					end
					WhitelistTarget = function(p339)
						local t76 = {}
						local t77 = {}

						for _, v in pairs(p339) do
							if table.find(t1, v.UserId) then
								table.insert(t77, v.Name)
							else
								table.insert(t1, v.UserId)
								table.insert(t76, v.Name)
							end
						end

						local t78 = {}

						if #t76 > 0 then
							table.insert(t78, "+ Added to whitelist: " .. table.concat(t76, ", "))
						end

						if #t77 > 0 then
							table.insert(t78, "Already whitelisted: " .. table.concat(t77, ", "))
						end

						if #t78 > 0 then
							Chat(table.concat(t78, " | "))
						end
					end
					UnwhitelistTarget = function(p340)
						local t79 = {}
						local t80 = {}

						for _, v in pairs(p340) do
							local v1148 = table.find(t1, v.UserId)

							if v1148 then
								table.remove(t1, v1148)
								table.insert(t79, v.Name)
							else
								table.insert(t80, v.Name)
							end
						end

						local t81 = {}

						if #t79 > 0 then
							table.insert(t81, "- Removed to whitelist: " .. table.concat(t79, ", "))
						end

						if #t80 > 0 then
							table.insert(t81, "Not whitelisted: " .. table.concat(t80, ", "))
						end

						if #t81 > 0 then
							Chat(table.concat(t81, " | "))
						end
					end
					CreateTargetAbility(true, "Whitelist", function(p341)
						WhitelistTarget(p341)
					end)
					CreateTargetAbility(true, "Unwhitelist", function(p342)
						UnwhitelistTarget(p342)
					end)
					CreateTargetAbility(true, "wl", function(p343)
						WhitelistTarget(p343)
					end)
					CreateTargetAbility(true, "unwl", function(p344)
						UnwhitelistTarget(p344)
					end)
					CreateTeleport(false, "bank", -445, 39, -284)
					CreateTeleport(false, "roof", -328, 80, -298)
					CreateTeleport(false, "club", -264, -6, -379)
					CreateTeleport(false, "casino", -1001, 80, -230)
					CreateTeleport(false, "ufo", 69, 139, -688)
					CreateTeleport(false, "mil", 36, 50, -832)
					CreateTeleport(false, "school", -586, 68, 326)
					CreateTeleport(false, "shop1", -335.141, 23, -298)
					CreateTeleport(false, "shop2", 298, 49, -615)
					CreateTeleport(false, "rev", -638, 21, -126)
					CreateTeleport(false, "db", 25, 25, -834)
					CreateTeleport(false, "pool", 847, 51, -300)
					CreateTeleport(false, "armor", 408, 48, -43)
					CreateTeleport(false, "subway", 646, 47, -68)
					CreateTeleport(false, "subway1", -371, -21, 113)
					CreateTeleport(false, "sewer", 172, -41, 156)
					CreateTeleport(false, "wheel", 159, 157, -722)
					CreateTeleport(false, "safe1", 0, 15, 213)
					CreateTeleport(false, "safe2", -116, -58, 146)
					CreateTeleport(false, "safe3", -547, 173, -0)
					CreateTeleport(false, "safe4", -1100, 110, -90)
					CreateTeleport(false, "safe5", -160, 70, 220)
					CreateTeleport(false, "safe6", 0, 130, 0)
					CreateTeleport(false, "Basketball", -908, 21, -500)
					CreateTeleport(false, "boxing", -234, 22, -1119)
					CreateTeleport(false, "bull", -660, 23, -122)
					CreateThings(false, "say", function(...)
						local v1150 = table.concat({ select(2, ...) }, " ")

						if v1150 == "" then
							return
						end

						Chat(v1150)
					end)
					Create(false, ".FogAura", function()
						if FogSpeed == nil or FogDistance == nil or FogOffsets == nil then
							BotReply("fog moves are disabled: FogSpeed / FogDistance / FogOffsets are missing from the decompiled script")

							return
						end
						Stop()
						Noclip(true)
						FogAura(true)
					end)
					Create(false, ".VFog", function()
						if FogSpeed == nil or FogDistance == nil or FogOffsets == nil then
							BotReply("fog moves are disabled: FogSpeed / FogDistance / FogOffsets are missing from the decompiled script")

							return
						end
						Stop()
						Noclip(true)
						VerticalFog(true)
					end)
					Create(false, ".Fog", function()
						if FogSpeed == nil or FogDistance == nil or FogOffsets == nil then
							BotReply("fog moves are disabled: FogSpeed / FogDistance / FogOffsets are missing from the decompiled script")

							return
						end
						Stop()
						Noclip(true)
						Fog(true)
					end)
					Create(false, ".Fog1", function()
						if FogSpeed == nil or FogDistance == nil or FogOffsets == nil then
							BotReply("fog moves are disabled: FogSpeed / FogDistance / FogOffsets are missing from the decompiled script")

							return
						end
						Stop()
						Noclip(true)
						Fog1(true)
					end)
					Create(false, ".FlatFog", function()
						if FogSpeed == nil or FogDistance == nil or FogOffsets == nil then
							BotReply("fog moves are disabled: FogSpeed / FogDistance / FogOffsets are missing from the decompiled script")

							return
						end
						Stop()
						Noclip(true)
						FlatFog(true)
					end)
					Create(false, ".Upfog", function()
						if FogSpeed == nil or FogDistance == nil or FogOffsets == nil then
							BotReply("fog moves are disabled: FogSpeed / FogDistance / FogOffsets are missing from the decompiled script")

							return
						end
						Stop()
						Noclip(true)
						UpFog(true)
					end)
					OwnerGodMode = function(p345, p346, p347)
						p345.CanCollide = false
						p345.AssemblyLinearVelocity = Vector3.zero
						p345.AssemblyAngularVelocity = Vector3.zero
						p345.Velocity = Vector3.zero
						p345.CFrame = p346.CFrame * (p347 or CFrame.new())
					end
					CreateTargetAbility(false, ".God", function()
						u66 = u66[1]
						Stop()
						u66.Character.BodyEffects["K.O"]:GetPropertyChangedSignal("Value"):Wait()

						if not u66.Character:FindFirstChild("GRABBING_CONSTRAINT") then
							task.wait(0.3)
							LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(u66.Character.UpperTorso.Position.X, u66.Character.UpperTorso.Position.Y, u66.Character.UpperTorso.Position.Z) * CFrame.new(0, 1, 0)
							task.wait(0.2)
							game:GetService("ReplicatedStorage"):WaitForChild("MainEvent"):FireServer("Grabbing", true)
						end
					end)
					Create(false, "Unblock!", function()
						Stop()
						blocking(false)
						AntiStomp = false
						Noclip(true)
						MainEvent:FireServer("LeaveCrew")

						repeat
							RunService.Stepped:Wait()
							MainEvent:FireServer("Block", true)
							getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(0, 0, -4.85)
						until KO(LocalPlayer).Value == true

						task.wait(0.1)
						Follow(true)

						repeat
							RunService.Stepped:Wait()
						until KO(LocalPlayer).Value == false

						Chat("Hand weld successfully removed.")
						task.wait(1)
						MainEvent:FireServer("JoinCrew", CrewID)
						task.wait(1)
						MainEvent:FireServer("JoinCrew", CrewID)
					end)
					Dweld = function()
						local Motor6D = LocalPlayer.Character.RightLowerArm:FindFirstChildWhichIsA("Motor6D")
						local Motor6D2 = LocalPlayer.Character.LeftLowerArm:FindFirstChildWhichIsA("Motor6D")

						if Motor6D and Motor6D2 then
							Motor6D:Destroy()
							Motor6D2:Destroy()
						end
					end
					LowerArm = function(p348)
						pcall(function()
							for _, descendant in pairs(LocalPlayer.Character:GetDescendants()) do
								if descendant:IsA("BasePart") or descendant:IsA("MeshPart") or descendant:IsA("Part") then
									descendant.CanCollide = false
								end
							end

							ZeroVelocity___(LocalPlayer.Character:FindFirstChild("LeftLowerArm"))
							ZeroVelocity___(LocalPlayer.Character:FindFirstChild("LeftLowerArm"))
							LocalPlayer.Character:FindFirstChild("RightLowerArm").CFrame = p348
							LocalPlayer.Character:FindFirstChild("LeftLowerArm").CFrame = p348
						end)
					end
					Fog1 = function(p349)
						if p349 then
							CreateConnection("Fog1", "Heartbeat", function()
								getHumanoid(LocalPlayer):ChangeState(16)

								local Humanoid = LocalPlayer.Character:WaitForChild("Humanoid")

								for _, v in ipairs(Humanoid:GetPlayingAnimationTracks()) do
									v:Stop()
								end

								local v1158 = math.random(20, FogOffsets)

								LocalPlayer.Character.RightUpperArm.CFrame = CFrame.Angles(0, FogSpeed * math.pi * n1, 0) * CFrame.new(0, v1158, -FogDistance)
								LocalPlayer.Character.RightLowerArm.CFrame = CFrame.Angles(0, FogSpeed * math.pi * n1, 0) * CFrame.new(0, v1158, FogDistance)
								LocalPlayer.Character.UpperTorso.CFrame = CFrame.new(0, 0, 0)
								LocalPlayer.Character.LowerTorso.CFrame = CFrame.new(0, 0, 0)
								LocalPlayer.Character.LeftUpperArm.CFrame = CFrame.new(0, 0, 0)
								LocalPlayer.Character.LeftLowerArm.CFrame = CFrame.new(0, 0, 0)
								LocalPlayer.Character.LeftUpperLeg.CFrame = CFrame.new(0, 0, 0)
								LocalPlayer.Character.LeftLowerLeg.CFrame = CFrame.new(0, 0, 0)
								LocalPlayer.Character.RightUpperLeg.CFrame = CFrame.new(0, 0, 0)
								LocalPlayer.Character.RightLowerLeg.CFrame = CFrame.new(0, 0, 0)
							end)
						else
							DisconnectConnection("Fog1")
						end
					end
					Fog = function(p350)
						if p350 then
							CreateConnection("Fog", "Heartbeat", function()
								ZeroVelocity___(getRoot(LocalPlayer))
								Dweld()
								getHumanoid(LocalPlayer):ChangeState(16)

								local Humanoid = LocalPlayer.Character:WaitForChild("Humanoid")

								for _, v in ipairs(Humanoid:GetPlayingAnimationTracks()) do
									v:Stop()
								end

								if LocalPlayer.Character:FindFirstChild("Combat") then
									LocalPlayer.Character:FindFirstChild("Combat"):Activate()
								else
									LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
								end

								local v1162 = math.random(20, FogOffsets)

								getRoot(LocalPlayer).CFrame = CFrame.Angles(0, FogSpeed * math.pi * n1, 0) * CFrame.new(0, v1162, FogDistance)
								LowerArm(CFrame.Angles(0, FogSpeed * math.pi * n1, 0) * CFrame.new(0, v1162, -FogDistance))
							end)
						else
							DisconnectConnection("Fog")
						end
					end
					FogAura = function(p351)
						if p351 then
							CreateConnection("FogAura", "Heartbeat", function()
								ZeroVelocity___(getRoot(LocalPlayer))
								Dweld()
								getHumanoid(LocalPlayer):ChangeState(16)

								local Humanoid = LocalPlayer.Character:WaitForChild("Humanoid")

								for _, v in ipairs(Humanoid:GetPlayingAnimationTracks()) do
									v:Stop()
								end

								if LocalPlayer.Character:FindFirstChild("Combat") then
									LocalPlayer.Character:FindFirstChild("Combat"):Activate()
								else
									LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
								end

								math.random(20, FogOffsets)
								RanX = math.random(-25, 25)
								RanZ = math.random(-25, 25)
								getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(RanX, -1200, RanZ)
								LowerArm(getRoot(u58).CFrame * CFrame.new(RanX, 1200, RanZ))
							end)
						else
							DisconnectConnection("FogAura")
						end
					end
					VerticalFog = function(p352)
						if p352 then
							CreateConnection("VerticalFog", "Heartbeat", function()
								ZeroVelocity___(getRoot(LocalPlayer))
								Dweld()
								getHumanoid(LocalPlayer):ChangeState(16)

								local Humanoid = LocalPlayer.Character:WaitForChild("Humanoid")

								for _, v in ipairs(Humanoid:GetPlayingAnimationTracks()) do
									v:Stop()
								end

								local LowerArm_, CFrame_, cFrame

								if LocalPlayer.Character:FindFirstChild("Combat") then
									LocalPlayer.Character:FindFirstChild("Combat"):Activate()
									math.random(20, FogOffsets)
									spawn(function()
										verticalPos = 100000
										wait()
										verticalPos = -100000
									end)
									getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(verticalPos, -12000, 0)
									LowerArm_ = LowerArm
									CFrame_ = getRoot(u58).CFrame
									cFrame = CFrame.new(verticalPos, 12000, 0)
								else
									LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
									math.random(20, FogOffsets)
									spawn(function()
										verticalPos = 100000
										wait()
										verticalPos = -100000
									end)
									getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(verticalPos, -12000, 0)
									LowerArm_ = LowerArm
									CFrame_ = getRoot(u58).CFrame
									cFrame = CFrame.new(verticalPos, 12000, 0)
								end

								LowerArm_(CFrame_ * cFrame)
							end)
						else
							DisconnectConnection("VerticalFog")
						end
					end
					UpFog = function(p353)
						if p353 then
							CreateConnection("UpFog", "Heartbeat", function()
								ZeroVelocity___(getRoot(LocalPlayer))
								Dweld()
								getHumanoid(LocalPlayer):ChangeState(16)

								local Humanoid = LocalPlayer.Character:WaitForChild("Humanoid")

								for _, v in ipairs(Humanoid:GetPlayingAnimationTracks()) do
									v:Stop()
								end

								if LocalPlayer.Character:FindFirstChild("Combat") then
									LocalPlayer.Character:FindFirstChild("Combat"):Activate()
								else
									LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
								end

								local v1175 = math.random(45, 58)

								getRoot(LocalPlayer).CFrame = CFrame.Angles(0, FogSpeed * math.pi * n1, 0) * CFrame.new(0, v1175, FogDistance)
								LowerArm(CFrame.Angles(0, FogSpeed * math.pi * n1, 0) * CFrame.new(0, v1175, -FogDistance))
							end)
						else
							DisconnectConnection("UpFog")
						end
					end
					FlatFog = function(p354)
						if p354 then
							CreateConnection("FlatFog", "Heartbeat", function()
								ZeroVelocity___(getRoot(LocalPlayer))
								Dweld()
								getHumanoid(LocalPlayer):ChangeState(16)

								local Humanoid = LocalPlayer.Character:WaitForChild("Humanoid")

								for _, v in ipairs(Humanoid:GetPlayingAnimationTracks()) do
									v:Stop()
								end

								if LocalPlayer.Character:FindFirstChild("Combat") then
									LocalPlayer.Character:FindFirstChild("Combat"):Activate()
								else
									LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
								end

								getRoot(LocalPlayer).CFrame = CFrame.Angles(0, FogSpeed * math.pi * n1, 0) * CFrame.new(0, FogOffsets, FogDistance)
								LowerArm(CFrame.Angles(0, FogSpeed * math.pi * n1, 0) * CFrame.new(0, FogOffsets, -FogDistance))
							end)
						else
							DisconnectConnection("FlatFog")
						end
					end
					Wld = function()
						local Motor6D = Instance.new("Motor6D")

						Motor6D.Name = "RightElbow"
						Motor6D.Parent = game:GetService("Players").LocalPlayer.Character.RightLowerArm
						Motor6D.C0 = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
						Motor6D.C1 = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
						Motor6D.Part0 = game:GetService("Players").LocalPlayer.Character.RightUpperArm
						Motor6D.Part1 = game:GetService("Players").LocalPlayer.Character.RightLowerArm

						local Motor6D2 = Instance.new("Motor6D")

						Motor6D2.Name = "LeftElbow"
						Motor6D2.Parent = game:GetService("Players").LocalPlayer.Character.LeftLowerArm
						Motor6D2.C0 = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
						Motor6D2.C1 = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
						Motor6D2.Part0 = game:GetService("Players").LocalPlayer.Character.LeftUpperArm
						Motor6D2.Part1 = game:GetService("Players").LocalPlayer.Character.LeftLowerArm
					end
					Create(false, "/restore", function()
						Wld()
						GrabbedCharacter = LocalPlayer.Character.BodyEffects.Grabbed.Value

						local GRABBING_CONSTRAINT = GrabbedCharacter:WaitForChild("GRABBING_CONSTRAINT")

						if not GRABBING_CONSTRAINT then
							return
						end

						RopeGrab = GRABBING_CONSTRAINT:FindFirstChildOfClass("RopeConstraint")
						RopeGrab.Length = math.huge
					end)
					Create(false, "/destroy", function()
						Dweld()
						task.wait()
						LowerArm(CFrame.new(0, -1200, 0))
					end)
					CreateTargetAbility(false, "trail", function()
						Stop()
						u66 = u66[1]
						blocking(false)
						AntiStomp = false
						Noclip(true)
						game.ReplicatedStorage.MainEvent:FireServer("LeaveCrew")

						repeat
							RunService.Stepped:Wait()
							MainEvent:FireServer("Block", true)
							getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(0, 0, -4.85)
						until KO(LocalPlayer).Value == true

						repeat
							RunService.Stepped:Wait()
						until KO(LocalPlayer).Value == false

						Wld()

						if LocalPlayer.Backpack:FindFirstChild("Combat") then
							LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
						end

						wait()

						repeat
							RunService.Stepped:Wait()

							if KO(u66).Value == false then
								game.ReplicatedStorage.MainEvent:FireServer("ChargeButton")
								getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(0, 0, 3)
							end
						until KO(u66).Value == true

						Noclip(false)
						LocalPlayer.Character:WaitForChild("Humanoid"):ChangeState(8)
						getRoot(LocalPlayer).CFrame = getRoot(u66).CFrame * CFrame.new(0, 500, 0)

						while true do
							wait()

							if Attacking(LocalPlayer).Value == false then
								break
							elseif follow == true then
								break
							end
						end

						getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 4, 0)
						wait(0.5)
						game.ReplicatedStorage.MainEvent:FireServer("Grabbing", true)
						wait(0.2)
						u66.Character.RightUpperArm.Position = Vector3.new(0, -1200, 0)
						u66.Character.LeftUpperArm.Position = Vector3.new(0, -1200, 0)
						u66.Character.RightUpperLeg.Position = Vector3.new(0, -1200, 0)
						u66.Character.LeftUpperLeg.Position = Vector3.new(0, -1200, 0)
						wait(1.4)
						game.ReplicatedStorage.MainEvent:FireServer("Grabbing")
						wait(1)
						getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 0, 3)
						getHumanoid(LocalPlayer).Sit = true

						if LocalPlayer.Backpack:FindFirstChild("Combat") then
							LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
						end

						wait(0.1)
						getRoot(LocalPlayer).Anchored = true
						game.ReplicatedStorage.MainEvent:FireServer("ChargeButton")
						wait(3)
						getRoot(LocalPlayer).Anchored = false
						getRoot(LocalPlayer).CFrame = CFrame.new(-547, 173, -0)
						getHumanoid(LocalPlayer).Sit = false
					end)
					CreateTargetAbility(false, "ch", function()
						u66 = u66[1]
						Stop()
						Wld()
						MainEvent:FireServer("JoinCrew", CrewID)

						if LocalPlayer.Backpack:FindFirstChild("Combat") then
							LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
						end

						task.wait()

						if KO(u66).Value == false then
							MainEvent:FireServer("ChargeButton")
							getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 0, 3)
							task.wait(0.1)
							getRoot(LocalPlayer).Anchored = true
						else
							getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 0, 3)
							getHumanoid(LocalPlayer).Sit = true
							wait(0.1)
							getRoot(LocalPlayer).Anchored = true
							MainEvent:FireServer("ChargeButton")
						end

						wait(3)
						getRoot(LocalPlayer).Anchored = false
						getRoot(LocalPlayer).CFrame = CFrame.new(-547, 173, -0)
						getHumanoid(LocalPlayer).Sit = false
					end)
					CreateTargetAbility(false, "bag", function()
						u66 = u66[1]
						Stop()
						getHumanoid(LocalPlayer):UnequipTools()
						Buying(Find_Item("[BrownBag]"))
						getRoot(LocalPlayer).CFrame = P_4.CFrame * CFrame.new(0, 5, 0)
						Equip("[BrownBag]")
						task.wait(0.1)
						pcall(Hit)
						task.wait(0.7)
						Noclip(true)
						Bagging = true

						while true do
							RunService.Heartbeat:Wait()

							if KO(u66).Value == false then
								if not u66.Character:FindFirstChild("Christmas_Sock") then
									getRoot(LocalPlayer).CFrame = CFrame.new(getRoot(u66).Position.X + getRoot(u66).Velocity.X * u102, getRoot(u66).Position.Y + getRoot(u66).Velocity.Y * 0, getRoot(u66).Position.Z + getRoot(u66).Velocity.Z * u102) * CFrame.new(0, -6.8, 0) * CFrame.Angles(1.5707963267948966, 0, 0)
									pcall(Hit)
								end
							end

							if not u66.Character:FindFirstChild("Christmas_Sock") then
								if LocalPlayer.Character:FindFirstChild("[BrownBag]") and Bagging ~= false then
									continue
								end
							end

							break
						end

						getRoot(LocalPlayer).CFrame = getRoot(u66).CFrame * CFrame.new(0, 100, 0)
						task.wait(1)
						Summon()
					end)
					GetPlayersInRange = function()
						local t82 = {}
						local players, v1184, v1185 = Players:GetPlayers()
						local v1186 = geniter(players, v1184, v1185)

						for _, v in players, v1184, v1185 do
							if v.Character then
								if v.Character:FindFirstChild("HumanoidRootPart") and v ~= u58.Name and v ~= LocalPlayer.Name and not table.find(t1, v.Name) and not table.find(t2, v.Name) then
									if v.Character:FindFirstChild("BodyEffects") then
										local exitTo

										repeat
											if v.Character:FindFirstChild("BodyEffects"):FindFirstChild("Defense") then
												if v.Character:FindFirstChild("BodyEffects"):FindFirstChild("BreakingParts") and v ~= u58 and v ~= LocalPlayer and v:FindFirstChild("DataFolder") then
													if v:FindFirstChild("DataFolder"):FindFirstChild("Information") and not KO(v).Value then
														if not v.Character:FindFirstChild("GRABBING_CONSTRAINT") and (v.Character.HumanoidRootPart.Position - u58.Character.HumanoidRootPart.Position).magnitude < AuraRange then
															table.insert(t82, v)
														end
													end
												end
											end

											exitTo = nil

											while true do
												local v1190 = table.pack(v1186())

												if not v1190[1] then
													break
												end

												v = v1190[3]

												if v.Character then
													if v.Character:FindFirstChild("HumanoidRootPart") and v ~= u58.Name and v ~= LocalPlayer.Name and not table.find(t1, v.Name) and not table.find(t2, v.Name) then
														if v.Character:FindFirstChild("BodyEffects") then
															exitTo = 1

															break
														end
													end
												end
											end
										until exitTo ~= 1

										return t82
									end
								end
							end
						end

						return t82
					end
					Aura = function(p355)
						if p355 then
							CreateConnection("Aura", "Stepped", function()
								for _, v in GetPlayersInRange() do
									if v then
										if v.Character:FindFirstChild("Head") then
											if not v.Character:FindFirstChild("Head"):FindFirstChild("BloodParticle") then
												u65 = v
												task.spawn(function()
													RunService.Stepped:Wait()

													if KO(v).Value then
														Strafe(false)
														Follow(true)
													else
														Strafe(true)
														Follow(false)
													end
												end)

												if IsConnectionRunning("Aura" .. v.Name) then
													DisconnectConnection("Aura" .. v.Name)
												end

												CreateSingleConnection("Aura" .. v.Name, v.Character.DescendantAdded:Connect(function(descendant)
													if tostring(descendant) == "BloodParticle" then
														task.wait(0.01)
														descendant:Destroy()
													end
												end))
											end
										end
									end
								end
							end)
						else
							DisconnectConnection("Aura")
						end
					end
					Create(false, ".Aura", function()
						Stop()
						Aura(true)
						Follow(true)
					end)
					Create(false, "Attack!", function()
						if LocalPlayer:WaitForChild("DataFolder").Information.Crew.Value == u58:WaitForChild("DataFolder").Information.Crew.Value or LocalPlayer:WaitForChild("DataFolder").Information.Crew.Value == nil then
							u42 = true
						elseif u42 then
							u42 = false
							Chat("Warning: stand or owner is not in same crew this cmd will bug if you want to do the cmd say the cmd again.")

							return
						end

						Stop()
						u42 = true

						if Sounds == true then
							play(8655611378, true)
						end

						Noclip(true)
						killnear = true
					end)
					Create(false, "Unattack!", function()
						Stop()

						if Sounds == true then
							play(8655611378, true)
						end

						Noclip(true)
						Follow(true)
					end)
					Create(false, "Stab!", function()
						if LocalPlayer:WaitForChild("DataFolder").Information.Crew.Value == u58:WaitForChild("DataFolder").Information.Crew.Value or LocalPlayer:WaitForChild("DataFolder").Information.Crew.Value == nil then
							u42 = true
						elseif u42 then
							u42 = false
							Chat("Warning: stand or owner is not in same crew this cmd will bug if you want to do the cmd say the cmd again.")

							return
						end

						Stop()
						u42 = true
						Buying(Find_Item("[Knife]"))

						if Sounds == true then
							play(8655611378, true)
						end

						Noclip(true)
						knifenear = true
					end)
					Create(false, "Unstab!", function()
						Stop()

						if Sounds == true then
							play(8655611378, true)
						end

						Noclip(true)
						Follow(true)
					end)
					Create(false, "Gkill!", function()
						if LocalPlayer:WaitForChild("DataFolder").Information.Crew.Value == u58:WaitForChild("DataFolder").Information.Crew.Value or LocalPlayer:WaitForChild("DataFolder").Information.Crew.Value == nil then
							u42 = true
						elseif u42 then
							u42 = false
							Chat("Warning: stand or owner is not in same crew this cmd will bug if you want to do the cmd say the cmd again.")

							return
						end

						Stop()
						Chat("gunkill enabled.")
						u42 = true
						Noclip(true)
						gunnear = true
					end)
					Create(false, ".stompn", function()
						if LocalPlayer:WaitForChild("DataFolder").Information.Crew.Value == u58:WaitForChild("DataFolder").Information.Crew.Value or LocalPlayer:WaitForChild("DataFolder").Information.Crew.Value == nil then
							u42 = true
						elseif u42 then
							u42 = false
							Chat("Warning: stand or owner is not in same crew this cmd will bug if you want to do the cmd say the cmd again.")

							return
						end

						u42 = true

						if Sounds == true then
							play(8655611378, true)
						end

						Noclip(true)
						stompnear = true
					end)
					CreateTargetAbility(false, "View", function()
					end)
					CreateTargetAbility(false, "blow", function()
						KnockAndStuff()

						if connection then
							connection:Disconnect()
						end

						connection = Workspace.Players.DescendantAdded:Connect(function(descendant)
							if descendant:IsA("Weld") then
								if descendant.Name == "GRABBING_CONSTRAINT" then
									repeat
										task.wait()
									until descendant.Part0 ~= nil

									repeat
										task.wait()
									until descendant:FindFirstChildOfClass("RopeConstraint")

									local u1193
									local u1194
									local u1195
									local u1196

									spawn(function()
										if descendant.Part0:IsDescendantOf(LocalPlayer.Character) then
											descendant:FindFirstChildOfClass("RopeConstraint").Length = 9e9

											local v1197, v1198, v1199, v1200 = Align(descendant.Parent.UpperTorso, getRoot(u58), Vector3.new(0, 0, 10), Vector3.new(90, 545, 0))

											u1193 = v1197
											u1194 = v1198
											u1195 = v1199
											u1196 = v1200
											spawn(function()
												repeat
													task.wait()
													u1194.Position = Vector3.new(0, -1.2, -3.3 + 1 * math.sin(tick() * 60 / 8))
													ZeroVelocity(u66.Character)
													FCollide(u66.Character)
												until not LocalPlayer.Character.BodyEffects.Grabbed.Value
											end)
										end
									end)
									RunService.heartbeat:wait()

									local v1201 = getRoot(LocalPlayer)
									local getRoot_ = getRoot
									local v1203 = u58

									while true do
										v1201.CFrame = getRoot_(v1203).CFrame * CFrame.new(0, -15, 0)
										Noclip(true)

										if not LocalPlayer.Character.BodyEffects.Grabbed.Value then
											break
										end

										RunService.heartbeat:wait()
										v1201 = getRoot(LocalPlayer)
										getRoot_ = getRoot
										v1203 = u58
									end

									u1193:Destroy()
									u1194:Destroy()
									u1195:Destroy()
									u1196:Destroy()
									getRoot(LocalPlayer).CFrame = CFrame.new(0, 15, 213)
									Workspace.Camera.CameraSubject = getHumanoid(LocalPlayer)

									if connection then
										connection:Disconnect()
									end
								end
							end
						end)
						getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 4, 0)
						task.wait(0.3)
						MainEvent:FireServer("Grabbing", true)
					end)
					CreateTargetAbility(false, "Doggy", function()
						KnockAndStuff()

						if connection then
							connection:Disconnect()
						end

						connection = Workspace.Players.DescendantAdded:Connect(function(descendant)
							if descendant:IsA("Weld") and descendant.Name == "GRABBING_CONSTRAINT" then
								repeat
									task.wait()
								until descendant.Part0 ~= nil

								repeat
									task.wait()
								until descendant:FindFirstChildOfClass("RopeConstraint")

								local u1204
								local u1205
								local u1206
								local u1207

								spawn(function()
									if descendant.Part0:IsDescendantOf(LocalPlayer.Character) then
										descendant:FindFirstChildOfClass("RopeConstraint").Length = 9e9

										local v1208, v1209, v1210, v1211 = Align(descendant.Parent.UpperTorso, getRoot(u58), Vector3.new(0, 0, -2), Vector3.new(45, 0, 0))

										u1204 = v1208
										u1205 = v1209
										u1206 = v1210
										u1207 = v1211
										spawn(function()
											repeat
												task.wait()
												task.wait()
												u1205.Position = Vector3.new(0, -0.5, -3.8 + 1 * math.sin(tick() * 60 / 8))
												ZeroVelocity(u66.Character)
												FCollide(u66.Character)
											until not LocalPlayer.Character.BodyEffects.Grabbed.Value
										end)
									end
								end)
								RunService.heartbeat:wait()

								local v1212 = getRoot(LocalPlayer)
								local CFrame_ = getRoot(u58).CFrame
								local cFrame = CFrame.new(0, -15, 0)

								while true do
									v1212.CFrame = CFrame_ * cFrame
									Noclip(true)

									if not LocalPlayer.Character.BodyEffects.Grabbed.Value then
										break
									end

									RunService.heartbeat:wait()
									v1212 = getRoot(LocalPlayer)
									CFrame_ = getRoot(u58).CFrame
									cFrame = CFrame.new(0, -15, 0)
								end

								u1204:Destroy()
								u1205:Destroy()
								u1206:Destroy()
								u1207:Destroy()
								getRoot(LocalPlayer).CFrame = CFrame.new(0, 15, 213)

								if connection then
									connection:Disconnect()
								end
							end
						end)
						getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 4, 0)
						task.wait(0.3)
						MainEvent:FireServer("Grabbing", true)
					end)
					CreateTargetAbility(false, "rk", function()
						KnockAndStuff()
						GrabbingTARGET()
						task.wait(0.2)
						u66.Character.RightUpperLeg.Position = Vector3.new(0, -1200, 0)
						task.wait(0.5)
						MainEvent:FireServer("Grabbing")
						task.wait(0.1)
						Vanishing()
					end)
					CreateTargetAbility(false, "break", function()
						KnockAndStuff()
						GrabbingTARGET()
						task.wait(0.2)
						u66.Character.LowerTorso.Position = Vector3.new(0, -1200, 0)
						task.wait(0.5)
						MainEvent:FireServer("Grabbing")
						task.wait(0.1)
						Vanishing()
					end)
					CreateTargetAbility(false, "rk1", function()
						KnockAndStuff()
						GrabbingTARGET()
						task.wait(0.2)
						u66.Character.RightUpperLeg.Position = Vector3.new(0, -1200, 0)
						u66.Character.LeftUpperLeg.Position = Vector3.new(0, -1200, 0)
						task.wait(0.5)
						MainEvent:FireServer("Grabbing")
						task.wait(0.1)
						Vanishing()
					end)
					CreateTargetAbility(false, "rm", function()
						KnockAndStuff()
						GrabbingTARGET()
						task.wait(0.2)
						u66.Character.RightUpperArm.Position = Vector3.new(0, -1200, 0)
						u66.Character.LeftUpperArm.Position = Vector3.new(0, -1200, 0)
						u66.Character.RightUpperLeg.Position = Vector3.new(0, -1200, 0)
						u66.Character.LeftUpperLeg.Position = Vector3.new(0, -1200, 0)
						task.wait(0.5)
						MainEvent:FireServer("Grabbing")
						task.wait(0.1)
						Vanishing()
					end)
					CreateTargetAbility(false, "Bring", function()
						Bring(u66)
					end)
					CreateTargetAbility(false, "b", function()
						Bring(u66)
					end)
					CreateTargetAbility(false, "sit", function()
						u66 = u66[1]
						Stop()
						Ride()

						while true do
							task.wait()
							Cart(CFrame.new(getRoot(u66).Position + Vector3.new(0, 0, 0) + getHumanoid(u66).MoveDirection * 0.9 * getHumanoid(u66).WalkSpeed))

							if workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].Seat:FindFirstChild("SeatWeld") or getHumanoid(u66).Sit == true or KO(u66).Value == true then
								break
							elseif Workspace.Vehicles:FindFirstChild(u66.Name) or follow == true then
								break
							end
						end

						while true do
							task.wait()
							Cart(getRoot(u58).CFrame * CFrame.new(0, 0, -10))

							if workspace.OldVehicles[LocalPlayer.Name .. "BIKE"].Seat:FindFirstChild("SeatWeld") then
								if follow == true then
									break
								end
							else
								break
							end
						end

						DropCart()
						Vanish(true)
					end)
					CreateTargetAbility(false, "Smite", function()
						u66 = u66[1]
						Stop()
						Noclip(true)
						SMITE(true)
					end)
					CreateTargetAbility(false, "Knock", function()
						Stop()
						u66 = u66[1]
						EquipAttack()
						Noclip(true)
						Knocked(true)
					end)
					CreateTargetAbility(false, "K", function()
						Stop()
						u66 = u66[1]
						EquipAttack()
						Noclip(true)
						Knocked(true)
					end)
					CreateTargetAbility(false, "Stomp", function()
						Stop()
						u66 = u66[1]
						EquipAttack()
						Noclip(true)
						StompTarget(true)
					end)
					CreateTargetAbility(false, "St", function()
						Stop()
						u66 = u66[1]
						EquipAttack()
						Noclip(true)
						StompTarget(true)
					end)
					CreateTargetAbility(false, "taser", function()
						Stop()
						u66 = u66[1]
						Buying(Find_Item("[Taser]"))
						Noclip(true)
						TaserAutokill(true)
					end)
					CreateTargetAbility(false, "Autokill", function()
						Stop()
						u66 = u66[1]
						EquipAttack()
						Noclip(true)
						Kills(true)
					end)
					CreateTargetAbility(false, "Akill", function()
						Stop()
						u66 = u66[1]
						EquipAttack()
						Noclip(true)
						Kills(true)
					end)
					CreateTargetAbility(false, "Gknock", function()
						Stop()
						blocking(false)
						Noclip(true)
						GunKnock(true)
					end)
					CreateTargetAbility(false, "GK", function()
						Stop()
						blocking(false)
						Noclip(true)
						GunKnock(true)
						Strafe(true)
					end)
					CreateTargetAbility(false, "Gauto", function()
						Stop()
						blocking(false)
						Noclip(true)
						GunAutokill(true)
					end)
					CreateTargetAbility(false, "Gstomp", function()
						Stop()
						blocking(false)
						Noclip(true)
						GunStomp(true)
					end)
					CreateTargetAbility(false, "Gs", function()
						Stop()
						blocking(false)
						Noclip(true)
						GunStomp(true)
					end)
					CreateTargetAbility(false, "Gbring", function()
						GunKnock(true)
						task.wait(0.1)
						Gbring(u65)
					end)
					CreateTargetAbility(false, "Arrest", function()
						if LocalPlayer.DataFolder:FindFirstChild("Officer").Value ~= 1 then
							Chat("I am not officer" .. CustomName .. ".")
						elseif tonumber(u66.DataFolder.Information.Wanted.Value) >= 50 then
							Stop()
							u66 = u66[1]
							EquipAttack()
							Noclip(true)
							Arrest(true)
						else
							Chat("Target must have over 50 bounty.")
						end
					end)
					CreateTargetAbility(false, "KAnnoy", function()
						Stop()
						u66 = u66[1]
						Noclip(true)
						Buying(Find_Item("[Knife]"))
						KnifeAnnoy(true)
					end)
					CreateTargetAbility(false, "Annoy", function()
						Stop()
						u66 = u66[1]
						Noclip(true)
						Annoy(true)
					end)
					CreateTargetAbility(false, "Frame", function()
						u66 = u66[1]
						Noclip(true)
						Frame(true)
					end)
					Create(false, ".Unframe", function(p356)
						u71 = p356
						Noclip(false)
						Frame(false)
					end)
					SMITE = function(p357)
						if p357 then
							CreateConnection("SMITE", "Heartbeat", function()
								if u66.Character:FindFirstChild("Head") then
									getRoot(LocalPlayer).AssemblyLinearVelocity = Vector3.zero
									getRoot(LocalPlayer).AssemblyAngularVelocity = Vector3.zero
									u62 = true
									getRoot(LocalPlayer).CFrame = CFrame.new(getRoot(u66).Position + Vector3.new(0, 0, 0) + getHumanoid(u66).MoveDirection * 0.8 * getHumanoid(u66).WalkSpeed)

									local Velocity = getRoot(LocalPlayer).Velocity

									getRoot(LocalPlayer).Velocity = Vector3.new(0, -999999999, 0)
									RunService.Stepped:Wait()
									getRoot(LocalPlayer).Velocity = Velocity
								else
									Void()
								end
							end)
						else
							DisconnectConnection("SMITE")
						end
					end
					Knocked = function(p358)
						if p358 then
							CreateConnection("Knocked", "Heartbeat", function()
								if KO(u66).Value == false then
									u62 = true
									Noclip(true)
									AttackingMethod()
								elseif Attacking(LocalPlayer).Value == true then
									Void()
								else
									Vanishing()
								end
							end)
						else
							DisconnectConnection("Knocked")
						end
					end
					StompTarget = function(p359)
						if p359 then
							CreateConnection("StompTarget", "Heartbeat", function()
								if KO(u66).Value == false then
									u62 = true
									Noclip(true)
									AttackingMethod()
								elseif v63 ~= false then
									Vanishing()
								elseif Attacking(LocalPlayer).Value == true then
									getRoot(LocalPlayer).CFrame = getRoot(u66).CFrame * CFrame.new(0, 100, 0)
								else
									getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 3.2, 0)
									MainEvent:FireServer("Stomp")
									Noclip(true)

									if Dead(u66).Value == true and Attacking(LocalPlayer).Value == false then
										Vanishing()
									end
								end
							end)
						else
							DisconnectConnection("StompTarget")
						end
					end
					Kills = function(p360)
						if p360 then
							CreateConnection("Kills", "Heartbeat", function()
								if KO(u66).Value == false then
									u62 = true
									Noclip(true)
									AttackingMethod()
								elseif v63 ~= false then
									getRoot(LocalPlayer).CFrame = CFrame.new(0, -495, 0)
								elseif Attacking(LocalPlayer).Value == true then
									getRoot(LocalPlayer).CFrame = getRoot(u66).CFrame * CFrame.new(0, 100, 0)
								else
									getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 3.2, 0)
									MainEvent:FireServer("Stomp")

									if Dead(u66).Value == true then
										Void()

										if attackMode == "Combat" then
											task.wait(2.7)
											pcall(Hit)
										end
									end
								end
							end)
						else
							DisconnectConnection("Kills")
						end
					end
					Arrest = function(p361)
						if p361 then
							CreateConnection("Arrest", "Heartbeat", function()
								if KO(u66).Value == false then
									u62 = true
									Noclip(true)
									AttackingMethod()
								elseif v63 ~= false then
									Vanishing()
								elseif Attacking(LocalPlayer).Value == true then
									getRoot(LocalPlayer).CFrame = getRoot(u66).CFrame * CFrame.new(0, 100, 0)
								else
									getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, 3.2, 0)

									if LocalPlayer.Backpack:FindFirstChild("Cuff") then
										LocalPlayer.Backpack:FindFirstChild("Cuff").Parent = LocalPlayer.Character
									end

									LocalPlayer.Character:FindFirstChild("Cuff"):Activate()
									task.wait(0.7)
									Vanishing()
								end
							end)
						else
							DisconnectConnection("Arrest")
						end
					end
					Frame = function(p362)
						if p362 then
							CreateConnection("Frame", "Heartbeat", function()
								u71 = u66
							end)
						else
							DisconnectConnection("Frame")
						end
					end
					Annoy = function(p363)
						if p363 then
							CreateConnection("Annoy", "Heartbeat", function()
								if KO(u66).Value == false then
									StopHoverAnim = true
									Noclip(true)
									AnimPlayReturn(3541114300, 1, 0, 0, "Action4")
									AnimPlay({
										Id = 13850634687,
										StopCurrent = true
									})

									if LocalPlayer.Character:FindFirstChild("Combat") then
										LocalPlayer.Character:FindFirstChild("Combat"):Activate()
										LocalPlayer.Character:FindFirstChild("Combat"):Deactivate()
									else
										LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
									end

									TargetMelee(u66)
								else
									AnimPlayReturn(3541114300, 1, 0, 0, "Action4")
									AnimPlay({
										Id = 13850634687,
										StopCurrent = true
									})
									getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, -4.5, 0) * CFrame.Angles(1.5707963267948966, 0, 0)

									if LocalPlayer.Character:FindFirstChild("Combat") then
										LocalPlayer.Character:FindFirstChild("Combat"):Activate()
										LocalPlayer.Character:FindFirstChild("Combat"):Deactivate()
									else
										LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
									end
								end
							end)
						else
							DisconnectConnection("Annoy")
						end
					end
					KnifeAnnoy = function(p364)
						if p364 then
							CreateConnection("KnifeAnnoy", "Heartbeat", function()
								if KO(u66).Value == false then
									StopHoverAnim = true
									Noclip(true)
									Equip("[Knife]")
									pcall(Hit)
									TargetMelee1(u66)
								else
									getRoot(LocalPlayer).CFrame = CFrame.new(getTorso(u66).Position) * CFrame.new(0, -4.5, 0) * CFrame.Angles(1.5707963267948966, 0, 0)

									if LocalPlayer.Character:FindFirstChild("[Knife]") then
										LocalPlayer.Character:FindFirstChild("[Knife]"):Activate()
										LocalPlayer.Character:FindFirstChild("[Knife]"):Deactivate()
									else
										LocalPlayer.Backpack:FindFirstChild("[Knife]").Parent = LocalPlayer.Character
									end
								end
							end)
						else
							DisconnectConnection("KnifeAnnoy")
						end
					end
					GunKnock = function(p365)
						if p365 then
							CreateConnection("GunKnock", "Heartbeat", function()
								MultiCheck()

								if KO(u65).Value == false then
									Strafe(true)
								else
									table.remove(u66, n3)

									if n3 > #u66 then
										n3 = 1
									end

									if #u66 == 0 then
										GunKnock(false)
										Strafe(false)

										for i = 1, 10 do
											Vanish(true)
											task.wait()
										end
									end
								end
							end)
						else
							DisconnectConnection("GunKnock")
						end
					end
					GunStomp = function(p366)
						if p366 then
							CreateConnection("GunStomp", "Heartbeat", function()
								MultiCheck()

								if KO(u65).Value == false then
									Strafe(true)
								elseif v63 ~= false then
									Vanishing()
								elseif LocalPlayer.Character.BodyEffects:FindFirstChild("Reload").Value == false then
									Strafe(false)
									StompOffset(u65)
									MainEvent:FireServer("Stomp")

									if Dead(u65).Value == true then
										table.remove(u66, n3)

										if n3 > #u66 then
											n3 = 1
										end

										if #u66 == 0 then
											Strafe(false)
											Stop()

											for i = 1, 10 do
												Vanish(true)
												task.wait()
											end
										end
									end
								else
									Void()
								end
							end)
						else
							DisconnectConnection("GunStomp")
						end
					end
					GunAutokill = function(p367)
						if p367 then
							CreateConnection("GunAutokill", "Heartbeat", function()
								MultiCheck()

								if #u66 > 1 then
									local ok = not (not not u65 and not not u65.Character and not (not not Dead(u65) and Dead(u65).Value))

									if not ok then
										ok = not not u65.Character:FindFirstChild("GRABBING_CONSTRAINT")
									end

									if ok then
										n3 += 1

										if n3 > #u66 then
											n3 = 1
										end

										now = tick()
									end
								end

								if KO(u65).Value == false then
									Strafe(true)
								elseif getTorso(u65) then
									if v63 == false then
										Noclip(true)
										Strafe(false)

										if Dead(u65).Value == true then
											Void()
										elseif LocalPlayer.Character.BodyEffects:FindFirstChild("Reload").Value == false then
											MainEvent:FireServer("Stomp")
											StompOffset(u65)
										else
											Void()
										end
									else
										Noclip(true)
										Strafe(false)
									end
								else
									Void()
								end
							end)
						else
							DisconnectConnection("GunAutokill")
						end
					end
					VelocityCalcSkibidi = function(p368)
						if p368.Character then
							if p368.Character:FindFirstChild("Humanoid") then
								local Position2 = p368.Character.HumanoidRootPart.Position
								local now2 = tick()

								task.wait()

								return (p368.Character.HumanoidRootPart.Position - Position2) / (tick() - now2)
							end
						end
					end

					local t83 = {}

					InsertOn(getgenv().GlobalConnection, RunService.Heartbeat:Connect(function()
						workspace.FallenPartsDestroyHeight = (0/0)
						pcall(function()
							if u65 then
								t83[1] = VelocityCalcSkibidi(u65)
							end
						end)
						pcall(function()
							if setfflag then
								setfflag("S2PhysicsSenderRate", "23232323")
							end
						end)
					end))

					local v1222 = tick() + math.random(3, 7)
					local n30 = 0

					IsNaN = function(p369)
						return p369 ~= p369
					end
					Pullback = function(p370)
						local Position2 = p370.Position

						if not IsNaN(Position2.X) and not IsNaN(Position2.Y) and not IsNaN(Position2.Z) and not (math.abs(Position2.X) >= 2147483648) and not (math.abs(Position2.Y) >= 2147483648) and not (math.abs(Position2.Z) >= 2147483648) then
							return p370
						end

						local vector3 = Vector3.new(math.random(-5000000, 5000000), math.random(500, 2000), math.random(-5000000, 5000000))

						n30 = tick()

						return p370.new(vector3)
					end
					Strafe = function(p371)
						if p371 then
							CreateConnection("Strafe", "Heartbeat", function()
								u62 = true
								Noclip(true)

								if GunMode == "LMG" then
									AutoBuyAmmo("[LMG]", 101, 5)
								elseif GunMode == "Rifle" then
									AutoBuyAmmo("[Rifle]", 16, 5)
								elseif GunMode == "Aug" then
									AutoBuyAmmo("[AUG]", 91, 5)
								elseif GunMode == "Aug, Rifle" then
									AutoBuyAmmo("[AUG]", 91, 5)
									AutoBuyAmmo("[Rifle]", 16, 5)
								end

								local v1226 = CFrame.new(u65.Character.Head.Position + t83[1] * 0.5) * CFrame.new(math.random(-5, 5), math.random(-5, 5), math.random(-5, 5))
								local cFrame = CFrame.new(u65.Character.Head.Position + t83[1] * 0.13)

								for _, child in pairs(LocalPlayer.Character:GetChildren()) do
									if child:IsA("Tool") and child:FindFirstChild("Handle") then
										MainEvent:FireServer("ShootGun", child.Handle, v1226.Position, cFrame.Position, u65.Character.Head, Vector3.new(0, 0, -1))
									end
								end

								if not AnyGunBuying() then
									if not LocalPlayer.Character:FindFirstChildOfClass("Tool") then
										Void()
										task.spawn(function()
											RunService.Stepped:wait()
											getRoot(LocalPlayer).CFrame = CFrame.new(0, 100, 0)
										end)

										return
									end

									if not LocalPlayer.Character:FindFirstChildOfClass("Tool"):FindFirstChild("Ammo") then
										Void()
										task.spawn(function()
											RunService.Stepped:wait()
											getRoot(LocalPlayer).CFrame = CFrame.new(0, 100, 0)
										end)

										return
									elseif u65.Character:FindFirstChildWhichIsA("ForceField") then
										Void()
									elseif LocalPlayer.Character.BodyEffects:FindFirstChild("Reload").Value == false then
										CustomOffsets(CFrame.new(getRoot(u65).Position + t83[1] * 0.5) * CFrame.new(math.random(-25, 25), math.random(-25, 25), math.random(-25, 25)))
									else
										Void()
									end
								end

								task.spawn(function()
									RunService.Stepped:wait()
									getRoot(LocalPlayer).CFrame = CFrame.new(0, 100, 0)
								end)
							end)
						else
							DisconnectConnection("Strafe")
						end
					end
					MultiCheck = function()
						if type(u66) == "table" and #u66 > 0 then
							if n3 > #u66 then
								n3 = 1
							end

							u65 = u66[n3]

							if u65 and u65.Character then
								if not now then
									now = tick()
								end

								if tick() - now > 30 then
									n3 += 1

									if n3 > #u66 then
										n3 = 1
									end

									now = tick()

									return
								end

								if not connection2 then
									connection2 = u65.CharacterAdded:Connect(function()
										if #u66 > 1 then
											n3 += 1

											if n3 > #u66 then
												n3 = 1
											end

											now = tick()
										end
									end)
								end
							end
						end

						if u65.Character then
							return
						end

						Strafe(false)
						Void()
					end
					InsertOn(getgenv().GlobalConnection, RunService.Stepped:Connect(function(time, dt)
						n1 = (n1 + dt / 0.7) % 1
					end))
					TEMPLATE = function(p372)
						if p372 then
							CreateConnection("TEMPLATE", "Heartbeat", function()
							end)
						else
							DisconnectConnection("TEMPLATE")
						end
					end
					CreateSingleConnection("AntiRpg", workspace.Ignored.ChildAdded:Connect(function(child)
						if child then
							local Launcher = child:WaitForChild("Launcher")

							if Launcher then
								repeat
									task.wait()

									if (Launcher.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 30 then
										CustomOffsets(getRoot(LocalPlayer).CFrame * CFrame.new(0, 100, 0))
									end
								until not workspace.Ignored:FindFirstChild("Model")
							end
						end
					end))
					Follow = function(p373)
						if p373 then
							CreateConnection("Follow", "Heartbeat", function()
								if Position ~= "Walk" then
									Moved(u71)
								end

								if Position == "Walk" then
									u62 = true

									for _, v in ipairs({
										3541114300,
										13850634687,
										3084858603,
										3541044388,
										140008449641609,
										123739811514617,
										83301486567360,
										127124369027349,
										138668832731436,
										107501461961978,
										101871296207276
									}) do
										AnimPlay({
											Id = v,
											StopCurrent = true,
											PlaySpeed = 0
										})
									end

									if not LocalPlayer.Character.Animate.Enabled then
										LocalPlayer.Character.Animate.Enabled = true
									end

									local HumanoidRootPart = LocalPlayer.Character.HumanoidRootPart
									local HumanoidRootPart2 = u58.Character.HumanoidRootPart

									if (HumanoidRootPart.Position - HumanoidRootPart2.Position).Magnitude < 10 then
										getHumanoid(LocalPlayer):MoveTo(HumanoidRootPart2.Position + Vector3.new(2, 0, 2))
									else
										ZeroVelocity___(getRoot(LocalPlayer))
										HumanoidRootPart.CFrame = HumanoidRootPart2.CFrame * CFrame.new(5, 0, 0)
									end
								else
									MoveTo(s11_.X, s11_.Y, s11_.Z)
								end
							end)
						else
							DisconnectConnection("Follow")
						end
					end
				end

				GetBaseParts = function(p374)
					local t84 = {}

					for _, descendant in ipairs(p374:GetDescendants()) do
						if descendant:IsA("BasePart") or descendant:IsA("MeshPart") or descendant:IsA("Part") then
							table.insert(t84, descendant)
						end
					end

					return t84
				end

				local t85 = {}

				Noclip = function(p375)
					if p375 then
						if IsConnectionRunning("Noclip") then
							return
						end

						local Character = LocalPlayer.Character

						if not Character then
							return
						end

						t85 = GetBaseParts(Character)

						for _, v in ipairs(t85) do
							if v and v:IsA("BasePart") then
								local v1242 = "Noclip_" .. tostring(v)
								local n31 = 0

								task.defer(function()
									if not v or not v.Parent then
										return
									end

									CreateSingleConnection(v1242, RunService.Stepped:Connect(function()
										if not v or not v.Parent then
											return
										end

										if tick() - n31 >= 1 then
											n31 = tick()

											if v.CanCollide then
												v.CanCollide = false
											end
										end
									end))
								end)
							end
						end

						CreateConnection("Noclip", "Heartbeat", function()
							if Position == "Walk" then
								Workspace.Float.CFrame = CFrame.new(0, 30, 0)
							else
								Workspace.Float.CFrame = getRoot(LocalPlayer).CFrame * CFrame.new(0, -3.4, 0)
								getHumanoid(LocalPlayer):ChangeState(11)
								ZeroVelocity___(getRoot(LocalPlayer))
							end
						end)
					else
						DisconnectConnection("Noclip")

						for _, v in ipairs(t85) do
							if v then
								DisconnectConnection("Noclip_" .. tostring(v))
							end
						end

						Workspace.Float.CFrame = CFrame.new(0, 30, 0)
					end
				end
				mimic = function(p376)
					if p376 then
						CreateConnection("mimic", "Heartbeat", function()
							blocking(false)

							if Attacking(u58).Value == true then
								getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(0, 0, -6)
								Equip("Combat")
								Hit()
								Follow(false)
							elseif u58.Character.BodyEffects:FindFirstChild("Block") then
								Follow(false)
								MainEvent:FireServer("Block", true)
								getRoot(LocalPlayer).CFrame = getRoot(u58).CFrame * CFrame.new(0, 0, -6)
							else
								Follow(true)
								MainEvent:FireServer("Block", false)
							end
						end)
					else
						DisconnectConnection("mimic")
					end
				end
				blocking = function(p377)
					if p377 then
						CreateConnection("blocking", "Stepped", function()
							if LocalPlayer.Character:FindFirstChild("BodyEffects") then
								if LocalPlayer.Character.BodyEffects:FindFirstChild("Block") then
									LocalPlayer.Character.BodyEffects.Block:Destroy()
								end

								MainEvent:FireServer("Block", true)
								wait()
								MainEvent:FireServer("Block", false)
							end
						end)
					else
						DisconnectConnection("blocking")
					end
				end
				blocking(true)
				autopickupcash = function(p378)
					if p378 then
						CreateConnection("autopickupcash", "Heartbeat", function()
							for _, child in pairs(game:GetService("Workspace").Ignored.Drop:GetChildren()) do
								if child.Name == "MoneyDrop" and (LocalPlayer.Character.HumanoidRootPart.Position - child.Position).Magnitude <= 25 then
									fireclickdetector(child.ClickDetector)
								end
							end
						end)
					else
						DisconnectConnection("autopickupcash")
					end
				end
				autodrop = function(p379)
					if p379 then
						CreateConnection("autodrop", "Heartbeat", function()
							MainEvent:FireServer("DropMoney", "15000")
						end)
					else
						DisconnectConnection("autodrop")
					end
				end
				boxing = function(p380)
					if p380 then
						CreateConnection("boxing", "Stepped", function()
							getRoot(LocalPlayer).CFrame = CFrame.new(-279.363251, 22.5704575, -1142.79883, -0.629518926, -4.21714468e-08, -0.776985168, -6.35824335e-08, 1, -2.76080292e-09, 0.776985168, 4.76646278e-08, -0.629518926)

							if LocalPlayer.Backpack:FindFirstChild("Combat") then
								LocalPlayer.Backpack:FindFirstChild("Combat").Parent = LocalPlayer.Character
							end

							task.wait()
							LocalPlayer.Character:FindFirstChild("Combat"):Activate()
							LocalPlayer.Character:FindFirstChild("Combat"):Deactivate()
						end)
					else
						DisconnectConnection("boxing")
					end
				end
				Vanish = function(p381)
					if p381 then
						getRoot(LocalPlayer).CFrame = CFrame.new(0, 100, 0)
						CreateConnection("Vanish", "Heartbeat", function()
							Void()
						end)
					else
						DisconnectConnection("Vanish")
					end
				end

				local t86 = {
					Enum.AccessoryType.Shirt,
					Enum.AccessoryType.Sweater,
					Enum.AccessoryType.Jacket,
					Enum.AccessoryType.TShirt,
					Enum.AccessoryType.Pants,
					Enum.AccessoryType.Shorts,
					Enum.AccessoryType.DressSkirt
				}

				removeLayeredClothing = function(p382)
					for _, child in ipairs(p382:GetChildren()) do
						if child:IsA("Accessory") and table.find(t86, child.AccessoryType) then
							child:Destroy()
						end
					end
				end

				do
					local n32 = 0
					local n33 = 0
					local n34 = 0
					local n35 = 0

					Loop("Stepped", function()
						pcall(function()
							task.spawn(function()
								ping = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValueString()
								Value = tostring(ping)
								pingValue = Value:split(" ")
								PingNumber = pingValue[1]

								if AutoPrediction == true then
									u102 = PingNumber / 1000 + AttackAutoPrediction
								end

								n2 = PingNumber / 1000 + GunPrediction
							end)
							task.spawn(function()
								if tick() - n32 >= 5 then
									n32 = tick()

									local pairs_ = pairs
									local Players2 = game:GetService("Players")

									for _, player in pairs_(Players2:GetPlayers()) do
										if player and player.Character then
											if player.Character:FindFirstChildOfClass("Humanoid") then
												if player.Character:FindFirstChildOfClass("Humanoid").DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.Viewer then
													player.Character:FindFirstChildOfClass("Humanoid").DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
												end
											end
										end
									end
								end
							end)
							task.spawn(function()
								if tick() - n33 >= 1 then
									n33 = tick()

									local pairs_ = pairs
									local Players2 = game:GetService("Players")

									for _, player in pairs_(Players2:GetPlayers()) do
										if player.Character then
											removeLayeredClothing(player.Character)
										end
									end
								end
							end)
							task.spawn(function()
								if Last_STOMP____ == true then
									if KO(u58).Value == true then
										local pairs_ = pairs
										local Players2 = game:GetService("Players")

										for _, player in pairs_(Players2:GetPlayers()) do
											if player.Name ~= u58.Name and player.Name ~= LocalPlayer.Name and (player.Character.HumanoidRootPart.Position - u58.Character.HumanoidRootPart.Position).Magnitude < 5 and Dead(u58).Value == false and u66 ~= player then
												u66 = player
												print(player.Name)
											end
										end
									end
								end
							end)
							task.spawn(function()
								local v1267 = #LocalPlayer.Character:GetChildren()
								local n36 = 1
								local v1269 = v1267 + 0
								local v1270 = 1 - n36

								for i = 1, v1267 do
									if LocalPlayer.Character:GetChildren()[i] then
										if LocalPlayer.Character:GetChildren()[i]:IsA("Tool") then
											if LocalPlayer.Character:GetChildren()[i]:FindFirstChild("Handle") then
												if LocalPlayer.Character:GetChildren()[i]:FindFirstChild("Ammo") then
													if LocalPlayer.Character:GetChildren()[i]:FindFirstChild("MaxAmmo") then
														local exitTo

														repeat
															if LocalPlayer.Character:GetChildren()[i].Ammo.Value == 0 then
																MainEvent:FireServer("Reload", LocalPlayer.Character:GetChildren()[i])
															else
																local ok = LocalPlayer.Character:GetChildren()[i].MaxAmmo.Value ~= 1

																if not ok then
																	ok = LocalPlayer.Character:GetChildren()[i].Ammo.Value ~= 0
																end

																if not ok then
																	MainEvent:FireServer("Reload", LocalPlayer.Character:GetChildren()[i])
																elseif LocalPlayer.Character:GetChildren()[i].MaxAmmo.Value > 1 then
																	if LocalPlayer.Character:GetChildren()[i].Ammo.Value < 2 then
																		MainEvent:FireServer("Reload", LocalPlayer.Character:GetChildren()[i])
																	end
																end
															end

															exitTo = nil

															local exitTo2
															local Character, v1276, v1277, v1278, v1279

															while true do
																v1270 += n36

																if n36 <= 0 then
																	exitTo2 = 1

																	break
																end

																if not (v1270 <= v1269) then
																	break
																end

																i = v1270
																Character = LocalPlayer.Character

																if not Character:GetChildren()[i] then
																	continue
																end

																v1276 = LocalPlayer.Character:GetChildren()[i]

																if not v1276:IsA("Tool") then
																	continue
																end

																v1277 = LocalPlayer.Character:GetChildren()[i]

																if not v1277:FindFirstChild("Handle") then
																	continue
																end

																v1278 = LocalPlayer.Character:GetChildren()[i]

																if v1278:FindFirstChild("Ammo") then
																	v1279 = LocalPlayer.Character:GetChildren()[i]

																	if v1279:FindFirstChild("MaxAmmo") then
																		exitTo2 = 2

																		break
																	end
																end
															end

															if exitTo2 == 1 then
																if v1270 >= v1269 then
																	i = v1270

																	while true do
																		Character = LocalPlayer.Character

																		if not Character:GetChildren()[i] then
																			local exitTo7

																			while true do
																				v1270 += n36

																				if n36 <= 0 then
																					exitTo7 = 1

																					break
																				end

																				if not (v1270 <= v1269) then
																					break
																				end

																				i = v1270
																				Character = LocalPlayer.Character

																				if not Character:GetChildren()[i] then
																					continue
																				end

																				v1276 = LocalPlayer.Character:GetChildren()[i]

																				if not v1276:IsA("Tool") then
																					continue
																				end

																				v1277 = LocalPlayer.Character:GetChildren()[i]

																				if not v1277:FindFirstChild("Handle") then
																					continue
																				end

																				v1278 = LocalPlayer.Character:GetChildren()[i]

																				if v1278:FindFirstChild("Ammo") then
																					v1279 = LocalPlayer.Character:GetChildren()[i]

																					if v1279:FindFirstChild("MaxAmmo") then
																						exitTo7 = 2

																						break
																					end
																				end
																			end

																			if exitTo7 == 1 then
																				if v1270 >= v1269 then
																					i = v1270

																					continue
																				end
																			else
																				if exitTo7 == 2 then
																					exitTo = 1
																				end

																				break
																			end

																			break
																		end

																		v1276 = LocalPlayer.Character:GetChildren()[i]

																		if v1276:IsA("Tool") then
																			v1277 = LocalPlayer.Character:GetChildren()[i]

																			if v1277:FindFirstChild("Handle") then
																				v1278 = LocalPlayer.Character:GetChildren()[i]

																				if v1278:FindFirstChild("Ammo") then
																					v1279 = LocalPlayer.Character:GetChildren()[i]

																					if v1279:FindFirstChild("MaxAmmo") then
																						exitTo = 1

																						break
																					end

																					local exitTo3

																					while true do
																						v1270 += n36

																						if n36 <= 0 then
																							exitTo3 = 1

																							break
																						end

																						if not (v1270 <= v1269) then
																							break
																						end

																						i = v1270
																						Character = LocalPlayer.Character

																						if not Character:GetChildren()[i] then
																							continue
																						end

																						v1276 = LocalPlayer.Character:GetChildren()[i]

																						if not v1276:IsA("Tool") then
																							continue
																						end

																						v1277 = LocalPlayer.Character:GetChildren()[i]

																						if not v1277:FindFirstChild("Handle") then
																							continue
																						end

																						v1278 = LocalPlayer.Character:GetChildren()[i]

																						if v1278:FindFirstChild("Ammo") then
																							v1279 = LocalPlayer.Character:GetChildren()[i]

																							if v1279:FindFirstChild("MaxAmmo") then
																								exitTo3 = 2

																								break
																							end
																						end
																					end

																					if exitTo3 == 1 then
																						if v1270 >= v1269 then
																							i = v1270

																							continue
																						end
																					else
																						if exitTo3 == 2 then
																							exitTo = 1
																						end

																						break
																					end
																				else
																					local exitTo4

																					while true do
																						v1270 += n36

																						if n36 <= 0 then
																							exitTo4 = 1

																							break
																						end

																						if not (v1270 <= v1269) then
																							break
																						end

																						i = v1270
																						Character = LocalPlayer.Character

																						if not Character:GetChildren()[i] then
																							continue
																						end

																						v1276 = LocalPlayer.Character:GetChildren()[i]

																						if not v1276:IsA("Tool") then
																							continue
																						end

																						v1277 = LocalPlayer.Character:GetChildren()[i]

																						if not v1277:FindFirstChild("Handle") then
																							continue
																						end

																						v1278 = LocalPlayer.Character:GetChildren()[i]

																						if v1278:FindFirstChild("Ammo") then
																							v1279 = LocalPlayer.Character:GetChildren()[i]

																							if v1279:FindFirstChild("MaxAmmo") then
																								exitTo4 = 2

																								break
																							end
																						end
																					end

																					if exitTo4 == 1 then
																						if v1270 >= v1269 then
																							i = v1270

																							continue
																						end
																					else
																						if exitTo4 == 2 then
																							exitTo = 1
																						end

																						break
																					end
																				end
																			else
																				local exitTo5

																				while true do
																					v1270 += n36

																					if n36 <= 0 then
																						exitTo5 = 1

																						break
																					end

																					if not (v1270 <= v1269) then
																						break
																					end

																					i = v1270
																					Character = LocalPlayer.Character

																					if not Character:GetChildren()[i] then
																						continue
																					end

																					v1276 = LocalPlayer.Character:GetChildren()[i]

																					if not v1276:IsA("Tool") then
																						continue
																					end

																					v1277 = LocalPlayer.Character:GetChildren()[i]

																					if not v1277:FindFirstChild("Handle") then
																						continue
																					end

																					v1278 = LocalPlayer.Character:GetChildren()[i]

																					if v1278:FindFirstChild("Ammo") then
																						v1279 = LocalPlayer.Character:GetChildren()[i]

																						if v1279:FindFirstChild("MaxAmmo") then
																							exitTo5 = 2

																							break
																						end
																					end
																				end

																				if exitTo5 == 1 then
																					if v1270 >= v1269 then
																						i = v1270

																						continue
																					end
																				else
																					if exitTo5 == 2 then
																						exitTo = 1
																					end

																					break
																				end
																			end
																		else
																			local exitTo6

																			while true do
																				v1270 += n36

																				if n36 <= 0 then
																					exitTo6 = 1

																					break
																				end

																				if not (v1270 <= v1269) then
																					break
																				end

																				i = v1270
																				Character = LocalPlayer.Character

																				if not Character:GetChildren()[i] then
																					continue
																				end

																				v1276 = LocalPlayer.Character:GetChildren()[i]

																				if not v1276:IsA("Tool") then
																					continue
																				end

																				v1277 = LocalPlayer.Character:GetChildren()[i]

																				if not v1277:FindFirstChild("Handle") then
																					continue
																				end

																				v1278 = LocalPlayer.Character:GetChildren()[i]

																				if v1278:FindFirstChild("Ammo") then
																					v1279 = LocalPlayer.Character:GetChildren()[i]

																					if v1279:FindFirstChild("MaxAmmo") then
																						exitTo6 = 2

																						break
																					end
																				end
																			end

																			if exitTo6 == 1 then
																				if v1270 >= v1269 then
																					i = v1270

																					continue
																				end
																			else
																				if exitTo6 == 2 then
																					exitTo = 1
																				end

																				break
																			end
																		end

																		break
																	end
																end
															elseif exitTo2 == 2 then
																exitTo = 1
															end
														until exitTo ~= 1

														return
													end
												end
											end
										end
									end
								end
							end)
							task.spawn(function()
								if tick() - n34 >= 5 then
									n34 = tick()

									local pairs_ = pairs
									local core = StarterGui:GetCore("GetBlockedUserIds") or {}

									for _, v in pairs_(core) do
										if Players and Players:GetPlayerByUserId(v) then
											LocalPlayer:Kick("A fatal error occured.")
										end
									end
								end
							end)
							task.spawn(function()
								if AutoMod and tick() - n35 >= 5 then
									n35 = tick()

									for _, player in pairs(Players:GetPlayers()) do
										if player and (player:IsInGroup(10604500) or player:IsInGroup(17215700)) then
											LocalPlayer:Kick(("A Mod Is On Your Server [%s]: %s (%s)"):format(player:GetRoleInGroup(player:IsInGroup(10604500) and 10604500 or 17215700), player.DisplayName, player.Name))
										end
									end
								end
							end)
						end)
					end)
				end

				SpawnCoreBypass()
				InsertOn(getgenv().GlobalConnection, LocalPlayer.CharacterAdded:connect(function()
					Follow(false)
					Noclip(false)
					Vanish(false)
					blocking(true)
					barragepos = false
					barragepunch = false
					LocalPlayer.Character:WaitForChild("FULLY_LOADED_CHAR")
					SpawnCoreBypass()
					AntiStompReset()

					if AutoMask == true then
						MaskHide()
					end

					if Position == "Walk" then
						LocalPlayer.Character.Animate:Destroy()
						u58.Character.Animate:Clone().Parent = LocalPlayer.Character
					else
						StopAnim()
						LocalPlayer.Character.Animate.Enabled = false
					end

					pcall(ScreenGui)
					Vanish(true)

					for _, child in pairs(LocalPlayer.Backpack:GetChildren()) do
						if child:IsA("Tool") and child:FindFirstChild("Ammo") and child:FindFirstChild("MaxAmmo") then
							child.Parent = LocalPlayer.Character
						end
					end
				end))
				InsertOn(getgenv().GlobalConnection, u58.CharacterAdded:connect(function()
					u58.Character:WaitForChild("FULLY_LOADED_CHAR")
				end))
				InitPremiumSystem = function()
					task.spawn(function()
						local function v1293(p383)
							local ok, result = pcall(function()
								return loadstring(game:HttpGet(p383))()
							end)

							return ok and result or {}
						end

						local u1296 = v1293("https://i.e-z.host/p/raw/86bljewyrf")
						local u1297 = v1293("https://i.e-z.host/p/raw/frpqujuqjo")
						local u1298 = v1293("https://i.e-z.host/p/raw/b1faveyein")
						local n37 = 0
						local t87 = {}
						local u1301 = false
						local u1302 = false

						local function v1303(p384)
							local t88 = {}

							if not p384 then
								return t88
							end

							if table.find(u1297, p384) then
								table.insert(t88, "premium")
							end

							if table.find(u1296, p384) then
								table.insert(t88, "shield")
							end

							if table.find(u1298, p384) then
								table.insert(t88, "exclusive")
							end

							return t88
						end
						local function v1305(p385)
							if not p385 then
								return nil
							end

							for _, v in ipairs(p385) do
								if v == "exclusive" then
									return "exclusive"
								end
							end

							for _, v in ipairs(p385) do
								if v == "shield" then
									return "shield"
								end
							end

							for _, v in ipairs(p385) do
								if v == "premium" then
									return "premium"
								end
							end

							return nil
						end
						local function v1312(p386)
							if p386 == "premium" then
								return 1
							end

							if p386 == "shield" then
								return 2
							end

							if p386 == "exclusive" then
								return 3
							end

							return 0
						end

						-- The Premium / Shield / Exclusive chat commands (!kick, !crash, !ban, !Dropcash, !steal ...) were removed here.

						local t91 = {
							isPremium = false,
							isShieldBypass = false,
							isExclusive = false
						}
						local v1353 = v1303(u58.UserId)

						t91.isPremium = table.find(v1353, "premium") ~= nil
						t91.isShieldBypass = table.find(v1353, "shield") ~= nil
						t91.isExclusive = table.find(v1353, "exclusive") ~= nil

						if t91.isExclusive then
							u64 = true
							v136({
								Title = "Exclusive",
								ColorR = 0,
								ColorG = 255,
								ColorB = 0,
								Duration = 15
							})
						elseif t91.isShieldBypass then
							v136({
								Title = "You're Shield Bypass!",
								ColorR = 0,
								ColorG = 255,
								ColorB = 0,
								Duration = 15
							})
							u1301 = true
							u1302 = true
						elseif t91.isPremium then
							v136({
								Title = "You're Premium!",
								ColorR = 75,
								ColorG = 0,
								ColorB = 130,
								Duration = 15
							})
							u1301 = true
						end

						v136({
							Title = "loaded",
							ColorR = 0,
							ColorG = 75,
							ColorB = 130,
							Duration = 15
						})
					end)
				end
				pcall(InitPremiumSystem)
				LocalPlayer.Character.Humanoid:ChangeState(15)
				Lighting.GlobalShadows = false
				Lighting.FogEnd = 9e9
				Lighting.Brightness = 0

				if Hidescreen == true then
					state = 93
				else
					state = 94
				end
			elseif state == 93 then
				RunService:Set3dRenderingEnabled(false)
				state = 94
			end
		elseif state <= 96 then
			if state == 94 then
				if LowGraphics == true then
					state = 95
				else
					state = 96
				end
			elseif state == 95 then
				pcall(LowGFX)
				state = 96
			elseif state == 96 then
				v157, v158, v159 = pairs(Lighting:GetChildren())
				v108 = geniter(v157, v158, v159)
				state = 97
			end
		elseif state <= 99 then
			if state == 97 then
				forIter8, forState8, forControl8 = v157, v158, v159

				if type(forIter8) == 'table' then
					local forMeta8 = getmetatable(forIter8)

					if type(forMeta8) == 'table' and forMeta8['__iter'] then
						forIter8, forState8, forControl8 = (forMeta8['__iter'](forIter8))
					else
						forIter8, forState8, forControl8 = next, forIter8, nil
					end
				end

				state = 98
			elseif state == 98 then
				local v1355

				v1355, v160 = forIter8(forState8, forControl8)

				if v1355 == nil then
					state = 99
				else
					forControl8 = v1355
					state = 109
				end
			elseif state == 99 then
				InsertOn(getgenv().GlobalConnection, u58:GetPropertyChangedSignal("UserId"):connect(function()
					game.Players.LocalPlayer:Kick("please rejoin.")
				end))
				InsertOn(getgenv().GlobalConnection, LocalPlayer:GetPropertyChangedSignal("UserId"):connect(function()
					game.Players.LocalPlayer:Kick("please rejoin.")
				end))

				local UserId
				local t92 = {}

				InsertOn(getgenv().GlobalConnection, Players.PlayerRemoving:Connect(function(player)
					pcall(function()
						if player == u58 then
							if StandLeaveServerAfterOwnerLeft then
								game:Shutdown()

								return
							end

							UserId = player.UserId
							u58 = nil
							Vanish(true)
						end
					end)
					pcall(function()
						if table.find(t1, player.UserId) then
							table.remove(t1, table.find(t1, player.UserId))
							table.insert(t92, player.UserId)
						end
					end)
					pcall(function()
						for i = #u66, 1, -1 do
							if u66[i] == player then
								t3[player.Name] = true
								table.remove(u66, i)

								if n3 > #u66 then
									n3 = 1
								end
							end
						end
					end)
				end))
				InsertOn(getgenv().GlobalConnection, Players.PlayerAdded:Connect(function(player)
					pcall(function()
						if UserId and player.UserId == UserId then
							u58 = player
							UserId = nil
						end
					end)
					pcall(function()
						if table.find(t92, player.UserId) then
							table.insert(t1, player.UserId)
							table.remove(t92, table.find(t92, player.UserId))
						end
					end)
					pcall(function()
						if t3[player.Name] then
							player.CharacterAdded:Wait()
							player.Character:WaitForChild("FULLY_LOADED_CHAR")
							table.insert(u66, player)
							t3[player.Name] = nil
						end
					end)
					pcall(function()
						for _, v in pairs(Mod_Alert) do
							if player.UserId == v then
								LocalPlayer:Kick("A Mod Has Joined : " .. player.Name)
							end
						end
					end)
				end))
				v136({
					Title = "XK5NG STAND V6.0",
					Description = "Loaded",
					ColorR = 255,
					ColorG = 255,
					ColorB = 255,
					Duration = 15
				})
				task.spawn(function()
					pcall(function()
						for _, v in pairs(loadstring(game:HttpGet("https://raw.githubusercontent.com/XK5NG/XK5NG.github.io/main/Annc"))()) do
							print(v)
							v136({
								Title = v,
								ColorR = 0,
								ColorG = 0,
								ColorB = 0,
								Duration = 15
							})
							task.wait(0.1)
						end
					end)
				end)
				LocalPlayer.Chatted:Connect(function(message)
					if string.find(tostring(message):lower(), "/mute") then
						LocalPlayer:Kick("Please rejoin.")
					end
				end)
				http_request_ = http_request

				if http_request_ then
					state = 100
				else
					state = 101
				end
			end
		elseif state <= 102 then
			if state == 100 then
				v162 = tostring(game:HttpGet("https://i.e-z.host/p/raw/h7fa8969dk"))
				t7 = {}
				state = 108
			elseif state == 101 then
				http_request_ = request

				if http_request_ then
					state = 104
				else
					state = 102
				end
			elseif state == 102 then
				http_request_ = http

				if http_request_ then
					state = 103
				else
					state = 104
				end
			end
		elseif state <= 105 then
			if state == 103 then
				http_request_ = http.request
				state = 104
			elseif state == 104 then
				if http_request_ then
					state = 107
				else
					state = 105
				end
			elseif state == 105 then
				http_request_ = syn

				if http_request_ then
					state = 106
				else
					state = 107
				end
			end
		elseif state <= 108 then
			if state == 106 then
				http_request_ = syn.request
				state = 107
			elseif state == 107 then
				v162 = tostring(game:HttpGet("https://i.e-z.host/p/raw/h7fa8969dk"))
				t7 = {}
				state = 108
			elseif state == 108 then
				t7.content = ""
				embeds = { {
					title = "XK5NG STAND V6.0  |  |",
					description = "# Executor: " .. identifyexecutor() .. "\n" .. "# Time: " .. hour .. ":" .. min .. " " .. v74,
					type = "rich",
					color = tonumber(10027263),
					fields = {
						{
							name = "**Ping**",
							value = "``" .. game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValueString() .. "``",
							inline = false
						},
						{
							name = "**Stand info:** ",
							value = "``Username: " .. game:GetService("Players").LocalPlayer.Name .. "\n" .. "DisplayName: " .. tostring(game:GetService("Players").LocalPlayer.DisplayName) .. "\n" .. "UserID : " .. tostring(game:GetService("Players").LocalPlayer.UserId) .. "\n" .. "Account Age: " .. game:GetService("Players").LocalPlayer.AccountAge .. "``",
							inline = false
						},
						{
							name = "**Owner info:** ",
							value = "``Username: " .. u58.Name .. "\n" .. "DisplayName: " .. tostring(u58.DisplayName) .. "\n" .. "UserID : " .. tostring(u58.UserId) .. "\n" .. "Account Age: " .. u58.AccountAge .. "``",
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
							value = "```game:GetService('TeleportService'):TeleportToPlaceInstance(2788229376,'" .. game.JobId .. "', game.Players.LocalPlayer)```",
							inline = false
						},
						{
							name = "**(Mobile) Hold to copy**",
							value = "game:GetService('TeleportService'):TeleportToPlaceInstance(2788229376,'" .. game.JobId .. "', game.Players.LocalPlayer)",
							inline = false
						},
						{
							name = "**Link to stand profile**",
							value = "https://www.roblox.com/users/" .. game:GetService("Players").LocalPlayer.UserId .. "/profile",
							inline = false
						},
						{
							name = "**Link to owner profile**",
							value = "https://www.roblox.com/users/" .. u58.UserId .. "/profile",
							inline = false
						}
					}
				} }
				state = 125
			end
		elseif state <= 111 then
			if state == 109 then
				if v160:IsA("BlurEffect") or v160:IsA("SunRaysEffect") or v160:IsA("ColorCorrectionEffect") or v160:IsA("BloomEffect") then
					state = 110
				else
					state = 111
				end
			elseif state == 110 then
				v160.Enabled = false
				state = 98
			elseif state == 111 then
				state = 112
			end
		elseif state <= 114 then
			if state == 112 then
				if v160:IsA("DepthOfFieldEffect") then
					state = 113
				else
					state = 114
				end
			elseif state == 113 then
				v160.Enabled = false
				state = 114
			elseif state == 114 then
				state = 98
			end
		elseif state <= 117 then
			if state == 115 then
				v160 = t3323_4628_1[3]

				if v160:IsA("BlurEffect") or v160:IsA("SunRaysEffect") or v160:IsA("ColorCorrectionEffect") or v160:IsA("BloomEffect") then
					state = 113
				else
					state = 112
				end
			elseif state == 116 then
				InsertOn(getgenv().GlobalConnection, u58:GetPropertyChangedSignal("UserId"):connect(function()
					game.Players.LocalPlayer:Kick("please rejoin.")
				end))
				InsertOn(getgenv().GlobalConnection, LocalPlayer:GetPropertyChangedSignal("UserId"):connect(function()
					game.Players.LocalPlayer:Kick("please rejoin.")
				end))

				local UserId
				local t93 = {}

				InsertOn(getgenv().GlobalConnection, Players.PlayerRemoving:Connect(function(player)
					pcall(function()
						if player == u58 then
							if StandLeaveServerAfterOwnerLeft then
								game:Shutdown()

								return
							end

							UserId = player.UserId
							u58 = nil
							Vanish(true)
						end
					end)
					pcall(function()
						if table.find(t1, player.UserId) then
							table.remove(t1, table.find(t1, player.UserId))
							table.insert(t93, player.UserId)
						end
					end)
					pcall(function()
						for i = #u66, 1, -1 do
							if u66[i] == player then
								t3[player.Name] = true
								table.remove(u66, i)

								if n3 > #u66 then
									n3 = 1
								end
							end
						end
					end)
				end))
				InsertOn(getgenv().GlobalConnection, Players.PlayerAdded:Connect(function(player)
					pcall(function()
						if UserId and player.UserId == UserId then
							u58 = player
							UserId = nil
						end
					end)
					pcall(function()
						if table.find(t93, player.UserId) then
							table.insert(t1, player.UserId)
							table.remove(t93, table.find(t93, player.UserId))
						end
					end)
					pcall(function()
						if t3[player.Name] then
							player.CharacterAdded:Wait()
							player.Character:WaitForChild("FULLY_LOADED_CHAR")
							table.insert(u66, player)
							t3[player.Name] = nil
						end
					end)
					pcall(function()
						for _, v in pairs(Mod_Alert) do
							if player.UserId == v then
								LocalPlayer:Kick("A Mod Has Joined : " .. player.Name)
							end
						end
					end)
				end))
				v136({
					Title = "XK5NG STAND V6.0",
					Description = "Loaded",
					ColorR = 255,
					ColorG = 255,
					ColorB = 255,
					Duration = 15
				})
				task.spawn(function()
					pcall(function()
						for _, v in pairs(loadstring(game:HttpGet("https://raw.githubusercontent.com/XK5NG/XK5NG.github.io/main/Annc"))()) do
							print(v)
							v136({
								Title = v,
								ColorR = 0,
								ColorG = 0,
								ColorB = 0,
								Duration = 15
							})
							task.wait(0.1)
						end
					end)
				end)
				LocalPlayer.Chatted:Connect(function(message)
					if string.find(tostring(message):lower(), "/mute") then
						LocalPlayer:Kick("Please rejoin.")
					end
				end)
				http_request_ = http_request

				if http_request_ then
					state = 118
				else
					state = 117
				end
			elseif state == 117 then
				http_request_ = request
				state = 118
			end
		elseif state <= 120 then
			if state == 118 then
				if http_request_ then
					state = 121
				else
					state = 119
				end
			elseif state == 119 then
				http_request_ = http

				if http_request_ then
					state = 120
				else
					state = 121
				end
			elseif state == 120 then
				http_request_ = http.request
				state = 121
			end
		elseif state <= 123 then
			if state == 121 then
				if http_request_ then
					state = 124
				else
					state = 122
				end
			elseif state == 122 then
				http_request_ = syn

				if http_request_ then
					state = 123
				else
					state = 124
				end
			elseif state == 123 then
				http_request_ = syn.request
				state = 124
			end
		elseif state <= 126 then
			if state == 124 then
				v162 = tostring(game:HttpGet("https://i.e-z.host/p/raw/h7fa8969dk"))
				t7 = {
					content = ""
				}
				embeds = { {
					title = "XK5NG STAND V6.0  |  |",
					description = "# Executor: " .. identifyexecutor() .. "\n" .. "# Time: " .. hour .. ":" .. min .. " " .. v74,
					type = "rich",
					color = tonumber(10027263),
					fields = {
						{
							name = "**Ping**",
							value = "``" .. game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValueString() .. "``",
							inline = false
						},
						{
							name = "**Stand info:** ",
							value = "``Username: " .. game:GetService("Players").LocalPlayer.Name .. "\n" .. "DisplayName: " .. tostring(game:GetService("Players").LocalPlayer.DisplayName) .. "\n" .. "UserID : " .. tostring(game:GetService("Players").LocalPlayer.UserId) .. "\n" .. "Account Age: " .. game:GetService("Players").LocalPlayer.AccountAge .. "``",
							inline = false
						},
						{
							name = "**Owner info:** ",
							value = "``Username: " .. u58.Name .. "\n" .. "DisplayName: " .. tostring(u58.DisplayName) .. "\n" .. "UserID : " .. tostring(u58.UserId) .. "\n" .. "Account Age: " .. u58.AccountAge .. "``",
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
							value = "```game:GetService('TeleportService'):TeleportToPlaceInstance(2788229376,'" .. game.JobId .. "', game.Players.LocalPlayer)```",
							inline = false
						},
						{
							name = "**(Mobile) Hold to copy**",
							value = "game:GetService('TeleportService'):TeleportToPlaceInstance(2788229376,'" .. game.JobId .. "', game.Players.LocalPlayer)",
							inline = false
						},
						{
							name = "**Link to stand profile**",
							value = "https://www.roblox.com/users/" .. game:GetService("Players").LocalPlayer.UserId .. "/profile",
							inline = false
						},
						{
							name = "**Link to owner profile**",
							value = "https://www.roblox.com/users/" .. u58.UserId .. "/profile",
							inline = false
						}
					}
				} }
				state = 125
			elseif state == 125 then
				t7.embeds = embeds
				http_request_({
					Url = v162,
					Body = game:GetService("HttpService"):JSONEncode(t7),
					Method = "POST",
					Headers = {
						["content-type"] = "application/json"
					}
				})

				return
			elseif state == 126 then
				if v101.Name:lower() == Owner:lower() then
					state = 127
				else
					state = 67
				end
			end
		elseif state <= 129 then
			if state == 127 then
				u58 = v101
				state = 67
			elseif state == 128 then
				local game_ = game

				v91 = game_
				GetService = game_.GetService
				s1 = "Players"
				state = 129
			elseif state == 129 then
				GetService(v91, s1).LocalPlayer:Kick("Invalid data, You have been disconnected.")

				return
			end
		elseif state == 130 then
			-- Executed on the owner's own account: open the ; command bar.
			local barUrl = getgenv().DahoodBarUrl or "https://raw.githubusercontent.com/dagimthepro/Dahood/main/command-bar.lua"
			local ok, err = pcall(function()
				loadstring(game:HttpGet(barUrl))()
			end)

			if not ok then
				warn("[command bar] could not load: " .. tostring(err))
				game.StarterGui:SetCore("SendNotification", {
					Title = "Command bar",
					Text = "Could not load the bar: " .. tostring(err),
					Duration = 15
				})
			end

			return
		end
	end
end
