-- More menus: Daily rewards, Goals (achievements), the Robux Shop and Settings (with codes). Also the
-- boost timers under your Sheets.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local UI = require(script.Parent.UI)
local Net = require(script.Parent.Net)
local Menus = require(script.Parent.Menus)

local C = UI.Colors
local player = Players.LocalPlayer
local Extras = {}
Extras.Toast = nil -- set by Main
Extras.OnSettings = nil -- set by Main: function(settings)

local function toast(text)
	if Extras.Toast then
		Extras.Toast(text)
	end
end

local function describe(reward)
	local parts = {}
	if reward.Sheets then
		table.insert(parts, "Sheets x" .. reward.Sheets)
	end
	for egg, count in reward.Eggs or {} do
		table.insert(parts, count .. " " .. egg .. (count > 1 and "s" or ""))
	end
	if reward.Boost then
		table.insert(parts, Config.Boosts[reward.Boost].Name .. " " .. (reward.Minutes or 15) .. "m")
	end
	return table.concat(parts, " + ")
end

-- ===== Daily rewards =====
local daily = Menus.MakePanel("Daily", "DAILY REWARDS", C.Orange)
daily.Size = UDim2.fromOffset(640, 400)
local dailyInfo = UI.Label({ Name = "Info", Position = UDim2.fromOffset(20, 64), Size = UDim2.new(1, -40, 0, 28), Text = "Come back every day! Miss a day and you start at Day 1 again.", TextColor3 = C.Grey, ZIndex = 26, Parent = daily })
local dayRow = UI.Make("Frame", { Name = "Days", Position = UDim2.fromOffset(16, 100), Size = UDim2.new(1, -32, 0, 180), BackgroundTransparency = 1, ZIndex = 26, Parent = daily })
UI.Make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), Parent = dayRow })
local dayCards = {}
for i, reward in Config.DailyRewards do
	local card = UI.Make("Frame", { Name = "Day" .. i, Size = UDim2.fromOffset(82, 176), BackgroundColor3 = C.PanelDark, ZIndex = 27, Parent = dayRow })
	UI.Corner(card, 10)
	local stroke = UI.Make("UIStroke", { Name = "Border", Thickness = 3, Color = C.Ink, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = card })
	UI.Label({ Name = "Title", Position = UDim2.fromOffset(4, 6), Size = UDim2.new(1, -8, 0, 26), Text = "DAY " .. i, ZIndex = 28, Parent = card })
	local what = UI.Label({ Name = "What", Position = UDim2.fromOffset(4, 38), Size = UDim2.new(1, -8, 0, 96), Text = describe(reward), TextWrapped = true, TextScaled = true, ZIndex = 28, Parent = card })
	local mark = UI.Label({ Name = "Mark", Position = UDim2.fromOffset(4, 140), Size = UDim2.new(1, -8, 0, 28), Text = "", TextColor3 = C.Green, ZIndex = 28, Parent = card })
	dayCards[i] = { Card = card, Border = stroke, What = what, Mark = mark }
end
local claim
claim = UI.Button({ Name = "Claim", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -22), Size = UDim2.fromOffset(260, 64), Text = "CLAIM!", Color = C.Green, ZIndex = 27, Parent = daily }, function()
	local result = Net.Ask("ClaimDaily")
	if result.Ok then
		UI.Sound("Reward")
		toast("Day " .. result.Day .. ": " .. result.Text)
		Menus.Refreshers.Daily(Net.Data)
	else
		UI.Shake(claim)
		toast(result.Error or "Try again later.")
	end
end)
Menus.Panels.Daily.Focus = claim

Menus.Refreshers.Daily = function()
	task.spawn(function()
		local info = Net.Ask("DailyInfo")
		if not info.Ok then
			return
		end
		for i, card in dayCards do
			local isNext = i == info.Next
			card.Border.Color = isNext and C.Gold or C.Ink
			card.Border.Thickness = isNext and 5 or 3
			card.Card.BackgroundColor3 = isNext and Color3.fromRGB(255, 240, 190) or C.PanelDark
			card.Mark.Text = (i < info.Next and info.Streak > 0) and "GOT IT" or (isNext and (info.Ready and "TODAY" or "NEXT") or "")
		end
		claim.Visible = info.Ready
		dailyInfo.Text = info.Ready and "Your reward is ready!" or ("Next reward in " .. UI.FormatTime(info.ResetIn) .. ". Miss a day and you start at Day 1 again.")
		Menus.Panels.Daily.Focus = info.Ready and claim or nil
	end)
