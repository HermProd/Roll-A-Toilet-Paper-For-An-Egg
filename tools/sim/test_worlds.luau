-- Phase 5 test: worlds (unlock by rebirths, travel, harder rolls, more Sheets, own eggs/pets/bests, menus).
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
local Map = SIM.req(Server.Map)
local Remotes = game:GetService("ReplicatedStorage").Remotes
local RunService = game:GetService("RunService")
local gui = p1.PlayerGui.TPEggUI
local function find(name, root) for _, d in (root or gui):GetDescendants() do if d.Name == name then return d end end end
local function ask(...) SIM.advance(0.2) return Remotes.Request.OnServerInvoke(p1, ...) end
local data = PlayerData.Get(p1)
local function launch(padIndex)
	got["Charge:Jace"] = nil
	Map.Pads[padIndex].Prompt.Triggered:Fire(p1)
	SIM.advance(0.1)
	if not got["Charge:Jace"] then
		return nil
	end
	SIM.advance(Config.MeterPeriod / 4 - 0.1)
	SIM.boundActions.TPRelease(nil, Enum.UserInputState.Begin)
	for _ = 1, 900 do SIM.advance(1 / 30) RunService.RenderStepped:Fire(1 / 30) if got["Result:Jace"] then break end end
	local r = got["Result:Jace"]
	got["Result:Jace"] = nil
	local roll = got["Roll:ALL"]
	if find("Continue").Visible then find("Continue").Activated:Fire() end
	SIM.advance(0.5)
	return r and r[1], roll and roll[1]
end

