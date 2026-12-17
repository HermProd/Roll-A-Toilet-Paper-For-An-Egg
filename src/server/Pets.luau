-- Pets: hatching eggs, equipping, favoriting and deleting. All on the server: the server picks what hatches
-- (players can't choose), and equipped pets boost the Sheets you earn.
-- Each pet a player owns: { Id = number, Name = string, Fav = bool, Gold = bool }. data.Equipped = { pet Ids }.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local PlayerData = require(script.Parent.PlayerData)
local Rewards = require(script.Parent.Rewards)

local Pets = {}

local rng = Random.new()

-- The chances for an egg with this much luck: rarer pets get a bigger push (the Nth pet of an egg gets
-- Chance x luck^((N-1)/2)), then it's all scaled back to 100%. Luck x2 about doubles the rarest pet's chance.
function Pets.Chances(egg, luck)
	local list = Config.PetsIn(egg)
	local weights, total = {}, 0
	for i, pet in list do
		weights[i] = pet.Chance * (luck or 1) ^ ((i - 1) / 2)
		total += weights[i]
	end
	local out = {}
	for i, pet in list do
		out[i] = { Pet = pet, Chance = weights[i] / total * 100 }
	end
	return out
end

function Pets.Roll(egg, random, luck)
	local chances = Pets.Chances(egg, luck)
	local pick = (random or rng):NextNumber() * 100
	for _, entry in chances do
		pick -= entry.Chance
		if pick <= 0 then
			return entry.Pet
		end
	end
	return chances[#chances].Pet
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

-- Names of the equipped pets (everyone's game reads this to draw the pets following you). Golden = "Name*"
function Pets.EquippedNames(data)
	local names = {}
	for _, pet in PlayerData.EquippedPets(data) do
		table.insert(names, pet.Name .. (pet.Gold and "*" or ""))
	end
	return names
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
	local luck = PlayerData.Stats(data).Luck
	local pagesBefore, allBefore = Config.IndexProgress(data.Index)
	for _ = 1, count do
		local pet = Pets.Roll(egg, nil, luck)
		local gold = rng:NextNumber() < Config.GoldChance
		data.NextPetId += 1
		local owned = { Id = data.NextPetId, Name = pet.Name, Fav = false, Gold = gold }
		table.insert(data.Pets, owned)
		data.Hatched += 1
		local isNew = not data.Index[pet.Name]
		data.Index[pet.Name] = true
		-- free slot? put it on right away
		if #data.Equipped < PlayerData.PetSlots(data) then
			table.insert(data.Equipped, owned.Id)
		end
		table.insert(hatched, { Id = owned.Id, Name = pet.Name, Gold = gold, New = isNew })
	end
	-- index rewards
	local pagesAfter, allDone = Config.IndexProgress(data.Index)
	local bathroomDone = Config.WorldIndexDone(data.Index, 1)
	local notes = {}
	if pagesAfter > pagesBefore then
		table.insert(notes, "Index page complete! +" .. math.floor(Config.IndexBonus * 100) .. "% Sheets forever")
	end
	if bathroomDone and not data.Papers.Secret then
		data.Papers.Secret = true
		table.insert(notes, "You found every Bathroom pet! You unlocked SECRET paper!")
	end
	if allDone and not allBefore then
		table.insert(notes, "You completed the WHOLE index in every world! LEGEND!")
	end
	changed(player, data)
	task.delay(3, Rewards.CheckAchievements, player) -- (after the hatch show)
	return { Ok = true, Pets = hatched, Notes = notes }
end

function Pets.Equip(player, id)
	local data = PlayerData.Get(player)
	if not data or not find(data, id) then
		return { Ok = false }
	end
	if isEquipped(data, id) then
		return { Ok = true }
	end
	if #data.Equipped >= PlayerData.PetSlots(data) then
		return { Ok = false, Error = "You can only equip " .. PlayerData.PetSlots(data) .. " pets. Unequip one first." }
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
		return Config.PetBoost(a.Name, a.Gold) > Config.PetBoost(b.Name, b.Gold)
	end)
	data.Equipped = {}
	for i = 1, math.min(PlayerData.PetSlots(data), #sorted) do
		table.insert(data.Equipped, sorted[i].Id)
	end
	changed(player, data)
	return { Ok = true }
end

-- 5 of the same (non-golden, non-favorite) pet -> 1 golden one
function Pets.Combine(player, id)
	local data = PlayerData.Get(player)
	local target = data and find(data, id)
	if not target then
		return { Ok = false }
	end
	if target.Gold then
		return { Ok = false, Error = "That pet is already golden!" }
	end
	-- use unequipped copies first, the one you picked last
	local copies = {}
	for _, pet in data.Pets do
		if pet.Name == target.Name and not pet.Gold and not pet.Fav and pet.Id ~= target.Id then
			table.insert(copies, pet)
		end
	end
	table.sort(copies, function(a, b)
		return not isEquipped(data, a.Id) and isEquipped(data, b.Id)
	end)
	if target.Fav then
		return { Ok = false, Error = "Unfavorite it first." }
	end
	if #copies + 1 < Config.CombineCount then
		return { Ok = false, Error = "You need " .. Config.CombineCount .. " " .. target.Name .. " (not favorites) to make a golden one." }
	end
	local used = { target }
	for i = 1, Config.CombineCount - 1 do
		table.insert(used, copies[i])
	end
	local wasEquipped = false
	for _, pet in used do
		local _, index = find(data, pet.Id)
		table.remove(data.Pets, index)
		local e = table.find(data.Equipped, pet.Id)
		if e then
			wasEquipped = true
			table.remove(data.Equipped, e)
		end
	end
	data.NextPetId += 1
	local golden = { Id = data.NextPetId, Name = target.Name, Fav = false, Gold = true }
	table.insert(data.Pets, golden)
	if wasEquipped or #data.Equipped < PlayerData.PetSlots(data) then
		table.insert(data.Equipped, golden.Id)
	end
	changed(player, data)
	return { Ok = true, Id = golden.Id }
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
