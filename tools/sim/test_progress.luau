-- Phase 3 test: paper types, rebirth, luck, golden pets (combine), index pages + Secret paper, and the menus.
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
local Map = SIM.req(Server.Map)
local Remotes = game:GetService("ReplicatedStorage").Remotes
local RunService = game:GetService("RunService")
local gui = p1.PlayerGui.TPEggUI
local function find(name, root) for _, d in (root or gui):GetDescendants() do if d.Name == name then return d end end end
local function ask(...) SIM.advance(0.2) return Remotes.Request.OnServerInvoke(p1, ...) end
local data = PlayerData.Get(p1)
local function launch()
	Map.Pads[1].Prompt.Triggered:Fire(p1)
	SIM.advance(Config.MeterPeriod / 4)
	SIM.boundActions.TPRelease(nil, Enum.UserInputState.Begin)
	for _ = 1, 600 do SIM.advance(1 / 30) RunService.RenderStepped:Fire(1 / 30) if got["Result:Jace"] then break end end
	local r = got["Result:Jace"]
	got["Result:Jace"] = nil
	local roll = got["Roll:ALL"]
	if find("Continue").Visible then find("Continue").Activated:Fire() end
	SIM.advance(0.5)
	return r and r[1], roll and roll[1]
end

-- ===== paper =====
local base, baseRoll = launch()
check(base ~= nil and baseRoll.PaperType == "Basic White", "starts with Basic White paper")
check(ask("BuyPaper", "Golden").Ok == false and not data.Papers.Golden, "can't buy Golden without Sheets")
check(ask("BuyPaper", "Rainbow").Ok == false, "can't skip ahead to Rainbow")
data.Sheets = 3000
local r = ask("BuyPaper", "Golden")
check(r.Ok and data.Papers.Golden and data.Paper == "Golden" and data.Sheets == 3000 - 2500, "buy Golden paper (and use it)")
check(ask("BuyPaper", "Secret").Ok == false and not data.Papers.Secret, "Secret paper can't be bought")
local golden, goldenRoll = launch()
check(goldenRoll.PaperType == "Golden" and golden.Distance > base.Distance, string.format("Golden paper rolls farther (%.1f vs %.1f)", golden.Distance, base.Distance))
check(ask("EquipPaper", "Basic White").Ok and data.Paper == "Basic White", "switch back to Basic White")
check(ask("EquipPaper", "Cosmic").Ok == false, "can't use paper you don't own")
ask("EquipPaper", "Golden")
-- paper menu
find("PaperButton").Activated:Fire()
SIM.advance(0.2)
check(find("Paper").Visible, "paper menu opens")
check(find("Get", find("Golden", find("PaperList"))).Text == "IN USE", "Golden shows IN USE")
check(find("Get", find("Diamond", find("PaperList"))).Text == "Locked", "Diamond locked until Rainbow")
find("ClosePaper").Activated:Fire()

-- ===== rebirth =====
data.Strength, data.Endurance = 10, 8
data.Sheets = 100
check(ask("Rebirth").Ok == false and data.Rebirths == 0, "can't rebirth without Sheets")
data.Sheets = Config.RebirthCost(0) + 5
r = ask("Rebirth")
check(r.Ok and data.Rebirths == 1 and data.Sheets == 0 and data.Strength == 1 and data.Endurance == 1, "rebirth resets Sheets and upgrades")
check(data.Papers.Golden and data.Paper == "Golden", "rebirth keeps paper")
check(PlayerData.Stats(data).RebirthSheets == 1 + Config.RebirthSheets, "rebirth Sheets bonus")
local after = launch()
check(after.Distance > golden.Distance, string.format("rebirth launches harder (%.1f vs %.1f)", after.Distance, golden.Distance))
check(Config.RebirthCost(1) > Config.RebirthCost(0), "next rebirth costs more: " .. Config.RebirthCost(1))
find("RebirthButton").Activated:Fire()
SIM.advance(0.2)
check(find("Rebirth").Visible and find("Count", find("Rebirth")).Text == "Rebirths: 1", "rebirth menu shows the count")
find("CloseRebirth").Activated:Fire()

-- ===== luck =====
local c1 = Pets.Chances("Basic Egg", 1)
local c2 = Pets.Chances("Basic Egg", 2)
check(c2[4].Chance > c1[4].Chance * 1.5 and c2[1].Chance < c1[1].Chance, string.format("luck makes rare pets likelier (%.2f%% -> %.2f%%)", c1[4].Chance, c2[4].Chance))

-- ===== golden pets =====
data.Pets, data.Equipped = {}, {}
for i = 1, 6 do table.insert(data.Pets, { Id = 500 + i, Name = "Rubber Ducky", Fav = false, Gold = false }) end
table.insert(data.Pets, { Id = 600, Name = "Soap Bubble", Fav = false, Gold = false })
data.Equipped = { 501 }
data.Pets[2].Fav = true -- a favorite isn't used up
r = ask("Combine", 600)
check(r.Ok == false, "need 5 to combine")
r = ask("Combine", 501)
check(r.Ok and #data.Pets == 3, "5 Rubber Duckies -> 1 golden (" .. #data.Pets .. " pets left)")
local goldPet = nil
for _, pet in data.Pets do if pet.Gold then goldPet = pet end end
check(goldPet ~= nil and table.find(data.Equipped, goldPet.Id) ~= nil, "golden pet equipped in place of the used one")
check(math.abs(Config.PetBoost("Rubber Ducky", true) - (1 + 0.2 * Config.GoldBoost)) < 0.001, "golden boost x" .. Config.PetBoost("Rubber Ducky", true))
check(string.find(p1:GetAttribute("Pets"), "Rubber Ducky*", 1, true) ~= nil, "others see it as golden")
check(ask("Combine", goldPet.Id).Ok == false, "can't combine a golden pet")

-- ===== index =====
data.Index = {}
for _, pet in Config.PetsIn("Basic Egg") do data.Index[pet.Name] = true end
check(Config.IndexProgress(data.Index) == 1 and PlayerData.Stats(data).IndexSheets == 1 + Config.IndexBonus, "a finished page adds Sheets")
for _, pet in Config.Pets do data.Index[pet.Name] = true end
data.Index["The Golden Throne"] = nil
data.Eggs["Basic Egg"] = 1
local savedRoll = Pets.Roll
-- force the last missing pet to hatch
Pets.Roll = function() return Config.Pet("The Golden Throne") end
data.Eggs["Secret Egg"] = 1
r = ask("Hatch", "Secret Egg", 1)
Pets.Roll = savedRoll
check(r.Ok and data.Papers.Secret == true and #r.Notes >= 1, "finishing the index unlocks Secret paper")
check(r.Pets[1].New == true, "new pet flagged NEW")
SIM.advance(3)
if find("Awesome").Visible then find("Awesome").Activated:Fire() end
SIM.advance(0.3)
check(ask("EquipPaper", "Secret").Ok and data.Paper == "Secret", "use Secret paper")
find("IndexButton").Activated:Fire()
SIM.advance(0.2)
check(find("Index").Visible, "index opens")
print("  index:", find("Info", find("Index")).Text)
check(find("PetName", find("Plunger Pup", find("IndexList"))).Text == "Plunger Pup", "found pets show their name")

-- ===== saving =====
p1.Parent = nil
SIM.Players.PlayerRemoving:Fire(p1)
SIM.advance(1)
local saved = SIM.stores[Config.SaveKey].__data["u_101"]
check(saved and saved.Rebirths == 1 and saved.Papers.Secret and saved.Paper == "Secret", "rebirths and paper saved")
print("errors:", ERRORS or 0, "fails:", fails)