end

-- ===== Goals (achievements) =====
local goals = Menus.MakePanel("Goals", "GOALS", C.Purple)
goals.Size = UDim2.fromOffset(600, 520)
local goalsInfo = UI.Label({ Name = "Info", Position = UDim2.fromOffset(20, 64), Size = UDim2.new(1, -40, 0, 28), Text = "", ZIndex = 26, Parent = goals })
local goalList = UI.Make("ScrollingFrame", {
	Name = "GoalList",
	Position = UDim2.fromOffset(20, 98),
	Size = UDim2.new(1, -40, 1, -114),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 8,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ZIndex = 26,
	Selectable = true,
	Parent = goals,
})
UI.Make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = goalList })
local goalRows = {}
for i, a in Config.Achievements do
	local rowFrame = UI.Make("Frame", { Name = a.Id, LayoutOrder = i, Size = UDim2.new(1, -12, 0, 62), BackgroundColor3 = C.PanelDark, ZIndex = 27, Parent = goalList })
	UI.Corner(rowFrame, 10)
	UI.Label({ Name = "Title", Position = UDim2.fromOffset(12, 4), Size = UDim2.new(0.55, 0, 0, 26), Text = a.Name, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 28, Parent = rowFrame })
	UI.Label({ Name = "Reward", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 6), Size = UDim2.new(0.42, 0, 0, 22), Text = describe(a.Reward), TextColor3 = C.Purple, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 28, Parent = rowFrame })
	local back = UI.Make("Frame", { Name = "Bar", Position = UDim2.fromOffset(12, 34), Size = UDim2.new(1, -24, 0, 20), BackgroundColor3 = Color3.fromRGB(200, 195, 185), ZIndex = 28, Parent = rowFrame })
	UI.Corner(back, 8)
	local fill = UI.Make("Frame", { Name = "Fill", Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.Purple, ZIndex = 29, Parent = back })
	UI.Corner(fill, 8)
	local text = UI.Label({ Name = "Text", Size = UDim2.fromScale(1, 1), Text = "", TextColor3 = C.Ink, ZIndex = 30, Parent = back })
	goalRows[a.Id] = { Row = rowFrame, Fill = fill, Text = text, A = a }
end
Menus.Refreshers.Goals = function(data)
	if not data then
		return
	end
	local done = 0
	for id, row in goalRows do
		local a = row.A
		local value = tonumber(data[a.Stat] or (a.Stat == "Best" and data.Best)) or 0
		local earned = data.Achievements and data.Achievements[id]
		if earned then
			done += 1
		end
		row.Fill.Size = UDim2.fromScale(earned and 1 or math.clamp(value / a.Goal, 0, 1), 1)
		row.Fill.BackgroundColor3 = earned and C.Green or C.Purple
		row.Text.Text = earned and "DONE!" or (UI.Short(value) .. " / " .. UI.Short(a.Goal))
		row.Row.LayoutOrder = (earned and 1000 or 0) + table.find(Config.Achievements, a)
	end
	goalsInfo.Text = "Done " .. done .. " / " .. #Config.Achievements .. "   (rewards are given right away)"
end

-- ===== Shop (Robux) =====
local shop = Menus.MakePanel("Shop", "SHOP", C.Green)
shop.Size = UDim2.fromOffset(640, 520)
local shopList = UI.Make("ScrollingFrame", {
	Name = "ShopList",
	Position = UDim2.fromOffset(20, 70),
	Size = UDim2.new(1, -40, 1, -86),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 8,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ZIndex = 26,
	Parent = shop,
})
UI.Make("UIGridLayout", { CellSize = UDim2.fromOffset(186, 190), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = shopList })
local shopCards = {}
local function shopCard(order, name, about, price, color, onBuy)
	local card = UI.Make("Frame", { Name = name, LayoutOrder = order, BackgroundColor3 = color:Lerp(C.White, 0.7), ZIndex = 27, Parent = shopList })
	UI.Corner(card, 14)
	UI.Stroke(card, 3)
	local title = UI.Label({ Name = "Title", Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 40), Text = name, TextColor3 = C.White, ZIndex = 28, Parent = card })
	UI.TextStroke(title, 2)
	title.TextColor3 = color
	UI.Label({ Name = "About", Position = UDim2.fromOffset(8, 52), Size = UDim2.new(1, -16, 0, 62), Text = about, TextWrapped = true, TextColor3 = C.Ink, ZIndex = 28, Parent = card })
	local button = UI.Button({ Name = "Buy", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(1, -20, 0, 52), Text = "R$ " .. price, Color = C.Green, ZIndex = 29, Parent = card }, onBuy)
	return { Card = card, Button = button }
