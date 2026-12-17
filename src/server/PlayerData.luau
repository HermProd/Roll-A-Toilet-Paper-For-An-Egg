-- Loads and saves each player's progress. Only the server ever changes it.
-- Saves when they leave, every 2 minutes, and when the server shuts down. If someone's save couldn't be
-- read (Roblox's DataStores were down), nothing of theirs is saved that session, so it's never overwritten.
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(script.Parent.Remotes)

local PlayerData = {}

local store = nil
pcall(function()
	store = DataStoreService:GetDataStore(Config.SaveKey)
end)

local profiles = {} -- [player] = data
local canSave = {} -- [player] = true once their save loaded fine
local warned = false

local function newData()
	return {
		Sheets = Config.StartingSheets,
		Strength = 1, -- upgrade levels
		Endurance = 1,
		Best = 0, -- longest run (studs)
		Launches = 0,
		TotalDistance = 0,
		Perfects = 0,
		Eggs = {}, -- [egg name] = how many
		Pets = {}, -- { { Id, Name, Fav } }
		Equipped = {}, -- pet Ids
		NextPetId = 0,
		Hatched = 0,
		Index = {}, -- [pet name] = true once you've hatched one
		Rebirths = 0,
		Papers = { ["Basic White"] = true }, -- paper types owned
		Paper = "Basic White", -- paper type in use
		Daily = { Day = -1, Streak = 0 }, -- last day (UTC day number) a daily reward was claimed
		Achievements = {}, -- [id] = true once earned
		Codes = {}, -- [CODE] = true once used
		Boosts = {}, -- [kind] = os.time() when it runs out
		Passes = {}, -- [pass key] = true (game passes they own)
		Settings = { Sfx = true, OtherPets = true, OtherRolls = true, AutoRoll = false, AutoHatch = false },
		Receipts = {}, -- Robux purchase IDs already given (so nothing is given twice)
		World = 1, -- the world they're in (they come back to it when they rejoin)
		MaxWorld = 1, -- the furthest world unlocked
		Bests = {}, -- ["2"] = longest run in world 2... (world 1 is Best)
	}
end

function PlayerData.PetSlots(data)
	return Config.PetSlots + ((data.Passes and data.Passes.PetSlots) and Config.ExtraPetSlots or 0)
end

-- Have they unlocked AUTO (Auto Roll + Auto Hatch)?
function PlayerData.AutoUnlocked(data)
	return data.Rebirths >= Config.Auto.Rebirths or data.Passes.SmartAuto == true
end

-- How many worlds their rebirths have unlocked
function PlayerData.UnlockedWorlds(data)
	local n = 1
	for w, world in Config.Worlds do
		if data.Rebirths >= world.Rebirths then
			n = math.max(n, w)
		end
	end
	return n
end

-- Longest run in a world
function PlayerData.WorldBest(data, w)
	if w == 1 then
		return data.Best
	end
	return data.Bests[tostring(w)] or 0
end

-- Fills in anything missing or broken (old saves, bad data)
local function normalize(data)
	local fresh = newData()
	if type(data) ~= "table" then
		return fresh
	end
	for key, value in fresh do
		if type(data[key]) ~= type(value) then
			data[key] = value
		end
	end
	for name, count in data.Eggs do
		if type(name) ~= "string" or type(count) ~= "number" or count < 0 then
			data.Eggs[name] = nil
		end
	end
	-- pets: drop anything broken or no longer in the game, make sure Ids are unique
	local pets, ids = {}, {}
	for _, pet in data.Pets do
		if type(pet) == "table" and type(pet.Id) == "number" and type(pet.Name) == "string" and Config.Pet(pet.Name) and not ids[pet.Id] then
			ids[pet.Id] = true
			table.insert(pets, { Id = pet.Id, Name = pet.Name, Fav = pet.Fav == true, Gold = pet.Gold == true })
			data.NextPetId = math.max(data.NextPetId, pet.Id)
		end
	end
	data.Pets = pets
	local equipped = {}
	for _, id in data.Equipped do
		if ids[id] and not table.find(equipped, id) and #equipped < PlayerData.PetSlots(data) then
			table.insert(equipped, id)
		end
	end
	data.Equipped = equipped
	for key, value in fresh.Settings do
		if type(data.Settings[key]) ~= type(value) then
			data.Settings[key] = value
		end
	end
	for kind, ends in data.Boosts do
		if not Config.Boosts[kind] or type(ends) ~= "number" then
			data.Boosts[kind] = nil
		end
	end
	if type(data.Daily.Day) ~= "number" or type(data.Daily.Streak) ~= "number" then
		data.Daily = fresh.Daily
	end
	data.Sheets = math.max(0, math.floor(data.Sheets))
	data.Rebirths = math.max(0, math.floor(data.Rebirths))
	local papers = { ["Basic White"] = true }
	for name in data.Papers do
		if type(name) == "string" and Config.PaperType(name).Name == name then
			papers[name] = true
		end
	end
	data.Papers = papers
	data.World = math.floor(tonumber(data.World) or 1)
	if not Config.Worlds[data.World] or data.Rebirths < Config.Worlds[data.World].Rebirths then
		data.World = 1
	end
	data.MaxWorld = PlayerData.UnlockedWorlds(data)
	local bests = {}
	for key, value in data.Bests do
		local w = tonumber(key)
		if w and Config.Worlds[w] and type(value) == "number" and value == value then
			bests[tostring(w)] = math.max(0, value :: number)
		end
	end
	data.Bests = bests
	if not papers[data.Paper] then
		data.Paper = "Basic White"
	end
	for _, upgrade in Config.Upgrades do
		data[upgrade.Id] = math.clamp(math.floor(tonumber(data[upgrade.Id]) or 1), 1, upgrade.Max)
	end
	return data
end

local function save(player)
	local data = profiles[player]
	if not data or not canSave[player] or not store then
		return false
	end
	local ok, err = pcall(function()
		store:UpdateAsync("u_" .. player.UserId, function()
			return data
		end)
	end)
	if not ok then
		warn("[TP Egg] Could not save " .. player.Name .. ": " .. tostring(err))
	end
	return ok
end

function PlayerData.Load(player)
	local data, loadedOk = nil, false
	if store then
		for attempt = 1, 3 do
			local ok, result = pcall(function()
				return store:GetAsync("u_" .. player.UserId)
			end)
			if ok then
				data, loadedOk = result, true
				break
			end
			task.wait(attempt)
		end
	end
	if not loadedOk and not warned then
		warned = true
		warn("[TP Egg] Saving is OFF (Studio without API access?). Game Settings > Security > Enable Studio Access to API Services.")
	end
	if not player.Parent then
		return
	end
	profiles[player] = normalize(data)
	canSave[player] = loadedOk
	PlayerData.Send(player)
end

function PlayerData.Get(player)
	return profiles[player]
end

function PlayerData.Save(player)
	return save(player)
end

function PlayerData.SaveAndRelease(player)
	save(player)
	profiles[player] = nil
	canSave[player] = nil
end

function PlayerData.SaveAll()
	local pending = 0
	for player in profiles do
		pending += 1
		task.spawn(function()
			save(player)
			pending -= 1
		end)
	end
	local started = os.clock()
	while pending > 0 and os.clock() - started < 25 do
		task.wait(0.1)
	end
end

function PlayerData.EquippedPets(data)
	local list = {}
	for _, id in data.Equipped do
		for _, pet in data.Pets do
			if pet.Id == id then
				table.insert(list, pet)
			end
		end
	end
	return list
end

function PlayerData.PetMultiplier(data)
	return Config.PetMultiplier(PlayerData.EquippedPets(data))
end

-- Seconds left on a timed boost ("Sheets" / "Luck")
function PlayerData.BoostLeft(data, kind)
	return math.max(0, (data.Boosts[kind] or 0) - os.time())
end

-- Everything that makes a player stronger, combined (pets, paper type, rebirths, index, upgrades)
-- (world = the world they're launching in; defaults to the one they're in)
function PlayerData.Stats(data, world)
	local w = Config.Worlds[world or data.World] or Config.Worlds[1]
	local paper = Config.PaperType(data.Paper)
	local pages = Config.IndexProgress(data.Index)
	local pets = PlayerData.PetMultiplier(data)
	local rebirthSheets = 1 + data.Rebirths * Config.RebirthSheets
	local indexSheets = 1 + pages * Config.IndexBonus
	local passSheets = data.Passes.DoubleSheets and 2 or 1
	local boostSheets = PlayerData.BoostLeft(data, "Sheets") > 0 and Config.Boosts.Sheets.Multiplier or 1
	local luck = paper.Luck * (data.Passes.Lucky and Config.LuckyPass or 1) * (PlayerData.BoostLeft(data, "Luck") > 0 and Config.Boosts.Luck.Multiplier or 1)
	return {
		PetBoost = pets,
		RebirthSheets = rebirthSheets,
		IndexSheets = indexSheets,
		PaperSheets = paper.Sheets,
		WorldSheets = w.Sheets,
		Sheets = pets * paper.Sheets * rebirthSheets * indexSheets * passSheets * boostSheets * w.Sheets, -- total Sheets multiplier
		-- launch speed = LaunchSpeed x grade power x SpeedMultiplier (harder worlds slow you down)
		SpeedMultiplier = Config.UpgradeMultiplier("Strength", data.Strength) * paper.Speed * (1 + data.Rebirths * Config.RebirthPower) / w.Difficulty,
		PaperLength = Config.PaperFor(data.Endurance) * paper.Paper / w.Difficulty,
		Luck = luck,
		IndexPages = pages,
	}
end

-- What the player's own screen shows
function PlayerData.Send(player)
	local data = profiles[player]
	if not data then
		return
	end
	local levels, costs = {}, {}
	for _, upgrade in Config.Upgrades do
		levels[upgrade.Id] = data[upgrade.Id]
		costs[upgrade.Id] = data[upgrade.Id] < upgrade.Max and Config.UpgradeCost(upgrade.Id, data[upgrade.Id]) or nil
	end
	Remotes.Profile:FireClient(player, {
		Sheets = data.Sheets,
		Levels = levels,
		Costs = costs, -- (nil = maxed)
		Best = data.Best,
		Launches = data.Launches,
		Eggs = data.Eggs,
		Pets = data.Pets,
		Equipped = data.Equipped,
		PetMultiplier = PlayerData.PetMultiplier(data),
		Index = data.Index,
		Rebirths = data.Rebirths,
		RebirthCost = Config.RebirthCost(data.Rebirths),
		Papers = data.Papers,
		Paper = data.Paper,
		Stats = PlayerData.Stats(data),
		PetSlots = PlayerData.PetSlots(data),
		Boosts = { Sheets = PlayerData.BoostLeft(data, "Sheets"), Luck = PlayerData.BoostLeft(data, "Luck") },
		Achievements = data.Achievements,
		Settings = data.Settings,
		Passes = data.Passes,
		Perfects = data.Perfects,
		Hatched = data.Hatched,
		TotalDistance = data.TotalDistance,
		DailyReady = PlayerData.DailyReady and PlayerData.DailyReady(data) or false,
		DailyStreak = data.Daily.Streak,
		World = data.World,
		MaxWorld = data.MaxWorld,
		Bests = data.Bests,
		AutoUnlocked = PlayerData.AutoUnlocked(data),
	})
	-- the leaderboard (Tab / the player list)
	local stats = player:FindFirstChild("leaderstats")
	if not stats then
		stats = Instance.new("Folder")
		stats.Name = "leaderstats"
		for _, name in { "Best", "Rebirths", "Sheets" } do
			local value = Instance.new("IntValue")
			value.Name = name
			value.Parent = stats
		end
		stats.Parent = player
	end
	stats.Best.Value = math.floor(data.Best)
	stats.Sheets.Value = math.min(data.Sheets, 2 ^ 53)
	stats.Rebirths.Value = data.Rebirths
end

PlayerData._normalize = normalize -- (for tests)

return PlayerData
