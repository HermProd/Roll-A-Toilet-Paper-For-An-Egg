-- The always-on screen bits: Sheets (top left), your best distance (top middle), and while your own roll is
-- going: the live distance, speed, paper left, and how far to the next egg zone.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local UI = require(script.Parent.UI)
local Net = require(script.Parent.Net)

local C = UI.Colors
local Hud = {}

-- ===== Stats under the left tiles: rebirths, then Sheets (big gold number) =====
local sheetsPanel = UI.Make("Frame", {
	Name = "Sheets",
	Position = UDim2.fromOffset(14, 458),
	Size = UDim2.fromOffset(200, 64),
	BackgroundTransparency = 1,
	Parent = UI.Root,
})
local rebirthIcon = UI.Icon({ Name = "RebirthIcon", Size = UDim2.fromOffset(26, 26), Parent = sheetsPanel }, "🔄")
local rebirthText = UI.Label({ Name = "Rebirths", Position = UDim2.fromOffset(30, 0), Size = UDim2.fromOffset(160, 26), Text = "0", TextColor3 = Color3.fromRGB(255, 90, 110), TextXAlignment = Enum.TextXAlignment.Left, Parent = sheetsPanel })
UI.TextStroke(rebirthText, 2)
UI.Wiggle(UI.Icon({ Name = "SheetIcon", Position = UDim2.fromOffset(0, 28), Size = UDim2.fromOffset(32, 34), Parent = sheetsPanel }, "🧻", "Sheets"), 8, 2)
local sheetsText = UI.Label({
	Name = "Amount",
	Position = UDim2.fromOffset(34, 28),
	Size = UDim2.fromOffset(170, 34),
	Text = "0",
	TextColor3 = Color3.fromRGB(255, 215, 60),
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = sheetsPanel,
})
UI.TextStroke(sheetsText, 3)
local _ = rebirthIcon

local multText = UI.Label({
	Name = "Multiplier",
	Position = UDim2.fromOffset(16, 524),
	Size = UDim2.fromOffset(220, 22),
	Text = "",
	TextColor3 = Color3.fromRGB(120, 255, 140),
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = UI.Root,
})
UI.TextStroke(multText, 2)

-- ===== Small pill at the top middle: your best distance =====
local bestPanel = UI.Panel({
	Name = "Best",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 8),
	Size = UDim2.fromOffset(300, 34),
	BackgroundColor3 = Color3.fromRGB(20, 30, 50),
	BackgroundTransparency = 0.25,
	Parent = UI.Root,
})
local pillStroke = bestPanel:FindFirstChildOfClass("UIStroke")
if pillStroke then
	pillStroke.Thickness = 2
end
UI.Wiggle(UI.Icon({ Name = "Icon", Position = UDim2.fromOffset(8, 3), Size = UDim2.fromOffset(28, 28), Parent = bestPanel }, "🏆", "Crown"), 10, 2)
local bestText = UI.Label({
	Name = "Text",
	Position = UDim2.fromOffset(40, 5),
	Size = UDim2.new(1, -50, 1, -10),
	Text = "Best: 0 studs",
	TextColor3 = Color3.fromRGB(140, 255, 140),
	Parent = bestPanel,
})
UI.TextStroke(bestText, 2)

-- ===== Live run info (under the best distance) =====
local live = UI.Make("Frame", {
	Name = "Live",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 20),
	Size = UDim2.fromOffset(420, 140),
	BackgroundTransparency = 1,
	Visible = false,
	Parent = UI.Root,
})
local distanceText = UI.Label({
	Name = "Distance",
	Size = UDim2.new(1, 0, 0, 70),
	Text = "0.0",
	TextColor3 = C.White,
	Parent = live,
})
UI.TextStroke(distanceText, 4)
local speedText = UI.Label({ -- (hidden: less on the screen)
	Name = "Speed",
	Position = UDim2.fromOffset(0, 70),
	Size = UDim2.new(1, 0, 0, 26),
	Text = "",
	Visible = false,
	TextColor3 = Color3.fromRGB(255, 235, 120),
	Parent = live,
})
UI.TextStroke(speedText, 2)
local paperBack = UI.Make("Frame", {
	Name = "PaperBar",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 74),
	Size = UDim2.fromOffset(260, 20),
	BackgroundColor3 = Color3.fromRGB(185, 140, 90),
	Parent = live,
})
UI.Corner(paperBack, 8)
UI.Stroke(paperBack, 3)
local paperFill = UI.Make("Frame", {
	Name = "Fill",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = C.White,
	Parent = paperBack,
})
UI.Corner(paperFill, 8)
local paperText = UI.Label({
	Name = "Label",
	Size = UDim2.fromScale(1, 1),
	Text = "PAPER LEFT",
	TextColor3 = C.Ink,
	ZIndex = 3,
	Parent = paperBack,
})
local nextText = UI.Label({
	Name = "Next",
	Position = UDim2.fromOffset(0, 100),
	Size = UDim2.new(1, 0, 0, 26),
	Text = "",
	TextColor3 = C.White,
	Parent = live,
})
UI.TextStroke(nextText, 2)

