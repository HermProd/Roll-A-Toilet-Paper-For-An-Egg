-- SCRIPT 2: Roll the toilet paper (click to earn Rolls)
-- Rojo puts this in: StarterPack -> ToiletPaper (Tool) -> RollScript
-- The Tool and its "Handle" part are made by default.project.json.

local tool = script.Parent
local COOLDOWN = 0.3 -- seconds between clicks, so people can't auto-click too fast
local lastClick = {}

tool.Activated:Connect(function()
	local character = tool.Parent
	local player = game.Players:GetPlayerFromCharacter(character)
	if not player then return end

	-- cooldown check
	local now = os.clock()
	if lastClick[player] and now - lastClick[player] < COOLDOWN then
		return
	end
	lastClick[player] = now

	local rolls = player.leaderstats.Rolls
	local power = player:FindFirstChild("Power")
	rolls.Value += (power and power.Value or 1)

	-- Little fun effect: the roll spins when you click
	local handle = tool:FindFirstChild("Handle")
	if handle then
		handle.CFrame = handle.CFrame * CFrame.Angles(math.rad(45), 0, 0)
	end
end)

game.Players.PlayerRemoving:Connect(function(player)
	lastClick[player] = nil
end)
