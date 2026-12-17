-- Phase 2 test: hatching eggs into pets, equipping (max 3), favorite/delete, the Sheets boost, saving,
-- the pets menu and the pets following players.
local got = {}
CLIENT_EVENTS = setmetatable({}, { __index = function(_, name) return function(player, ...) got[name .. ":" .. player.Name] = table.pack(...) end end })
SIDE = "server"
local fails = 0
local function check(ok, what)
	print((ok and "PASS " or "FAIL ") .. what)
	if not ok then fails += 1 end
end
SIM.runScript("src/server/Main.server.luau")
SIM.advance(1)
local p1 = SIM.newPlayer(101, "Jace")
LOCAL_PLAYER = p1
SIM.Players.LocalPlayer = p1
SIM.Players.PlayerAdded:Fire(p1)
SIM.advance(1)
SIDE = "client"
SIM.runScript("src/client/Main.client.luau")
SIM.advance(1)
local Server = game:GetService("ServerScriptService").Server
local Config = SIM.req(game:GetService("ReplicatedStorage").Shared.Config)
local PlayerData = SIM.req(Server.PlayerData)
local Pets = SIM.req(Server.Pets)
local Remotes = game:GetService("ReplicatedStorage").Remotes
local RunService = game:GetService("RunService")
local gui = p1.PlayerGui.TPEggUI
local function find(name, root) for _, d in (root or gui):GetDescendants() do if d.Name == name then return d end end end
local function ask(...) SIM.advance(0.2) return Remotes.Request.OnServerInvoke(p1, ...) end
local data = PlayerData.Get(p1)

