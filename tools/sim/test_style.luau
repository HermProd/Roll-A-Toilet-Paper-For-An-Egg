-- Style update test: cartoon map pieces, simulator-style UI, the LAUNCH button, lighting.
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
SIM.advance(2)
local RunService = game:GetService("RunService")
local gui = p1.PlayerGui.TPEggUI
local function find(name, root) for _, d in (root or gui):GetDescendants() do if d.Name == name then return d end end end
local function countNamed(root, name) local n = 0 for _, d in root:GetDescendants() do if d.Name == name then n += 1 end end return n end
if find("Daily").Visible then find("CloseDaily").Activated:Fire() end

-- ===== map =====
local map = SIM.workspace:FindFirstChild("Map")
check(countNamed(map, "GrassTile") > 300, "checkered grass")
check(countNamed(map, "FencePost") > 400, "wooden fences")
check(countNamed(map, "Trunk") > 100, "trees")
check(countNamed(map, "Cliff") > 100 and countNamed(map, "Waterfall") >= 3, "cliffs and waterfalls")
check(countNamed(map, "NoticeBoard") == 1 and countNamed(map, "MillBlade") == 4, "notice board and windmill")
check(countNamed(map, "CrownBase") >= 3, "crowns on the title gate, last egg gate and the end")

-- ===== UI =====
check(find("Icon", find("PetsButton")).Text == "🐾" and find("Label", find("PetsButton")).Text == "Pets", "icon tiles on the left")
check(find("ShopButton", find("LeftButtons")) ~= nil and find("DailyButton", find("LeftButtons")) ~= nil, "Shop and Rewards on the left")
check(find("Gloss", find("RebirthButton")) ~= nil, "buttons are glossy")
check(find("Text", find("Best")).Text:find("Best") ~= nil, "small best-distance pill at the top")
check(find("Tiles") ~= nil and find("PetsButton", find("Tiles")) ~= nil and find("RebirthButton", find("Tiles")) ~= nil and find("Percent") ~= nil, "square tiles with a rebirth percent")
check(find("QuickStrength") ~= nil and find("Bar", find("Bottom")) ~= nil, "bottom progress bar and quick-buy buttons")
check(find("LaunchButton").Visible ~= false, "big LAUNCH button")
local lighting = game:GetService("Lighting")
check(lighting:FindFirstChild("TPColor") ~= nil, "cartoon color correction")

-- ===== LAUNCH button =====
counts.Charge, counts.Roll = 0, 0
find("LaunchButton").Activated:Fire()
SIM.advance(0.3)
check(counts.Charge == 1 and got["Charge:Jace"][1].Pad ~= nil, "LAUNCH takes you to a pad")
for _ = 1, 10 do SIM.advance(1 / 30) RunService.RenderStepped:Fire(1 / 30) end
check(find("Power").Text:match("^Power: %d+%%$") ~= nil, "power label: " .. find("Power").Text)
SIM.advance(0.3)
find("LaunchButton").Activated:Fire()
SIM.advance(0.3)
check(counts.Roll == 1, "pressing LAUNCH again launches")
for _ = 1, 30 do SIM.advance(1 / 30) RunService.RenderStepped:Fire(1 / 30) end
local UI = SIM.req(SIM.CLIENT_ROOT.UI)
check(UI.HudHidden == true, "buttons slide away while your roll goes")
local tags = 0
for _, d in SIM.workspace:GetDescendants() do if d:IsA("BillboardGui") and d:FindFirstChildWhichIsA("TextLabel") and d:FindFirstChildWhichIsA("TextLabel").Text == "YOU" then tags += 1 end end
check(tags == 0, "no YOU tag on your roll")
check(find("ZonePopup").Visible == false, "no zone text in the middle")
find("LaunchButton").Activated:Fire()
SIM.advance(0.3)
check(counts.Roll == 1 and counts.Charge == 1, "can't start another while rolling")
for _ = 1, 600 do SIM.advance(1 / 30) RunService.RenderStepped:Fire(1 / 30) if find("Results").Visible then break end end
find("Continue").Activated:Fire()
SIM.advance(0.5)
check(UI.HudHidden == false, "buttons come back after the results")
check(find("Shine", find("LaunchButton")) ~= nil and find("Badge") ~= nil, "shine sweeps and the Rewards badge")
local PD = SIM.req(game:GetService("ServerScriptService").Server.PlayerData)
local d = PD.Get(p1)
d.Sheets = 1000000
PD.Send(p1)
SIM.advance(0.3)
local before = d.Strength
find("QuickStrength").Activated:Fire()
SIM.advance(0.3)
check(d.Strength == before + 1, "quick-buy Strength works")
check(find("Right", find("Bottom")).Text:find("/") ~= nil, "rebirth bar shows Sheets / cost: " .. find("Right", find("Bottom")).Text)
local Cfg = SIM.req(game:GetService("ReplicatedStorage").Shared.Config)
Cfg.UIImages.Crown = 5
local ic = UI.Icon({ Name = "T" }, "x", "Crown")
local em = UI.Icon({ Name = "T2" }, "🐾")
check(ic.ClassName == "ImageLabel" and ic.Image == "rbxassetid://5" and em.ClassName == "TextLabel" and em.Text == "🐾", "uploaded pictures replace emoji, 0 keeps emoji")
print("errors:", ERRORS or 0, "fails:", fails)
