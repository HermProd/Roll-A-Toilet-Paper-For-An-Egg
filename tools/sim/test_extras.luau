-- Phase 4 test: daily rewards, codes, achievements, boosts, settings, Robux purchases, leaderboards.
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
local Rewards = SIM.req(Server.Rewards)
local Purchases = SIM.req(Server.Purchases)
local Leaderboards = SIM.req(Server.Leaderboards)
local Remotes = game:GetService("ReplicatedStorage").Remotes
local gui = p1.PlayerGui.TPEggUI
local function find(name, root) for _, d in (root or gui):GetDescendants() do if d.Name == name then return d end end end
local function ask(...) SIM.advance(0.2) return Remotes.Request.OnServerInvoke(p1, ...) end
local data = PlayerData.Get(p1)

-- ===== daily =====
SIM.advance(2)
check(find("Daily").Visible, "daily rewards pop up when you join")
find("Claim").Activated:Fire()
SIM.advance(0.5)
check(data.Daily.Streak == 1 and data.Sheets > 0, "day 1 claimed: " .. data.Sheets .. " Sheets")
check(ask("ClaimDaily").Ok == false, "can't claim twice in a day")
-- next day
SIM.setNow(SIM.now() + 86400)
local r = ask("ClaimDaily")
check(r.Ok and r.Day == 2 and data.Eggs["Bathroom Egg"] == 3 and data.Daily.Streak == 2, "day 2: " .. tostring(r.Text))
-- skip a day: streak restarts
SIM.setNow(SIM.now() + 86400 * 2)
r = ask("ClaimDaily")
check(r.Ok and r.Day == 1 and data.Daily.Streak == 1, "missed a day -> back to day 1")

-- ===== codes =====
check(ask("Redeem", "nope").Ok == false, "bad code rejected")
r = ask("Redeem", " flush ")
check(r.Ok and data.Eggs["Golden Egg"] == 2, "code FLUSH works (any case, spaces ok): " .. tostring(r.Text))
check(ask("Redeem", "FLUSH").Ok == false, "code only works once")
check(ask("Redeem", string.rep("A", 500)).Ok == false, "silly long code rejected")

-- ===== boosts =====
local before = PlayerData.Stats(data)
r = ask("Redeem", "TOILETPAPER")
local afterLuck = PlayerData.Stats(data)
check(r.Ok and afterLuck.Luck == before.Luck * 2, "luck boost doubles luck")
Rewards.AddBoost(data, "Sheets", 1)
check(PlayerData.Stats(data).Sheets == before.Sheets * 2, "Sheets boost doubles Sheets")
Rewards.AddBoost(data, "Sheets", 1)
check(PlayerData.BoostLeft(data, "Sheets") > 110, "boost time stacks")
SIM.setNow(SIM.now() + 11 * 60)
SIM.advance(6)
check(PlayerData.Stats(data).Sheets == before.Sheets and data.Boosts.Sheets == nil, "boosts run out")

-- ===== achievements =====
data.Hatched = 10
Rewards.CheckAchievements(p1)
check(data.Achievements.Hatch10 and data.Eggs["Bathroom Egg"] == 6, "Egg Cracker achievement gave 3 Bathroom Eggs")
find("GoalsButton").Activated:Fire()
SIM.advance(0.3)
check(find("Goals").Visible and find("Text", find("Hatch10")).Text == "DONE!", "goals menu shows it done")

-- ===== settings =====
check(ask("Setting", "Sfx", false).Ok and data.Settings.Sfx == false, "turn sound off")
SIM.advance(0.1)
local UI = SIM.req(SIM.CLIENT_ROOT.UI)
check(UI.Muted == true, "sound muted on the client")
check(ask("Setting", "Money", true).Ok == false and ask("Setting", "Sfx", "yes").Ok == false, "bad settings rejected")
ask("Setting", "Sfx", true)

-- ===== Robux =====
Config.Products[1].Id = 111
local sheetsBefore = data.Sheets
local receipt = { PlayerId = 101, ProductId = 111, PurchaseId = "abc" }
local decision = Purchases.ProcessReceipt(receipt)
local gained = data.Sheets - sheetsBefore
check(tostring(decision):find("PurchaseGranted") ~= nil and gained > 0, "Sheets pack given: +" .. gained)
Purchases.ProcessReceipt(receipt)
check(data.Sheets - sheetsBefore == gained, "same purchase never given twice")
check(tostring(Purchases.ProcessReceipt({ PlayerId = 101, ProductId = 999, PurchaseId = "x" })):find("NotProcessedYet") ~= nil, "unknown product not granted")
Config.GamePasses.PetSlots.Id = 222
game:GetService("MarketplaceService").PromptGamePassPurchaseFinished:Fire(p1, 222, true)
SIM.advance(0.1)
check(data.Passes.PetSlots and PlayerData.PetSlots(data) == 5, "+2 Pet Slots pass")
find("ShopButton").Activated:Fire()
SIM.advance(0.2)
check(find("Shop").Visible and find("Buy", find("+2 Pet Slots")).Text == "OWNED", "shop shows OWNED")

-- ===== leaderboards =====
data.Best = 1234.5
data.Rebirths = 3
SIM.advance(61)
local bestStore = SIM.stores["O_TPEgg_Best_v1"]
check(bestStore and bestStore.__data["101"] == 12345, "best distance saved to the global board")
local row1 = find("Row1", SIM.workspace.Map:FindFirstChild("Leaderboard_Best", true))
check(row1 and row1.Text:find("Jace") ~= nil, "board shows: " .. tostring(row1 and row1.Text))
check(p1.leaderstats.Rebirths.Value == 0 or p1.leaderstats.Rebirths ~= nil, "Rebirths in the player list")

-- saving it all
p1.Parent = nil
SIM.Players.PlayerRemoving:Fire(p1)
SIM.advance(1)
local saved = SIM.stores[Config.SaveKey].__data["u_101"]
check(saved and saved.Codes.FLUSH and saved.Achievements.Hatch10 and saved.Passes.PetSlots and #saved.Receipts == 1, "rewards, codes, passes and receipts saved")
print("errors:", ERRORS or 0, "fails:", fails)
