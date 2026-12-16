-- The buttons on the left side and the panels they open: Upgrades and Eggs.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local UI = require(script.Parent.UI)
local Net = require(script.Parent.Net)

local C = UI.Colors
local Menus = {}
Menus.Toast = nil -- set by Main

local column = UI.Make("Frame", {
	Name = "LeftButtons",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 16, 0.5, 0),
	Size = UDim2.fromOffset(96, 220),
	BackgroundTransparency = 1,
	Parent = UI.Root,
})
UI.Make("UIListLayout", { Padding = UDim.new(0, 10), Parent = column })

local panels = {}

local function makePanel(name, titleText, color)
	local panel = UI.Panel({
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.fromOffset(460, 420),
		Visible = false,
		ZIndex = 25,
		Parent = UI.Root,
	})
	local bar = UI.Make("Frame", { Name = "TitleBar", Size = UDim2.new(1, 0, 0, 58), BackgroundColor3 = color, ZIndex = 26, Parent = panel })
	UI.Corner(bar, 16)
	local title = UI.Label({ Name = "Title", Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -90, 0, 42), Text = titleText, TextColor3 = C.White, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 27, Parent = bar })
	UI.TextStroke(title, 3)
	local close
	close = UI.Button({
		Name = "Close" .. name,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 8),
		Size = UDim2.fromOffset(44, 44),
		Text = "X",
		Color = C.Red,
		ZIndex = 28,
		Parent = panel,
	}, function()
		Menus.Close()
	end)
	panels[name] = { Frame = panel, Close = close }
	return panel
end

function Menus.Close()
	for _, p in panels do
		p.Frame.Visible = false
	end
	UI.Deselect()
end

local refreshers = {}
function Menus.Open(name)
	local wasOpen = panels[name].Frame.Visible
	Menus.Close()
	if wasOpen then
		return
	end
	if refreshers[name] then
		refreshers[name](Net.Data)
	end
	UI.PopIn(panels[name].Frame)
	UI.Select(panels[name].Focus or panels[name].Close)
end

local function sideButton(name, text, color, icon)
	local button = UI.Button({
		Name = name .. "Button",
		Size = UDim2.fromOffset(96, 96),
		Text = "",
		Color = color,
		Parent = column,
	}, function()
		Menus.Open(name)
	end)
	if icon == "egg" then -- a drawn egg
		local egg = UI.Make("Frame", { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 2), Size = UDim2.fromOffset(34, 44), BackgroundColor3 = Color3.fromRGB(255, 235, 170), Parent = button })
		UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = egg })
		UI.Stroke(egg, 2)
	else
		local iconLabel = UI.Label({ Name = "Icon", Size = UDim2.new(1, 0, 0.62, 0), Text = icon, TextColor3 = C.White, Parent = button })
		UI.TextStroke(iconLabel, 2)
	end
	local label = UI.Label({ Name = "Label", Position = UDim2.fromScale(0, 0.64), Size = UDim2.new(1, 0, 0.36, 0), Text = text, TextColor3 = C.White, Parent = button })
	UI.TextStroke(label, 2)
	return button
end

-- ===== Upgrades =====
local upgrades = makePanel("Upgrades", "UPGRADES", C.Orange)
upgrades.Size = UDim2.fromOffset(480, 460)
local upgradeCards = {}
for i, upgrade in Config.Upgrades do
	local card = UI.Make("Frame", { Name = upgrade.Id, Position = UDim2.fromOffset(20, 72 + (i - 1) * 160), Size = UDim2.new(1, -40, 0, 150), BackgroundColor3 = C.PanelDark, ZIndex = 26, Parent = upgrades })
	UI.Corner(card, 14)
	local title = UI.Label({ Name = "Title", Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -32, 0, 36), Text = upgrade.Name, TextColor3 = upgrade.Color, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 27, Parent = card })
	UI.TextStroke(title, 2)
	local level = UI.Label({ Name = "Level", Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -32, 0, 36), Text = "", TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 27, Parent = card })
	UI.Label({ Name = "About", Position = UDim2.fromOffset(16, 46), Size = UDim2.new(1, -32, 0, 22), Text = upgrade.About, TextColor3 = C.Grey, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 27, Parent = card })
	local stat = UI.Label({ Name = "Stat", Position = UDim2.fromOffset(16, 86), Size = UDim2.new(0.42, 0, 0, 40), Text = "", TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 27, Parent = card })
	local buy
	buy = UI.Button({
		Name = "Buy" .. upgrade.Id,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -14, 1, -14),
		Size = UDim2.fromOffset(220, 60),
		Text = "",
		Color = C.Green,
		ZIndex = 28,
		Parent = card,
	}, function()
		local result = Net.Ask("Upgrade", upgrade.Id)
		if result.Ok then
			UI.Sound("Upgrade")
			UI.PopIn(card)
		else
			UI.Shake(buy)
			if Menus.Toast and result.Error then
				Menus.Toast(result.Error)
			end
		end
	end)
	upgradeCards[upgrade.Id] = { Level = level, Stat = stat, Buy = buy }
	if i == 1 then
		panels.Upgrades.Focus = buy
	end