-- ===== config =====
check(#Config.Worlds == 4, "4 worlds")
local names, eggs, ok = {}, 0, true
for w, world in Config.Worlds do
	for _, zone in world.Zones do
		eggs += 1
		local pets = Config.PetsIn(zone.Egg)
		local total = 0
		for _, pet in pets do total += pet.Chance end
		if #pets ~= 4 or math.abs(total - 100) > 0.01 then ok = false print("  bad egg", zone.Egg, #pets, total) end
		local z, ww = Config.EggZone(zone.Egg)
		if z ~= zone or ww ~= w then ok = false end
	end
	if w > 1 and (world.Rebirths <= Config.Worlds[w - 1].Rebirths or world.Sheets <= Config.Worlds[w - 1].Sheets) then ok = false end
end
for _, pet in Config.Pets do
	if names[pet.Name] then ok = false print("  duplicate pet", pet.Name) end
	names[pet.Name] = true
	if not Config.EggZone(pet.Egg) then ok = false print("  pet in unknown egg", pet.Name) end
end
check(ok, "every world egg has 4 pets adding to 100%, worlds get harder to unlock and pay more")
check(eggs == 15 and #Config.Pets == 60, "15 eggs and 60 pets (" .. eggs .. ", " .. #Config.Pets .. ")")
check(Config.ZoneAt(800, 2) == 2 and select(2, Config.ZoneAt(800, 2)).Egg == "Chandelier Egg", "zones per world")
check(Config.ZoneAt(800) == 4, "world 1 zones unchanged")

-- ===== map =====
check(#Map.Pads == 16 and Map.Pads[5].World == 2 and Map.Pads[16].World == 4, "pads for every world")
check(Map.Pads[5].Lane == Config.WorldX(2) + Config.Track.Lanes[1], "world 2 pads sit beside world 1")
check(Map.Arrivals[2] ~= nil and Map.Arrivals[4] ~= nil, "every world has an arrival spot")

-- ===== locked =====
local r = ask("Travel", 2)
check(r.Ok == false and data.World == 1, "can't travel to a locked world")
check(launch(5) == nil, "can't launch from a locked world's pad")
check(ask("Travel", 9).Ok == false and ask("Travel", "2").Ok == false, "bad world numbers are refused")

-- ===== World 1 run for comparison =====
data.Strength, data.Endurance = 30, 30
local base = launch(1)
check(base ~= nil and base.World == 1, "world 1 launch")

-- ===== unlock by rebirth =====
data.Rebirths = Config.Worlds[2].Rebirths - 1
data.Sheets = Config.RebirthCost(data.Rebirths) + 10
r = ask("Rebirth")
check(r.Ok and r.Unlocked == "The Mansion" and data.MaxWorld == 2, "rebirth unlocks The Mansion")
check(got["Toast:Jace"] and tostring(got["Toast:Jace"][1]):find("NEW WORLD") ~= nil, "new world toast")
r = ask("Travel", 2)
check(r.Ok and data.World == 2, "travel to The Mansion")
data.Strength, data.Endurance = 30, 30
local res, roll = launch(5)
check(res ~= nil and res.World == 2 and roll.World == 2, "launch in world 2")
local stats1, stats2 = PlayerData.Stats(data, 1), PlayerData.Stats(data, 2)
check(math.abs(stats2.Sheets / stats1.Sheets - Config.Worlds[2].Sheets) < 0.001, "world 2 pays x" .. Config.Worlds[2].Sheets .. " Sheets")
check(stats2.SpeedMultiplier < stats1.SpeedMultiplier and stats2.PaperLength < stats1.PaperLength, "world 2 rolls are harder")
local _, zone = Config.ZoneAt(res.Distance, 2)
check(res.Egg == zone.Egg and data.Eggs[zone.Egg] ~= nil, "won a world 2 egg: " .. res.Egg .. string.format(" (%.0f studs)", res.Distance))
check(data.Bests["2"] == res.Distance and data.Best == base.Distance, "world 2 has its own best")
check(res.NewRecord == true, "first world 2 run is a record")
-- hatch a world 2 egg
data.Eggs["Royal Egg"] = 2
PlayerData.Send(p1)
r = ask("Hatch", "Royal Egg", 1)
check(r.Ok and Config.Pet(r.Pets[1].Name).Egg == "Royal Egg", "hatch a Royal Egg: " .. (r.Pets and r.Pets[1].Name or "?"))

-- ===== client =====
SIM.advance(0.5)
find("WorldsButton").Activated:Fire()
SIM.advance(0.2)
check(find("Worlds").Visible, "worlds menu opens")
check(find("Travel", find("WorldCard2")).Text == "YOU ARE HERE", "Mansion shows YOU ARE HERE")
check(find("Travel", find("WorldCard3")).Text:find("LOCKED") ~= nil, "Sewer locked")
check(find("Best", find("WorldCard2")).Text:find("best here") ~= nil, "shows your best in each world")
find("Travel", find("WorldCard1")).Activated:Fire()
SIM.advance(0.5)
check(data.World == 1, "travel back home from the menu")
find("Travel", find("WorldCard3")).Activated:Fire()
SIM.advance(0.3)
check(data.World == 1, "locked world button doesn't travel")
find("CloseWorlds").Activated:Fire()
-- eggs menu shows world 2 eggs, hides far-off worlds
find("EggsButton").Activated:Fire()
SIM.advance(0.2)
check(find("Royal Egg", find("Grid")).Visible and find("Count", find("Royal Egg", find("Grid"))).Text == "x1", "eggs menu has world 2 eggs")
check(find("Sewer Egg", find("Grid")).Visible and find("EggName", find("Sewer Egg", find("Grid"))).Text == "???", "next world's eggs are mysteries")
check(find("Rocket Egg", find("Grid")).Visible == false, "far worlds' eggs hidden")
find("CloseEggs").Activated:Fire()

-- ===== saves =====
data.World = 2
data.Bests = { ["2"] = 50, ["9"] = 3, x = 1 }
data.Rebirths = 0
local clean = PlayerData._normalize and PlayerData._normalize(data)
if clean then
	check(clean.World == 1 and clean.Bests["9"] == nil and clean.Bests["2"] == 50 and clean.MaxWorld == 1, "bad world saves get fixed")
end

-- ===== achievement =====
data.Rebirths = Config.Worlds[2].Rebirths
data.MaxWorld = 2
SIM.advance(0.2)
SIM.req(Server.Rewards).CheckAchievements(p1)
check(data.Achievements.World2 == true, "world achievement")

print("errors:", ERRORS or 0, "fails:", fails)