end
local order = 0
for key, pass in Config.GamePasses do
	order += 1
	shopCards["Pass_" .. key] = shopCard(order, pass.Name, pass.About, pass.Price, pass.Color, function()
		if pass.Id == 0 then
			toast("Not for sale yet. Coming soon!")
			return
		end
		if Net.Data and Net.Data.Passes and Net.Data.Passes[key] then
			toast("You already own " .. pass.Name .. "!")
			return
		end
		pcall(MarketplaceService.PromptGamePassPurchase, MarketplaceService, player, pass.Id)
	end)
	shopCards["Pass_" .. key].Key = key
end
for _, product in Config.Products do
	order += 1
	local about = product.Sheets and ("Sheets worth " .. product.Sheets .. " launches (grows with your multiplier)") or (Config.Boosts[product.Boost].Name .. " for " .. product.Minutes .. " minutes. Time stacks!")
	shopCards["Product_" .. product.Key] = shopCard(order + 100, product.Name, about, product.Price, product.Color, function()
		if product.Id == 0 then
			toast("Not for sale yet. Coming soon!")
			return
		end
		pcall(MarketplaceService.PromptProductPurchase, MarketplaceService, player, product.Id)
	end)
end
Menus.Refreshers.Shop = function(data)
	local first = nil
	for _, entry in shopCards do
		if entry.Key and data and data.Passes and data.Passes[entry.Key] then
			entry.Button.Text = "OWNED"
			entry.Button.BackgroundColor3 = C.Grey
		end
		if not first or entry.Card.LayoutOrder < first.Card.LayoutOrder then
			first = entry
		end
	end
	Menus.Panels.Shop.Focus = first and first.Button
end

-- ===== Settings + codes =====
local settings = Menus.MakePanel("Settings", "SETTINGS", C.Grey)
settings.Size = UDim2.fromOffset(480, 470)
local toggles = {}
local function toggle(y, key, text)
	UI.Label({ Name = key .. "Label", Position = UDim2.fromOffset(24, y), Size = UDim2.new(1, -200, 0, 44), Text = text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 26, Parent = settings })
	local button
	button = UI.Button({ Name = key, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, y), Size = UDim2.fromOffset(130, 44), Text = "ON", Color = C.Green, ZIndex = 27, Parent = settings }, function()
		local current = Net.Data and Net.Data.Settings and Net.Data.Settings[key]
		Net.Ask("Setting", key, not current)
	end)
	toggles[key] = button
	return button
end
Menus.Panels.Settings.Focus = toggle(76, "Sfx", "Sound effects")
toggle(128, "OtherPets", "Show other players' pets")
toggle(180, "OtherRolls", "Show other players' rolls")
UI.Label({ Name = "CodesTitle", Position = UDim2.fromOffset(24, 246), Size = UDim2.new(1, -48, 0, 32), Text = "Got a code? Type it here:", TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 26, Parent = settings })
local codeBox = UI.Make("TextBox", {
	Name = "CodeBox",
	Position = UDim2.fromOffset(24, 284),
	Size = UDim2.new(1, -200, 0, 52),
	BackgroundColor3 = C.White,
	Font = UI.Font,
	TextScaled = true,
	Text = "",
	PlaceholderText = "CODE",
	TextColor3 = C.Ink,
	ClearTextOnFocus = false,
	ZIndex = 27,
	Parent = settings,
})
UI.Corner(codeBox, 10)
UI.Stroke(codeBox, 3)
local redeem
redeem = UI.Button({ Name = "Redeem", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 284), Size = UDim2.fromOffset(150, 52), Text = "Redeem", Color = C.Blue, ZIndex = 27, Parent = settings }, function()
	local result = Net.Ask("Redeem", codeBox.Text)
	if result.Ok then
		UI.Sound("Reward")
		toast("Code worked! " .. result.Text)
		codeBox.Text = ""
	else
		UI.Shake(redeem)
		toast(result.Error or "That code doesn't work.")
	end
end)
UI.Label({ Name = "Hint", Position = UDim2.fromOffset(24, 350), Size = UDim2.new(1, -48, 0, 60), TextWrapped = true, Text = "New codes come with updates. Check the game's page!", TextColor3 = C.Grey, ZIndex = 26, Parent = settings })