-- chances add up to 100 in every egg
for _, zone in Config.Zones do
	local total = 0
	for _, pet in Config.PetsIn(zone.Egg) do total += pet.Chance end
	check(math.abs(total - 100) < 0.001 and #Config.PetsIn(zone.Egg) >= 4, zone.Egg .. " has pets adding up to 100% (" .. total .. ")")
end
-- the roll follows the chances (10000 rolls)
local counts = {}
local rng = Random.new(7)
for _ = 1, 10000 do local pet = Pets.Roll("Basic Egg", rng) counts[pet.Name] = (counts[pet.Name] or 0) + 1 end
print("  Basic Egg x10000:", counts["Toilet Paper Baby"], counts["Soap Bubble"], counts["Rubber Ducky"], counts["Plunger Pup"])
check(counts["Toilet Paper Baby"] > 5500 and counts["Toilet Paper Baby"] < 6500 and (counts["Plunger Pup"] or 0) > 40 and counts["Plunger Pup"] < 200, "chances work")

-- can't hatch eggs you don't have
check(ask("Hatch", "Basic Egg", 1).Ok == false, "no egg, no hatch")
check(ask("Hatch", "Money Egg", 1).Ok == false, "fake egg rejected")
data.Eggs["Basic Egg"] = 5
data.Eggs["Diamond Egg"] = 1
PlayerData.Send(p1)
-- hatch through the menu (the Hatch button), with the show
find("EggsButton").Activated:Fire()
SIM.advance(0.2)
check(find("Hatch1", find("Basic Egg", find("Eggs"))).Visible, "hatch button shows when you have the egg")
find("Hatch1", find("Basic Egg", find("Eggs"))).Activated:Fire()
SIM.advance(0.1)
check(find("Hatching").Visible, "hatch show starts")
SIM.advance(3)
check(find("Awesome").Visible, "pet revealed")
check(find("PetName", find("Hatching")) ~= nil, "pet card shown: " .. tostring(find("PetName", find("Hatching")) and find("PetName", find("Hatching")).Text))
find("Awesome").Activated:Fire()
SIM.advance(0.2)
check(#data.Pets == 1 and data.Eggs["Basic Egg"] == 4, "egg used, pet added")
check(#data.Equipped == 1, "first pet equipped automatically")
check(p1:GetAttribute("Pets") == data.Pets[1].Name, "equipped pet shared for others to see")
-- hatch 3
local r3 = ask("Hatch", "Basic Egg", 3)
check(r3.Ok and #r3.Pets == 3 and #data.Pets == 4 and data.Eggs["Basic Egg"] == 1, "hatch x3")
check(ask("Hatch", "Basic Egg", 3).Ok == false, "x3 needs 3 eggs")
check(#data.Equipped == 3, "only " .. Config.PetSlots .. " equipped")
local rd = ask("Hatch", "Diamond Egg", 1)
check(rd.Ok and Config.Pet(rd.Pets[1].Name).Egg == "Diamond Egg", "diamond egg gives a diamond pet: " .. rd.Pets[1].Name)
check(#data.Equipped == 3, "full slots: new pet not equipped")
local diamondId = rd.Pets[1].Id
check(ask("Equip", diamondId).Ok == false, "can't equip a 4th")
check(ask("EquipBest").Ok and table.find(data.Equipped, diamondId) ~= nil, "Equip Best picks the diamond pet")
local mult = PlayerData.PetMultiplier(data)
check(mult > 2, string.format("pet boost x%.2f", mult))
check(ask("Unequip", diamondId).Ok and #data.Equipped == 2, "unequip")
check(ask("Equip", diamondId).Ok and #data.Equipped == 3, "equip")
check(ask("Equip", 99999).Ok == false, "can't equip a pet you don't own")
-- favorite protects from delete
check(ask("Favorite", diamondId).Fav == true, "favorite")
check(ask("Delete", diamondId).Ok == false and #data.Pets == 5, "favorite can't be deleted")
ask("Favorite", diamondId)
check(ask("Delete", diamondId).Ok and #data.Pets == 4 and #data.Equipped == 2, "delete (also unequips)")
-- pets menu
find("PetsButton").Activated:Fire()
SIM.advance(0.2)
check(find("Pets").Visible, "pets menu opens")
local cards = 0
for _, d in find("PetGrid"):GetChildren() do if d.Name:sub(1, 3) == "Pet" then cards += 1 end end
check(cards == 4, "4 pet cards (" .. cards .. ")")
print("  info:", find("Info", find("Pets")).Text)
local someCard = nil
for _, d in find("PetGrid"):GetChildren() do if d.Name:sub(1, 3) == "Pet" then someCard = d end end
someCard.Activated:Fire()
SIM.advance(0.1)
check(find("Details").Visible, "pet details show")
find("DeletePet").Activated:Fire()
SIM.advance(0.2)
check(#data.Pets == 4 and find("DeletePet").Text == "Sure?", "delete asks first")
find("DeletePet").Activated:Fire()
SIM.advance(0.3)
check(#data.Pets == 3, "then deletes")
-- pets follow in the world
for _ = 1, 5 do SIM.advance(1 / 30) RunService.RenderStepped:Fire(1 / 30) end
local inWorld = #SIM.workspace.TPPets:GetChildren()
check(inWorld == #data.Equipped, "equipped pets drawn in the world (" .. inWorld .. ")")
-- boost applies to Sheets from a launch
local Map = SIM.req(Server.Map)
local before = data.Sheets
Map.Pads[1].Prompt.Triggered:Fire(p1)
SIM.advance(Config.MeterPeriod / 4)
SIM.boundActions.TPRelease(nil, Enum.UserInputState.Begin)
for _ = 1, 300 do SIM.advance(1 / 30) RunService.RenderStepped:Fire(1 / 30) end
local res = got["Result:Jace"][1]
local base = math.floor((res.Distance * Config.SheetsPerStud + Config.GradeBonus["PERFECT!"]) * PlayerData.PetMultiplier(data))
check(res.Sheets == base and data.Sheets == before + base and res.PetBoost > 1, "pets boost Sheets: +" .. res.Sheets)
-- inventory limit
for i = 1, Config.MaxPets do table.insert(data.Pets, { Id = 1000 + i, Name = "Soap Bubble", Fav = false }) end
data.Eggs["Basic Egg"] = 1
check(ask("Hatch", "Basic Egg", 1).Ok == false, "full inventory stops hatching")
-- save and load back
for _ = #data.Pets, 4, -1 do table.remove(data.Pets) end
p1.Parent = nil
SIM.Players.PlayerRemoving:Fire(p1)
SIM.advance(1)
local saved = SIM.stores[Config.SaveKey].__data["u_101"]
check(saved ~= nil and #saved.Pets == 3 and next(saved.Index) ~= nil, "pets and index saved")
print("errors:", ERRORS or 0, "fails:", fails)
