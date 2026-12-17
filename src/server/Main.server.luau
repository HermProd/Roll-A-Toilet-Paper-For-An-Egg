-- Starts the server side of the game: builds the map, loads players, and answers what players ask for.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(script.Parent.Remotes)
local PlayerData = require(script.Parent.PlayerData)
local Map = require(script.Parent.Map)
local Launch = require(script.Parent.Launch)
local Pets = require(script.Parent.Pets)
local Rewards = require(script.Parent.Rewards)
local Purchases = require(script.Parent.Purchases)
local Leaderboards = require(script.Parent.Leaderboards)

-- Clean up things from the old test version that may still be saved in the place
for _, name in { "Egg", "World", "NameSign", "Floor" } do
	local old = workspace:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

local pads = Map.Build()
Launch.Init(Map, pads)
for key, part in Map.Boards do
	Leaderboards.AddBoard(key, part)
end
Leaderboards.Start(PlayerData.Get)
Purchases.Start()

-- ===== What players can ask for =====
local lastAsk = {} -- [player] = os.clock() (stops spam)

local actions = {}

actions.Release = function(player, elapsed)
	return Launch.Release(player, elapsed)
end

actions.QuickLaunch = function(player)
	return Launch.QuickLaunch(player)
end

actions.CancelCharge = function(player)
	return Launch.Cancel(player)
end

actions.Upgrade = function(player, id)
	local data = PlayerData.Get(player)
	if not data then
		return { Ok = false, Error = "Still loading, try again." }
	end
	local upgrade = type(id) == "string" and Config.Upgrade(id)
	if not upgrade then
		return { Ok = false, Error = "Unknown upgrade." }
	end
	if data[upgrade.Id] >= upgrade.Max then
		return { Ok = false, Error = "That's maxed out!" }
	end
	local cost = Config.UpgradeCost(upgrade.Id, data[upgrade.Id])
	if data.Sheets < cost then
		return { Ok = false, Error = "You need " .. (cost - data.Sheets) .. " more Sheets." }
	end
	data.Sheets -= cost
	data[upgrade.Id] += 1
	PlayerData.Send(player)
	return { Ok = true, Level = data[upgrade.Id] }
end

actions.Hatch = function(player, egg, count)
	return Pets.Hatch(player, egg, count)
end
actions.Equip = function(player, id)
	return Pets.Equip(player, id)
end
actions.Unequip = function(player, id)
	return Pets.Unequip(player, id)
end
actions.EquipBest = function(player)
	return Pets.EquipBest(player)
end
actions.Favorite = function(player, id)
	return Pets.Favorite(player, id)
end
actions.Delete = function(player, id)
	return Pets.Delete(player, id)
end

actions.Combine = function(player, id)
	return Pets.Combine(player, id)
end

-- ===== Paper types =====
actions.BuyPaper = function(player, name)
	local data = PlayerData.Get(player)
	if not data or type(name) ~= "string" then
		return { Ok = false }
	end
	local paper, index = Config.PaperType(name)
	if paper.Name ~= name or paper.Secret then
		return { Ok = false, Error = "You can't buy that one." }
	end
	if data.Papers[name] then
		data.Paper = name -- (already owned: just use it)
		PlayerData.Send(player)
		return { Ok = true }
	end
	local previous = Config.PaperTypes[index - 1]
	if previous and not data.Papers[previous.Name] then
		return { Ok = false, Error = "Unlock " .. previous.Name .. " paper first." }
	end
	if data.Sheets < paper.Cost then
		return { Ok = false, Error = "You need " .. (paper.Cost - data.Sheets) .. " more Sheets." }
	end
	data.Sheets -= paper.Cost
	data.Papers[name] = true
	data.Paper = name
	PlayerData.Send(player)
	return { Ok = true, Bought = true }
end

actions.EquipPaper = function(player, name)
	local data = PlayerData.Get(player)
	if not data or type(name) ~= "string" or not data.Papers[name] then
		return { Ok = false }
	end
	data.Paper = name
	PlayerData.Send(player)
	return { Ok = true }
end

-- ===== Rebirth =====
actions.Rebirth = function(player)
	local data = PlayerData.Get(player)
	if not data then
		return { Ok = false }
	end
	if Launch.IsBusy(player) then
		return { Ok = false, Error = "Wait for your roll to stop first." }
	end
	local cost = Config.RebirthCost(data.Rebirths)
	if data.Sheets < cost then
		return { Ok = false, Error = "You need " .. (cost - data.Sheets) .. " more Sheets to rebirth." }
	end
	local unlockedBefore = data.MaxWorld
	data.Rebirths += 1
	data.Sheets = 0
	for _, upgrade in Config.Upgrades do
		data[upgrade.Id] = 1
	end
	data.MaxWorld = PlayerData.UnlockedWorlds(data)
	PlayerData.Send(player)
	Rewards.CheckAchievements(player)
	local unlocked = data.MaxWorld > unlockedBefore and Config.Worlds[data.MaxWorld].Name or nil
	if unlocked then
		Remotes.Toast:FireClient(player, "NEW WORLD UNLOCKED: " .. unlocked .. "! Open WORLDS to travel there.")
	end
	return { Ok = true, Rebirths = data.Rebirths, Unlocked = unlocked }