-- "BATHROOM EGG ZONE!" when you roll into a new zone
local zonePopup = UI.Label({
	Name = "ZonePopup",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(560, 70),
	Text = "",
	Visible = false,
	ZIndex = 40,
	Parent = UI.Root,
})
UI.TextStroke(zonePopup, 4)

-- Short messages from the server
local toast = UI.Label({
	Name = "Toast",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 280),
	Size = UDim2.fromOffset(520, 34),
	Text = "",
	TextColor3 = C.White,
	Visible = false,
	ZIndex = 60,
	Parent = UI.Root,
})
UI.TextStroke(toast, 2)

local toastId = 0
function Hud.Toast(text)
	toastId += 1
	local id = toastId
	toast.Text = text
	toast.TextTransparency = 0
	toast.Visible = true
	task.delay(2.5, function()
		if toastId == id then
			UI.Tween(toast, 0.3, { TextTransparency = 1 })
			task.wait(0.3)
			if toastId == id then
				toast.Visible = false
			end
		end
	end)
end

local shownSheets = 0
local function showProfile(profile)
	if not profile then
		return
	end
	local target = profile.Sheets or 0
	if target > shownSheets and shownSheets > 0 then
		-- count up
		local from = shownSheets
		task.spawn(function()
			for i = 1, 15 do
				sheetsText.Text = UI.Short(from + (target - from) * i / 15)
				task.wait(0.03)
			end
			sheetsText.Text = UI.Short(target)
		end)
		UI.PopIn(sheetsPanel)
		UI.FloatText("+" .. UI.Short(target - from), UDim2.fromOffset(150, 470), Color3.fromRGB(140, 255, 150))
	else
		sheetsText.Text = UI.Short(target)
	end
	shownSheets = target
	local w = profile.World or 1
	local best = w == 1 and (profile.Best or 0) or (profile.Bests and profile.Bests[tostring(w)] or 0)
	bestText.Text = (w == 1 and "Best: " or Config.Worlds[w].Name .. " best: ") .. UI.Studs(best) .. " studs"
	rebirthText.Text = UI.Short(profile.Rebirths or 0) .. ((profile.Rebirths or 0) == 1 and " Rebirth" or " Rebirths")
	local mult = profile.Stats and profile.Stats.Sheets or 1
	multText.Text = mult > 1.001 and ("x" .. (mult < 100 and string.format("%.1f", mult) or UI.Short(mult)) .. " Sheets") or ""
end
Net.ProfileChanged.Event:Connect(showProfile)
showProfile(Net.Data)

local currentZone = 1
local running = false

function Hud.StartRun()
	currentZone = 1
	running = true
	live.Visible = true
	UI.PopIn(live)
	UI.SetHudHidden(true) -- slide the buttons away while you watch your roll
end

