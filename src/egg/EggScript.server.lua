-- SCRIPT 3: The Egg (pay Rolls, hatch a pet, get more Power)
-- Rojo puts this in: Workspace -> Egg (Part) -> EggScript
-- The Egg part and its ProximityPrompt are made by default.project.json.

local egg = script.Parent
local prompt = egg:WaitForChild("ProximityPrompt")

local EGG_COST = 25

-- The pets! "chance" numbers add up to 100.
-- "power" is how much extra Power the pet gives you.
local pets = {
	{ name = "Bathroom Bunny",     chance = 60, power = 1 },
	{ name = "Plunger Pup",        chance = 30, power = 3 },
	{ name = "Bubble Bath Bear",   chance = 9,  power = 10 },
	{ name = "Golden Roll Dragon", chance = 1,  power = 50 },
}

prompt.ActionText = "Hatch Egg"
prompt.ObjectText = "Costs " .. EGG_COST .. " Rolls"
prompt.HoldDuration = 0.5

local function pickPet()
	local roll = math.random(1, 100)
	local total = 0
	for _, pet in ipairs(pets) do
		total += pet.chance
		if roll <= total then
			return pet
		end
	end
	return pets[1]
end

prompt.Triggered:Connect(function(player)
	local rolls = player.leaderstats.Rolls
	local eggs = player.leaderstats.Eggs
	local power = player:FindFirstChild("Power")

	if rolls.Value < EGG_COST then
		prompt.ObjectText = "Not enough Rolls! Need " .. EGG_COST
		task.wait(1.5)
		prompt.ObjectText = "Costs " .. EGG_COST .. " Rolls"
		return
	end

	rolls.Value -= EGG_COST
	eggs.Value += 1

	local pet = pickPet()
	if power then
		power.Value += pet.power
	end

	-- Show the pet name above the egg for a moment
	prompt.ObjectText = player.Name .. " got a " .. pet.name .. "! (+" .. pet.power .. " Power)"
	task.wait(2)
	prompt.ObjectText = "Costs " .. EGG_COST .. " Rolls"
end)
