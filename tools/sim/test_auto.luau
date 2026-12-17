-- Phase 6 test: Auto Roll + Auto Hatch (locked until rebirth 1 / Smart Auto pass, keeps launching, stops).
local got = {}
local counts = {}
CLIENT_EVENTS = setmetatable({}, { __index = function(_, name) return function(player, ...) got[name .. ":" .. player.Name] = table.pack(...) counts[name] = (counts[name] or 0) + 1 end end })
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
local function run(seconds) for _ = 1, math.floor(seconds * 30) do SIM.advance(1 / 30) RunService.RenderStepped:Fire(1 / 30) end end
local data = PlayerData.Get(p1)
SIM.advance(2) -- (the daily reward pops up on join)
find("CloseDaily").Activated:Fire()

-- ===== locked =====
check(Config.Auto.Rebirths >= 1, "auto unlocks with rebirths")
local r = ask("Setting", "AutoRoll", true)
check(r.Ok == false and data.Settings.AutoRoll == false, "auto roll locked at 0 rebirths")
check(ask("Setting", "AutoHatch", true).Ok == false, "auto hatch locked at 0 rebirths")
find("AutoButton").Activated:Fire()
SIM.advance(0.2)
check(find("Auto").Visible and find("AutoRoll").Text == "LOCKED", "auto menu shows LOCKED")
find("AutoRoll").Activated:Fire()
SIM.advance(0.2)
check(data.Settings.AutoRoll == false, "locked button does nothing")
find("CloseAuto").Activated:Fire()

-- ===== unlock =====
data.Rebirths = Config.Auto.Rebirths
PlayerData.Send(p1)
SIM.advance(0.2)
check(PlayerData.AutoUnlocked(data), "unlocked after rebirth")
find("AutoButton").Activated:Fire()
SIM.advance(0.2)
check(find("AutoRoll").Text == "OFF", "auto menu shows OFF")
find("AutoRoll").Activated:Fire()
SIM.advance(0.3)
find("AutoHatch").Activated:Fire()
SIM.advance(0.3)
check(data.Settings.AutoRoll and data.Settings.AutoHatch, "turn both on from the menu")
check(find("Label", find("AutoButton")).Text == "Auto: ON", "button says AUTO: ON")
find("CloseAuto").Activated:Fire()

-- ===== it launches by itself =====
local hatchedBefore = data.Hatched
counts.Roll = 0
counts.Result = 0
Map.Pads[1].Prompt.Triggered:Fire(p1)
SIM.advance(0.1)
check(got["Charge:Jace"][1].Auto == true, "charge says it's auto")
run(Config.Auto.Wait + 0.3)
check(counts.Roll == 1 and got["Roll:ALL"][1].Grade == Config.Auto.Grade, "auto launched with " .. Config.Auto.Grade .. " power")
for _ = 1, 40 do run(0.5) if counts.Result >= 1 then break end end
check(counts.Result == 1, "first auto result")
local res = got["Result:Jace"][1]
check(res.Auto == true and res.Hatched and res.Hatched.Name ~= nil, "auto hatched: " .. tostring(res.Hatched and res.Hatched.Name))
check(data.Hatched == hatchedBefore + 1 and (data.Eggs[res.Egg] or 0) == 0, "the egg was hatched (not kept)")
check(find("Note", find("Results") or gui).Text:find("Auto hatched") ~= nil, "results say what hatched")
run(2)
check(find("Results") == nil or find("Results").Visible == false, "results close by themselves")
-- next launch happens by itself
for _ = 1, 20 do run(0.5) if counts.Roll >= 2 then break end end
check(counts.Roll == 2, "launched again by itself")
for _ = 1, 40 do run(0.5) if counts.Result >= 2 then break end end
check(counts.Result == 2, "second auto result")

-- ===== pressing yourself still works =====
for _ = 1, 20 do run(0.25) if got["Charge:Jace"] and got["Charge:Jace"][1] and got["Charge:Jace"][1].Pad and counts.Roll == 2 then break end end
SIM.advance(Config.MeterPeriod / 2 - 0.1)
SIM.boundActions.TPRelease(nil, Enum.UserInputState.Begin)
SIM.advance(0.2)
check(counts.Roll == 3 and got["Roll:ALL"][1].Grade ~= Config.Auto.Grade, "you can still hit it yourself: " .. tostring(got["Roll:ALL"][1].Grade))

-- ===== turn it off =====
r = ask("Setting", "AutoRoll", false)
check(r.Ok and not data.Settings.AutoRoll, "auto roll off")
for _ = 1, 40 do run(0.5) if counts.Result >= 3 then break end end
local rolls = counts.Roll
run(6)
check(counts.Roll == rolls, "stops launching when off")

-- ===== Smart Auto pass =====
data.Rebirths = 0
data.Passes.SmartAuto = true
check(PlayerData.AutoUnlocked(data), "Smart Auto pass unlocks auto with 0 rebirths")
ask("Setting", "AutoRoll", true)
run(1)
Map.Pads[2].Prompt.Triggered:Fire(p1)
run(Config.Auto.Wait + 0.3)
check(got["Roll:ALL"][1].Grade == Config.Auto.SmartGrade, "Smart Auto hits " .. Config.Auto.SmartGrade)
ask("Setting", "AutoRoll", false)
for _ = 1, 40 do run(0.5) if not SIM.req(Server.Launch).IsBusy(p1) then break end end

-- ===== auto hatch with a full inventory keeps the egg =====
while #data.Pets < Config.MaxPets do
	data.NextPetId += 1
	table.insert(data.Pets, { Id = data.NextPetId, Name = "Toilet Paper Baby", Fav = false, Gold = false })
end
counts.Result = 0
Map.Pads[3].Prompt.Triggered:Fire(p1)
SIM.advance(Config.MeterPeriod / 4)
SIM.boundActions.TPRelease(nil, Enum.UserInputState.Begin)
for _ = 1, 40 do run(0.5) if counts.Result >= 1 then break end end
res = got["Result:Jace"][1]
check(res.Hatched and res.Hatched.Error ~= nil and (data.Eggs[res.Egg] or 0) >= 1, "full inventory: egg kept, error shown")
local saved = PlayerData._normalize({ Settings = { AutoRoll = "yes" } })
check(saved.Settings.AutoRoll == false and saved.Settings.AutoHatch == false, "settings fixed on load")
print("errors:", ERRORS or 0, "fails:", fails)
