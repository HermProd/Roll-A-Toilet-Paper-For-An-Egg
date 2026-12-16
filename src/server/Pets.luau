-- Pets: hatching eggs, equipping, favoriting and deleting. All on the server: the server picks what hatches
-- (players can't choose), and equipped pets boost the Sheets you earn.
-- Each pet a player owns: { Id = number, Name = string, Fav = bool }. data.Equipped = { pet Ids }.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local PlayerData = require(script.Parent.PlayerData)

local Pets = {}

local rng = Random.new()

function Pets.Roll(egg, random)
	local list = Config.PetsIn(egg)
	local total = 0
	for _, pet in list do
		total += pet.Chance
	end
	local pick = (random or rng):NextNumber() * total
	for _, pet in list do
		pick -= pet.Chance
		if pick <= 0 then
			return pet
		end
	end
	return list[#list]
end

local function find(data, id)
	for i, pet in data.Pets do
		if pet.Id == id then
			return pet, i
		end
	end
	return nil
end

local function isEquipped(data, id)
	return table.find(data.Equipped, id) ~= nil
end

-- Names of the equipped pets (everyone's game reads this to draw the pets following you)
function Pets.EquippedNames(data)
	local names = {}
	for _, id in data.Equipped do
		local pet = find(data, id)
		if pet then
			table.insert(names, pet.Name)
		end
	end
	return names
end

function Pets.Multiplier(data)
	return Config.PetMultiplier(Pets.EquippedNames(data))
end

local function changed(player, data)
	player:SetAttribute("Pets", table.concat(Pets.EquippedNames(data), ","))
	PlayerData.Send(player)
end

function Pets.Refresh(player)
	local data = PlayerData.Get(player)
	if data then
		player:SetAttribute("Pets", table.concat(Pets.EquippedNames(data), ","))
	end
end

function Pets.Hatch(player, egg, count)
	local data = PlayerData.Get(player)
	if not data then
		return { Ok = false, Error = "Still loading, try again." }
	end
	if type(egg) ~= "string" or #Config.PetsIn(egg) == 0 then
		return { Ok = false, Error = "That's not an egg." }
	end
	count = (count == 3) and 3 or 1
	if (data.Eggs[egg] or 0) < count then
		return { Ok = false, Error = count == 1 and "You don't have that egg yet. Roll farther to win one!" or "You need 3 of that egg." }
	end
	if #data.Pets + count > Config.MaxPets then
		return { Ok = false, Error = "Your pet inventory is full! Delete some pets first." }
	end
	data.Eggs[egg] -= count
	if data.Eggs[egg] <= 0 then
		data.Eggs[egg] = nil
	end
	local hatched = {}
	for _ = 1, count do
		local pet = Pets.Roll(egg)
		data.NextPetId += 1
		local owned = { Id = data.NextPetId, Name = pet.Name, Fav = false }
		table.insert(data.Pets, owned)
		data.Hatched += 1
		data.Index[pet.Name] = true
		-- free slot? put it on right away
		if #data.Equipped < Config.PetSlots then
			table.insert(data.Equipped, owned.Id)
		end
		table.insert(hatched, { Id = owned.Id, Name = pet.Name })
	end
	changed(player, data)
	return { Ok = true, Pets = hatched }
end

function Pets.Equip(player, id)
	local data = PlayerData.Get(player)
	if not data or not find(data, id) then
		return { Ok = false }
	end
	if isEquipped(data, id) then
		return { Ok = true }
	end
	if #data.Equipped >= Config.PetSlots then
		return { Ok = false, Error = "You can only equip " .. Config.PetSlots .. " pets. Unequip one first." }
	end
	table.insert(data.Equipped, id)
	changed(player, data)
	return { Ok = true }
end

function Pets.Unequip(player, id)
	local data = PlayerData.Get(player)
	local i = data and table.find(data.Equipped, id)
	if not i then
		return { Ok = false }
	end
	table.remove(data.Equipped, i)
	changed(player, data)
	return { Ok = true }
end

function Pets.EquipBest(player)
	local data = PlayerData.Get(player)
	if not data then
		return { Ok = false }
	end
	local sorted = table.clone(data.Pets)
	table.sort(sorted, function(a, b)
		return Config.Pet(a.Name).Boost > Config.Pet(b.Name).Boost
	end)
	data.Equipped = {}
	for i = 1, math.min(Config.PetSlots, #sorted) do
		table.insert(data.Equipped, sorted[i].Id)
	end
	changed(player, data)
	return { Ok = true }
end

function Pets.Favorite(player, id)
	local data = PlayerData.Get(player)
	local pet = data and find(data, id)
	if not pet then
		return { Ok = false }
	end
	pet.Fav = not pet.Fav
	changed(player, data)
	return { Ok = true, Fav = pet.Fav }
end

function Pets.Delete(player, id)
	local data = PlayerData.Get(player)
	local pet, index = nil, nil
	if data then
		pet, index = find(data, id)
	end
	if not pet then
		return { Ok = false }
	end
	if pet.Fav then
		return { Ok = false, Error = "That pet is a favorite. Unfavorite it first." }
	end
	table.remove(data.Pets, index)
	local e = table.find(data.Equipped, id)
	if e then
		table.remove(data.Equipped, e)
	end
	changed(player, data)
	return { Ok = true }
end

return Pets