end
UI.Label({ Name = "Tip", Position = UDim2.fromOffset(20, 396), Size = UDim2.new(1, -40, 0, 48), Text = "Tip: a PERFECT! launch goes way farther than a Weak one. Practice the timing!", TextColor3 = C.Ink, TextWrapped = true, ZIndex = 26, Parent = upgrades })

refreshers.Upgrades = function(data)
	if not data or not data.Levels then
		return
	end
	for _, upgrade in Config.Upgrades do
		local card = upgradeCards[upgrade.Id]
		local lvl = data.Levels[upgrade.Id] or 1
		local cost = data.Costs and data.Costs[upgrade.Id]
		card.Level.Text = "Level " .. lvl
		local now = Config.UpgradeMultiplier(upgrade.Id, lvl)
		if cost then
			card.Stat.Text = string.format("x%.1f -> x%.1f", now, Config.UpgradeMultiplier(upgrade.Id, lvl + 1))
			card.Buy.Text = UI.Short(cost) .. " Sheets"
			card.Buy.BackgroundColor3 = (data.Sheets >= cost) and C.Green or C.Grey
		else
			card.Stat.Text = string.format("x%.1f (MAX)", now)
			card.Buy.Text = "MAXED OUT"
			card.Buy.BackgroundColor3 = C.Grey
		end
	end
end

-- ===== Eggs =====
local eggs = makePanel("Eggs", "MY EGGS", C.Purple)
local grid = UI.Make("Frame", { Name = "Grid", Position = UDim2.fromOffset(20, 72), Size = UDim2.new(1, -40, 0, 270), BackgroundTransparency = 1, ZIndex = 26, Parent = eggs })
UI.Make("UIGridLayout", { CellSize = UDim2.fromOffset(130, 128), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
UI.Label({ Name = "Note", Position = UDim2.fromOffset(20, 350), Size = UDim2.new(1, -40, 0, 54), Text = "Roll farther to win rarer eggs. Hatching eggs into pets is coming in the next update!", TextColor3 = C.Grey, TextWrapped = true, ZIndex = 26, Parent = eggs })
local eggCards = {}
for i, zone in Config.Zones do
	local card = UI.Make("Frame", { Name = zone.Egg, LayoutOrder = i, BackgroundColor3 = zone.Color:Lerp(Color3.new(1, 1, 1), 0.7), ZIndex = 27, Parent = grid })
	UI.Corner(card, 12)
	UI.Stroke(card, 3)
	local icon = UI.Make("Frame", { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(44, 58), BackgroundColor3 = zone.Color, ZIndex = 28, Parent = card })
	UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = icon })
	UI.Stroke(icon, 3)
	local nameLabel = UI.Label({ Name = "EggName", Position = UDim2.fromOffset(4, 70), Size = UDim2.new(1, -8, 0, 24), Text = zone.Egg, ZIndex = 28, Parent = card })
	local count = UI.Label({ Name = "Count", Position = UDim2.fromOffset(4, 96), Size = UDim2.new(1, -8, 0, 24), Text = "", ZIndex = 28, Parent = card })
	eggCards[zone.Egg] = { Card = card, Icon = icon, Name = nameLabel, Count = count, Zone = zone }
end

refreshers.Eggs = function(data)
	local owned = data and data.Eggs or {}
	for egg, card in eggCards do
		local n = owned[egg] or 0
		if n > 0 then
			card.Icon.BackgroundColor3 = card.Zone.Color
			card.Name.Text = egg
			card.Count.Text = "x" .. UI.Short(n)
			card.Count.TextColor3 = C.Ink
		else
			card.Icon.BackgroundColor3 = C.Grey
			card.Name.Text = egg == "Secret Egg" and "???" or egg
			card.Count.Text = "Roll " .. card.Zone.From .. "+ studs"
			card.Count.TextColor3 = C.Grey
		end
	end
end

sideButton("Upgrades", "UPGRADE", C.Orange, "+")
sideButton("Eggs", "EGGS", C.Purple, "egg")

Net.ProfileChanged.Event:Connect(function(data)
	for name, refresh in refreshers do
		if panels[name].Frame.Visible then
			refresh(data)
		end
	end
end)

return Menus
