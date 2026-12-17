-- The always-on screen bits: Sheets (top left), your best distance (top middle), and while your own roll is
-- going: the live distance, speed, paper left, and how far to the next egg zone.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local UI = require(script.Parent.UI)
local Net = require(script.Parent.Net)

local C = UI.Colors
local Hud = {}

-- ===== Sheets (top left) =====
local NAVY = Color3.fromRGB(25, 50, 95)
local sheetsPanel = UI.Panel({
	Name = "Sheets",
	-- (below Roblox's own menu buttons in the corner)
	Position = UDim2.fromOffset(16, 64),
	Size = UDim2.fromOffset(230, 64),
	BackgroundColor3 = NAVY,
	BackgroundTransparency = 0.1,
	Parent = UI.Root,
})
-- a little stack of toilet paper sheets as the icon
for i = 0, 2 do
	local sheet = UI.Make("Frame", {
		Name = "SheetIcon",
		Position = UDim2.fromOffset(12 + i * 4, 10 + i * 4),
		Size = UDim2.fromOffset(30, 36),
		BackgroundColor3 = i == 2 and C.White or Color3.fromRGB(225, 232, 245),
		Rotation = -8 + i * 6,
		Parent = sheetsPanel,
	})
	UI.Corner(sheet, 4)
	UI.Stroke(sheet, 2)
end
local sheetsText = UI.Label({
	Name = "Amount",
	Position = UDim2.fromOffset(60, 6),
	Size = UDim2.new(1, -70, 0, 34),
	Text = "0",
	TextColor3 = C.White,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = sheetsPanel,
})
UI.TextStroke(sheetsText, 2)
UI.Label({
	Name = "Caption",
	Position = UDim2.fromOffset(60, 38),
	Size = UDim2.new(1, -70, 0, 18),
	Text = "SHEETS",
	TextColor3 = Color3.fromRGB(170, 200, 255),
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = sheetsPanel,
})

local multText = UI.Label({
	Name = "Multiplier",
	Position = UDim2.fromOffset(20, 132),
	Size = UDim2.fromOffset(220, 22),
	Text = "",
	TextColor3 = Color3.fromRGB(120, 255, 140),
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = UI.Root,
})
UI.TextStroke(multText, 2)

-- ===== Title banner (top middle): the game name + your best distance =====
local bestPanel = UI.Panel({
	Name = "Best",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 10),
	Size = UDim2.fromOffset(500, 84),
	BackgroundColor3 = NAVY,
	BackgroundTransparency = 0.1,
	Parent = UI.Root,
})
UI.Wiggle(UI.Icon({ Name = "Icon", Position = UDim2.fromOffset(8, 4), Size = UDim2.fromOffset(76, 76), Parent = bestPanel }, "🧻", "Launch"), 12, 1.6)
local bannerTitle = UI.Label({
	Name = "Title",
	Position = UDim2.fromOffset(88, 6),
	Size = UDim2.new(1, -100, 0, 40),
	Text = "Roll a Toilet Paper for an Egg!",
	TextColor3 = C.White,
	Parent = bestPanel,
})
UI.TextStroke(bannerTitle, 3)
local logo = UI.ImageId("Logo")
if logo then -- the uploaded title logo replaces the text
	bannerTitle.Text = ""
	UI.Make("ImageLabel", { Name = "Logo", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = logo, ScaleType = Enum.ScaleType.Fit, Parent = bannerTitle })
end
local bestText = UI.Label({
	Name = "Text",
	Position = UDim2.fromOffset(88, 48),
	Size = UDim2.new(1, -100, 0, 28),
	Text = "BEST: 0 studs",
	TextColor3 = Color3.fromRGB(255, 235, 120),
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
		UI.FloatText("+" .. UI.Short(target - from), UDim2.fromOffset(200, 150), Color3.fromRGB(140, 255, 150))
	else
		sheetsText.Text = UI.Short(target)
	end
	shownSheets = target
	local w = profile.World or 1
	local best = w == 1 and (profile.Best or 0) or (profile.Bests and profile.Bests[tostring(w)] or 0)
	bestText.Text = (w == 1 and "BEST: " or string.upper(Config.Worlds[w].Name) .. " BEST: ") .. UI.Studs(best) .. " studs"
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

Net.Toast.OnClientEvent:Connect(Hud.Toast)

return Hud
