-- Phase 1 test: the map builds, a player launches from a pad, the meter grades it, the roll plays on the
-- player's screen, and the server pays out the right egg and Sheets. Also checks cheating is blocked.
local got = {}
CLIENT_EVENTS = setmetatable({}, { __index = function(_, name) return function(player, ...) got[name .. ":" .. player.Name] = table.pack(...) end end })
LAST_INPUT = "Gamepad1"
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
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = SIM.req(Shared.Config)
local RollSim = SIM.req(Shared.RollSim)
local Map = SIM.req(Server.Map)
local Launch = SIM.req(Server.Launch)
local PlayerData = SIM.req(Server.PlayerData)
local RunService = game:GetService("RunService")
local gui = p1.PlayerGui.TPEggUI
local function find(name) for _, d in gui:GetDescendants() do if d.Name == name then return d end end end
local Begin = Enum.UserInputState.Begin

-- ===== the map =====
local map = SIM.workspace:FindFirstChild("Map")
check(map ~= nil, "map built")
check(#Map.Pads == 4 * #Config.Worlds, "4 launch pads per world")
local gates = 0
for _, d in map:GetDescendants() do if d.Name:sub(1, 5) == "Gate_" then gates += 1 end end
local wantGates = 0
for _, world in Config.Worlds do wantGates += #world.Zones - 1 end
check(gates == wantGates, "a gate for every egg zone after the first (" .. gates .. ")")
local count = #map:GetDescendants()
print("map parts/objects:", count)
check(count < 9000, "map isn't too big")

-- frames: fire RenderStepped like Roblox does
local function frames(seconds)
	local dt = 1 / 30
	for _ = 1, math.floor(seconds / dt) do
		SIM.advance(dt)
		RunService.RenderStepped:Fire(dt)
	end
end

-- ===== a PERFECT launch =====
local data = PlayerData.Get(p1)
check(data and data.Sheets == 0 and data.Strength == 1 and data.Endurance == 1, "new player data")
Map.Pads[1].Prompt.Triggered:Fire(p1)
SIM.advance(0)
check(find("Meter").Visible, "meter shows when stepping on a pad")
check(Map.Pads[1].Prompt.Enabled == false, "pad taken")
-- the marker hits the middle at 1/4 of a sweep
SIM.advance(Config.MeterPeriod / 4)
SIM.boundActions.TPRelease(nil, Begin)
SIM.advance(0)
local roll = got["Roll:ALL"]
check(roll ~= nil and roll[1].Grade == "PERFECT!", "perfect timing = PERFECT! (" .. tostring(roll and roll[1].Grade) .. ")")
check(find("GradePopup").Text == "PERFECT!", "grade popup shows PERFECT!")
local expected = RollSim.Run(RollSim.Options(Config, Config.LaunchSpeed, Config.PaperLength))
check(math.abs(roll[1].Distance - expected.Distance) < 0.01, "server distance = sim distance (" .. string.format("%.1f", expected.Distance) .. ")")
frames(1.5)
local myRoll = SIM.workspace.TPRolls:FindFirstChild("MyRoll")
check(myRoll ~= nil, "my roll is drawn")
local sizeEarly = myRoll and myRoll.Paper.Size.Y
check(find("Live").Visible, "live distance shows")
print("  HUD:", find("Live").Distance.Text, "|", find("Live").Speed.Text, "|", find("Live").Next.Text)
frames(expected.Duration)
local sizeLate = myRoll and myRoll.Paper.Size.Y
check(sizeLate < sizeEarly, string.format("roll shrinks as it unrolls (%.2f -> %.2f)", sizeEarly, sizeLate))
check(myRoll.Paper.Transparency == 1 and myRoll.Tube.Transparency == 0, "paper used up: only the cardboard tube is left")
check(myRoll.Trail.Size.Z > 10, "paper trail laid on the track (" .. string.format("%.1f", myRoll.Trail.Size.Z) .. " long)")
local result = got["Result:Jace"]
check(result ~= nil, "result sent")
local r = result[1]
local _, zone = Config.ZoneAt(r.Distance)
check(r.Egg == zone.Egg, "egg matches zone: " .. r.Egg .. " at " .. r.Distance)
local wantSheets = math.floor(r.Distance * Config.SheetsPerStud) + Config.GradeBonus["PERFECT!"]
check(r.Sheets == wantSheets and data.Sheets >= wantSheets, "Sheets paid: " .. r.Sheets .. " (want " .. wantSheets .. ", total with achievement rewards " .. data.Sheets .. ")")
check(data.Achievements.Launch1 and data.Achievements.Perfect1, "first launch + first PERFECT achievements")
check(data.Best == r.Distance and r.NewRecord, "new record saved")
check(data.Eggs[r.Egg] == 1, "egg counted")
check(find("Results").Visible, "results panel opens")
check(find("EggName").Text == r.Egg, "results show the egg")
check(Map.Pads[1].Prompt.Enabled, "pad free again")
-- continue closes it and the roll fades
find("Continue").Activated:Fire()
frames(2)
check(not find("Results").Visible, "continue closes results")
check(SIM.workspace.TPRolls:FindFirstChild("MyRoll") == nil, "old roll cleared away")

-- ===== a sloppy launch (way off the middle) =====
Map.Pads[2].Prompt.Triggered:Fire(p1)
SIM.advance(0.02)
SIM.advance(0.7) -- near the right edge
SIM.boundActions.TPRelease(nil, Begin)
SIM.advance(0)
check(got["Roll:ALL"][1].Grade == "Weak", "edge timing = Weak (" .. got["Roll:ALL"][1].Grade .. ")")
frames(8)
find("Continue").Activated:Fire()
frames(2)

-- ===== cheating =====
-- a hacked client claims a perfect time, but the server's clock says it pressed much later
Map.Pads[3].Prompt.Triggered:Fire(p1)
SIM.advance(1.4)
local res = Launch.Release(p1, Config.MeterPeriod / 4)
check(res.Ok and res.Grade ~= "PERFECT!", "fake time ignored, server time used (" .. tostring(res.Grade) .. ")")
frames(10)
find("Continue").Activated:Fire()
frames(1)
-- MeterTime rules
check(select(2, Launch.MeterTime(1.0, 0.95, 0.05)) == true, "honest time with ping accepted")
check(select(2, Launch.MeterTime(1.0, 1.2, 0.05)) == false, "time later than server's rejected")
check(select(2, Launch.MeterTime(1.0, 0.3, 0.05)) == false, "time far earlier than server's rejected")
check(select(2, Launch.MeterTime(1.0, 0 / 0, 0.05)) == false, "NaN rejected")
check(Launch.Release(p1, 0.375).Ok == false, "can't release without standing on a pad")
local Remotes = game:GetService("ReplicatedStorage").Remotes
check(Remotes.Request.OnServerInvoke(p1, "Upgrade", "Money").Ok == false, "unknown upgrade rejected")
check(Remotes.Request.OnServerInvoke(p1, "GiveMeSheets").Ok == false, "unknown action rejected")

-- ===== upgrades =====
SIM.advance(1)
data.Sheets = 5
local before = data.Strength
local up = Remotes.Request.OnServerInvoke(p1, "Upgrade", "Strength")
check(not up.Ok and data.Strength == before and data.Sheets == 5, "can't buy without enough Sheets")
SIM.advance(1)
data.Sheets = 1000
local cost = Config.UpgradeCost("Strength", 1)
up = Remotes.Request.OnServerInvoke(p1, "Upgrade", "Strength")
check(up.Ok and data.Strength == 2 and data.Sheets == 1000 - cost, "Strength upgrade bought for " .. cost)
SIM.advance(1)
local ecost = Config.UpgradeCost("Endurance", 1)
up = Remotes.Request.OnServerInvoke(p1, "Upgrade", "Endurance")
check(up.Ok and data.Endurance == 2 and data.Sheets == 1000 - cost - ecost, "Endurance upgrade bought for " .. ecost)
-- upgrades make it go farther
Map.Pads[1].Prompt.Triggered:Fire(p1)
SIM.advance(Config.MeterPeriod / 4)
SIM.boundActions.TPRelease(nil, Begin)
SIM.advance(0)
local upgraded = got["Roll:ALL"][1]
check(upgraded.Distance > expected.Distance + 20, string.format("upgraded roll goes farther (%.1f vs %.1f)", upgraded.Distance, expected.Distance))
check(math.abs(upgraded.PaperLength - Config.PaperFor(2)) < 0.01, "more paper with Endurance")
-- the upgrades panel shows it
find("UpgradesButton").Activated:Fire()
SIM.advance(0.1)
check(find("Upgrades").Visible, "upgrades panel opens")
print("  Strength card:", find("Strength").Level.Text, find("Strength").Stat.Text, find("BuyStrength").Text)
frames(12)

-- ===== busy pad + timeout + leaving =====
local p2 = SIM.newPlayer(102, "Friend")
SIM.Players.PlayerAdded:Fire(p2)
SIM.advance(1)
got["Toast:Friend"] = nil
Map.Pads[4].Prompt.Triggered:Fire(p1)
Map.Pads[4].Prompt.Triggered:Fire(p2)
check(got["Toast:Friend"] ~= nil, "busy pad tells the other player")
SIM.advance(Config.MeterTimeout + 0.5)
check(not Launch.IsBusy(p1) and Map.Pads[4].Prompt.Enabled, "untouched meter times out and frees the pad")
check(not find("Meter").Visible, "meter hidden after timeout")
-- p2 launches then leaves mid-roll
Map.Pads[2].Prompt.Triggered:Fire(p2)
SIM.advance(0.5)
Launch.Release(p2, 0.5)
SIM.advance(1)
p2.Parent = nil
SIM.Players.PlayerRemoving:Fire(p2)
frames(10)
check(Map.Pads[2].Prompt.Enabled, "pad freed after its player left")

-- ===== saving =====
p1.Parent = nil
SIM.Players.PlayerRemoving:Fire(p1)
SIM.advance(1)
local saved = SIM.stores[Config.SaveKey].__data["u_101"]
check(saved and saved.Strength == 2 and saved.Endurance == 2 and saved.Eggs[r.Egg] ~= nil, "progress saved")

print("errors:", ERRORS or 0, "fails:", fails)