-- Called every frame while your roll moves
function Hud.Update(distance, speed, paperLeft, finished)
	if not running then
		Hud.StartRun()
	end
	distanceText.Text = UI.Studs(distance) .. " studs"
	speedText.Text = finished and "STOPPED!" or string.format("%d studs/sec", math.floor(speed + 0.5))
	paperFill.Size = UDim2.fromScale(paperLeft, 1)
	paperText.Text = paperLeft > 0 and "PAPER LEFT" or "OUT OF PAPER!"
	local w = Net.Data and Net.Data.World or 1
	local zones = Config.Worlds[w].Zones
	local zoneIndex = Config.ZoneAt(distance, w)
	if zoneIndex > currentZone then
		currentZone = zoneIndex
		local zone = zones[zoneIndex]
		-- (no big text in the middle any more: just a sound and the distance bumps)
		UI.Sound("Zone", 0.9 + zoneIndex * 0.08)
		distanceText.TextColor3 = zone.Color
		UI.PopIn(distanceText)
		task.delay(0.6, function()
			distanceText.TextColor3 = C.White
		end)
	end
	local nextZone = zones[zoneIndex + 1]
	if nextZone then
		nextText.Text = "Next: " .. nextZone.Egg .. " in " .. math.ceil(nextZone.From - distance) .. " studs"
		nextText.TextColor3 = nextZone.Color
	else
		nextText.Text = "You reached the last zone!"
		nextText.TextColor3 = zones[#zones].Accent
	end
	if finished then
		running = false
	end
end

function Hud.HideLive()
	running = false
	live.Visible = false
	zonePopup.Visible = false
	UI.SetHudHidden(false)
end

UI.Hideable(sheetsPanel, "Left")
UI.Hideable(multText, "Left")
UI.Hideable(bestPanel, "Up")

-- ===== Bottom middle: rebirth progress bar + quick-buy buttons =====
local bottom = UI.Make("Frame", {
	Name = "Bottom",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -10),
	Size = UDim2.fromOffset(440, 96),
	BackgroundTransparency = 1,
	Parent = UI.Root,
})
local powerText = UI.Label({ Name = "SheetsRate", Size = UDim2.new(1, 0, 0, 22), Text = "", TextColor3 = C.White, Parent = bottom })
UI.TextStroke(powerText, 2)
local barBack = UI.Make("Frame", { Name = "Bar", Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = Color3.fromRGB(235, 235, 240), Parent = bottom })
UI.Corner(barBack, 8)
UI.Stroke(barBack, 3)
local barFill = UI.Make("Frame", { Name = "Fill", Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(60, 140, 255), Parent = barBack })
UI.Corner(barFill, 8)
UI.Gloss(barFill)
local barLeft = UI.Label({ Name = "Left", Position = UDim2.fromOffset(8, 3), Size = UDim2.new(0.5, -8, 1, -6), Text = "", TextColor3 = C.White, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3, Parent = barBack })
UI.TextStroke(barLeft, 2)
local barRight = UI.Label({ Name = "Right", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 3), Size = UDim2.new(0.5, -8, 1, -6), Text = "", TextColor3 = C.White, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3, Parent = barBack })
UI.TextStroke(barRight, 2)
local quick = UI.Make("Frame", { Name = "Quick", Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Parent = bottom })
UI.Make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 6), Parent = quick })
local quickButtons = {}
local function quickButton(key, color, onClick)
	local button, label = UI.IconButton({ Name = "Quick" .. key, Size = UDim2.fromOffset(142, 34), Color = color, Parent = quick }, "⚡", "", onClick)
	local icon = button:FindFirstChild("Icon")
	if icon then
		icon.Size = UDim2.new(0, 30, 1, 4)
	end
	label.Position = UDim2.fromOffset(30, 0)
	label.Size = UDim2.new(1, -32, 1, 0)
	quickButtons[key] = { Button = button, Label = label }
	return button
end
local function ask(...)
	local result = Net.Ask(...)
	if result.Ok then
		UI.Sound("Upgrade")
	elseif result.Error then
		Hud.Toast(result.Error)
	end
end
quickButton("Strength", Color3.fromRGB(255, 150, 30), function()
	ask("Upgrade", "Strength")
end)
quickButton("Endurance", Color3.fromRGB(255, 150, 30), function()
	ask("Upgrade", "Endurance")
end)
quickButton("Paper", Color3.fromRGB(170, 80, 240), function()
	local data = Net.Data
	local _, index = Config.PaperType(data and data.Paper or "Basic White")
	local nextPaper = Config.PaperTypes[index + 1]
	if nextPaper and not nextPaper.Secret then
		ask("BuyPaper", nextPaper.Name)
	end
end)
local function showBottom(data)
	if not data then
		return
	end
	local cost = data.RebirthCost or 1
	barFill.Size = UDim2.fromScale(math.clamp((data.Sheets or 0) / cost, 0, 1), 1)
	barLeft.Text = "Rebirth " .. ((data.Rebirths or 0) + 1)
	barRight.Text = UI.Short(data.Sheets or 0) .. " / " .. UI.Short(cost)
	local mult = data.Stats and data.Stats.Sheets or 1
	powerText.Text = "x" .. (mult < 100 and string.format("%.1f", mult) or UI.Short(mult)) .. " Sheets per roll"
	for key, entry in quickButtons do
		local text, can = nil, false
		if key == "Paper" then
			local _, index = Config.PaperType(data.Paper or "Basic White")
			local nextPaper = Config.PaperTypes[index + 1]
			if nextPaper and not nextPaper.Secret and not (data.Papers and data.Papers[nextPaper.Name]) then
				text = nextPaper.Name .. " " .. UI.Short(nextPaper.Cost)
				can = (data.Sheets or 0) >= nextPaper.Cost
			end
		else
			local c = data.Costs and data.Costs[key]
			if c then
				text = "+" .. key .. " " .. UI.Short(c)
				can = (data.Sheets or 0) >= c
			end
		end
		entry.Button.Visible = text ~= nil
		entry.Label.Text = text or ""
		entry.Button.AutoButtonColor = false
		entry.Label.TextTransparency = can and 0 or 0.35
	end
end
Net.ProfileChanged.Event:Connect(showBottom)
showBottom(Net.Data)
UI.Hideable(bottom, "Down")

Net.Toast.OnClientEvent:Connect(Hud.Toast)

return Hud