local function applySettings(data)
	local s = data and data.Settings
	if not s then
		return
	end
	for key, button in toggles do
		button.Text = s[key] and "ON" or "OFF"
		button.BackgroundColor3 = s[key] and C.Green or C.Grey
	end
	UI.Muted = s.Sfx == false
	if Extras.OnSettings then
		Extras.OnSettings(s)
	end
end
Menus.Refreshers.Settings = applySettings
Net.ProfileChanged.Event:Connect(applySettings)

-- ===== Buttons =====
Menus.SideButton("Shop", "Shop", C.Blue, "shop")
Menus.SideButton("Daily", "Rewards", C.Blue, "7")
Menus.SideButton("Goals", "Achievements", C.Blue, "!")

local topRow = UI.Make("Frame", {
	Name = "TopRight",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -196, 0, 16),
	Size = UDim2.fromOffset(260, 56),
	BackgroundTransparency = 1,
	Parent = UI.Root,
})
UI.Make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 8), Parent = topRow })
UI.Button({ Name = "SettingsButton", Size = UDim2.fromOffset(56, 56), Text = "⚙️", Color = C.Grey, LayoutOrder = 2, Parent = topRow }, function()
	Menus.Open("Settings")
end)

UI.Hideable(topRow, "Right")

-- a bouncing "!" on Rewards when today's reward is ready
local dailyButton = Menus.Panels.Daily and UI.Root:FindFirstChild("DailyButton", true)
local badge = UI.Label({ Name = "Badge", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -22, 0.5, 0), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 0, BackgroundColor3 = C.Red, Text = "!", TextColor3 = C.White, Visible = false, ZIndex = 10, Parent = dailyButton })
UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = badge })
UI.Stroke(badge, 2)
UI.Wiggle(badge, 15, 6)
Net.ProfileChanged.Event:Connect(function(data)
	badge.Visible = data ~= nil and data.DailyReady == true
end)
badge.Visible = Net.Data ~= nil and Net.Data.DailyReady == true

-- ===== Boost timers (bottom left: a big icon with the boost and time left) =====
local chips = UI.Make("Frame", {
	Name = "Boosts",
	AnchorPoint = Vector2.new(0, 1),
	-- (on phones, sit above the thumbstick)
	Position = UI.IsTouch() and UDim2.new(0, 16, 1, -220) or UDim2.new(0, 16, 1, -16),
	Size = UDim2.fromOffset(230, 130),
	BackgroundTransparency = 1,
	Parent = UI.Root,
})
UI.Make("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 6), Parent = chips })
local chipLabels = {}
local BOOST_ICONS = { Luck = "🍀", Sheets = "🧻" }
for kind, boost in Config.Boosts do
	local chip = UI.Label({ Name = kind, Size = UDim2.fromOffset(200, 60), Text = "", TextColor3 = C.White, TextXAlignment = Enum.TextXAlignment.Left, Visible = false, Parent = chips })
	UI.TextStroke(chip, 3)
	UI.Make("UIPadding", { PaddingLeft = UDim.new(0, 64), Parent = chip })
	local icon = UI.Icon({ Name = "Icon", Position = UDim2.fromOffset(-64, 0), Size = UDim2.fromOffset(60, 60), TextColor3 = boost.Color, Parent = chip }, BOOST_ICONS[kind] or "⚡", kind == "Sheets" and "Sheets" or nil)
	if icon:IsA("TextLabel") then
		UI.TextStroke(icon, 2)
	end
	UI.Wiggle(icon, 10, 2.5)
	chipLabels[kind] = chip
end
UI.Hideable(chips, "Left")
local ends = {}
local function readBoosts(data)
	for kind, left in data and data.Boosts or {} do
		ends[kind] = os.clock() + left
	end
end
Net.ProfileChanged.Event:Connect(readBoosts)
readBoosts(Net.Data)
task.spawn(function()
	while true do
		for kind, chip in chipLabels do
			local left = (ends[kind] or 0) - os.clock()
			chip.Visible = left > 0
			if left > 0 then
				chip.Text = Config.Boosts[kind].Name .. "\n" .. UI.FormatTime(left)
			end
		end
		task.wait(0.5)
	end
end)

-- Pop the daily reward open when you join (if it's ready)
local shownDaily = false
local function maybeShowDaily(data)
	if data and not shownDaily and data.DailyReady then
		shownDaily = true
		task.delay(1.5, function()
			Menus.Open("Daily")
		end)
	end
end
Net.ProfileChanged.Event:Connect(maybeShowDaily)
maybeShowDaily(Net.Data)
applySettings(Net.Data)

return Extras
