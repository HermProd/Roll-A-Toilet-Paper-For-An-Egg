-- SCRIPT 1: Leaderstats (puts your scores on the leaderboard and saves them)
-- Rojo puts this in: ServerScriptService (as a Script)

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local saveStore = DataStoreService:GetDataStore("TPGameSave_v1")

Players.PlayerAdded:Connect(function(player)
	-- The folder MUST be called "leaderstats" (lowercase) to show on the leaderboard
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local rolls = Instance.new("IntValue")
	rolls.Name = "Rolls" -- money you get from rolling toilet paper
	rolls.Parent = leaderstats

	local eggs = Instance.new("IntValue")
	eggs.Name = "Eggs" -- how many eggs you have hatched
	eggs.Parent = leaderstats

	-- Power = how many Rolls you get per click. Pets make it bigger.
	-- It is hidden (not on the leaderboard) because it is not inside leaderstats.
	local power = Instance.new("IntValue")
	power.Name = "Power"
	power.Value = 1
	power.Parent = player

	-- Load saved data (pcall stops the game from crashing if saving is off)
	local ok, data = pcall(function()
		return saveStore:GetAsync(tostring(player.UserId))
	end)
	if ok and data then
		rolls.Value = data.Rolls or 0
		eggs.Value = data.Eggs or 0
		power.Value = data.Power or 1
	end
end)

local function save(player)
	local leaderstats = player:FindFirstChild("leaderstats")
	local power = player:FindFirstChild("Power")
	if not leaderstats or not power then return end

	pcall(function()
		saveStore:SetAsync(tostring(player.UserId), {
			Rolls = leaderstats.Rolls.Value,
			Eggs = leaderstats.Eggs.Value,
			Power = power.Value,
		})
	end)
end

Players.PlayerRemoving:Connect(save)

-- Save everyone if the server shuts down
game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		save(player)
	end
end)
