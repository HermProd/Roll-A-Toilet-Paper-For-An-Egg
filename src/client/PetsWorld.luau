-- Draws everyone's equipped pets floating behind them. The server puts the equipped pet names on each
-- player (attribute "Pets"), and every player's game draws them, so it's smooth and costs the server nothing.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local PetModels = require(script.Parent.PetModels)

local folder = Instance.new("Folder")
folder.Name = "TPPets"
folder.Parent = workspace

local entries = {} -- [player] = { Key = "a,b", Models = { model } }
local PetsWorld = { ShowOthers = true } -- (Settings: hide other players' pets)

local function clear(player)
	local entry = entries[player]
	if entry then
		for _, model in entry.Models do
			model:Destroy()
		end
		entries[player] = nil
	end
end

local function sync(player)
	local key = player:GetAttribute("Pets") or ""
	if player ~= Players.LocalPlayer and not PetsWorld.ShowOthers then
		key = ""
	end
	local entry = entries[player]
	if entry and entry.Key == key then
		return entry
	end
	clear(player)
	entry = { Key = key, Models = {} }
	for name in string.gmatch(key, "[^,]+") do
		local model = PetModels.Build(name)
		model.Parent = folder
		table.insert(entry.Models, model)
	end
	entries[player] = entry
	return entry
end

Players.PlayerRemoving:Connect(clear)

local clock = 0
RunService.RenderStepped:Connect(function(dt)
	clock += dt
	for _, player in Players:GetPlayers() do
		local entry = sync(player)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local n = #entry.Models
		for i, model in entry.Models do
			if root then
				-- in a row behind the player, bobbing up and down
				local x = (i - (n + 1) / 2) * 3.4
				local bob = math.sin(clock * 3 + i) * 0.35
				local goal = root.CFrame * CFrame.new(x, -1.4 + bob, 5 + math.abs(x) * 0.25)
				if model:GetAttribute("Placed") then
					model:PivotTo(model:GetPivot():Lerp(goal, math.clamp(dt * 8, 0, 1)))
				else
					model:SetAttribute("Placed", true) -- (first frame: start right there)
					model:PivotTo(goal)
				end
			end
		end
	end
end)

return PetsWorld