end

-- ===== Worlds =====
local function sendToWorld(player, w)
	local character = player.Character
	local arrive = Map.Arrivals[w]
	if character and arrive and character.PrimaryPart then
		character:PivotTo(arrive)
	end
end

actions.Travel = function(player, w)
	local data = PlayerData.Get(player)
	if not data or type(w) ~= "number" then
		return { Ok = false }
	end
	local world = Config.Worlds[w]
	if not world then
		return { Ok = false }
	end
	if data.Rebirths < world.Rebirths then
		return { Ok = false, Error = string.format("%s unlocks at %d rebirths.", world.Name, world.Rebirths) }
	end
	if Launch.IsBusy(player) then
		return { Ok = false, Error = "Wait for your roll to stop first." }
	end
	data.World = w
	sendToWorld(player, w)
	PlayerData.Send(player)
	return { Ok = true, World = w }
end

-- The player's game asks for its profile when it starts (in case it missed the first one)
actions.Hello = function(player)
	PlayerData.Send(player)
	return { Ok = PlayerData.Get(player) ~= nil }
end

-- ===== Free stuff + settings =====
actions.ClaimDaily = function(player)
	return Rewards.ClaimDaily(player)
end
actions.Redeem = function(player, code)
	return Rewards.Redeem(player, code)
end
actions.Setting = function(player, key, value)
	local data = PlayerData.Get(player)
	if not data or type(key) ~= "string" or type(value) ~= "boolean" or data.Settings[key] == nil then
		return { Ok = false }
	end
	if (key == "AutoRoll" or key == "AutoHatch") and value and not PlayerData.AutoUnlocked(data) then
		return { Ok = false, Error = "AUTO unlocks at " .. Config.Auto.Rebirths .. " rebirth!" }
	end
	data.Settings[key] = value
	PlayerData.Send(player)
	if key == "AutoRoll" and value then
		Launch.AutoNow(player) -- (if the meter is already running, let auto finish it)
	end
	return { Ok = true }
end
actions.DailyInfo = function(player)
	local data = PlayerData.Get(player)
	if not data then
		return { Ok = false }
	end
	local index, streak = Rewards.NextDailyIndex(data)
	local list = {}
	for i, reward in Config.DailyRewards do
		list[i] = Rewards.Describe(reward)
	end
	return { Ok = true, Next = index, Streak = streak, Ready = Rewards.DailyReady(data), Rewards = list, ResetIn = 86400 - os.time() % 86400 }
end

Remotes.Request.OnServerInvoke = function(player, action, ...)
	if type(action) ~= "string" or not actions[action] then
		return { Ok = false }
	end
	local now = os.clock()
	if lastAsk[player] and now - lastAsk[player] < 0.08 then
		return { Ok = false, Error = "Slow down!" }
	end
	lastAsk[player] = now
	local ok, result = pcall(actions[action], player, ...)
	if not ok then
		warn("[TP Egg] " .. action .. " failed: " .. tostring(result))
		return { Ok = false, Error = "Something went wrong, try again." }
	end
	return result
end

-- ===== Players joining and leaving =====
local function onJoin(player)
	-- respawning puts you back in the world you were in
	player.CharacterAdded:Connect(function(character)
		local data = PlayerData.Get(player)
		if data and data.World > 1 then
			task.wait(0.2)
			if character.Parent then
				sendToWorld(player, data.World)
			end
		end
	end)
	PlayerData.Load(player)
	Pets.Refresh(player)
	Purchases.CheckPasses(player)
	Rewards.CheckAchievements(player)
	local data = PlayerData.Get(player)
	if data and data.World > 1 and player.Character then
		sendToWorld(player, data.World)
	end
end
Players.PlayerAdded:Connect(onJoin)
for _, player in Players:GetPlayers() do
	task.spawn(onJoin, player)
end

Players.PlayerRemoving:Connect(function(player)
	lastAsk[player] = nil
	Leaderboards.Leave(player, PlayerData.Get(player))
	PlayerData.SaveAndRelease(player)
end)

task.spawn(function()
	while true do
		task.wait(120)
		for _, player in Players:GetPlayers() do
			task.spawn(PlayerData.Save, player)
		end
	end
end)

game:BindToClose(function()
	PlayerData.SaveAll()
end)
