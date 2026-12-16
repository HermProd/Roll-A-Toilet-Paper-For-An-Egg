-- Starts the server side of the game: builds the map, loads players, and answers what players ask for.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(script.Parent.Remotes)
local PlayerData = require(script.Parent.PlayerData)
local Map = require(script.Parent.Map)
local Launch = require(script.Parent.Launch)
local Pets = require(script.Parent.Pets)

-- Clean up things from the old test version that may still be saved in the place
for _, name in { "Egg", "World", "NameSign", "Floor" } do
	local old = workspace:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

local pads = Map.Build()
Launch.Init(Map, pads)

-- ===== What players can ask for =====
local lastAsk = {} -- [player] = os.clock() (stops spam)

local actions = {}

actions.Release = function(player, elapsed)
	return Launch.Release(player, elapsed)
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
	PlayerData.Load(player)
	Pets.Refresh(player)
end
Players.PlayerAdded:Connect(onJoin)
for _, player in Players:GetPlayers() do
	task.spawn(onJoin, player)
end

Players.PlayerRemoving:Connect(function(player)
	lastAsk[player] = nil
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
