-- The buttons on the left side and the panels they open: Upgrades, Eggs and Pets.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local UI = require(script.Parent.UI)
local Net = require(script.Parent.Net)
local PetModels = require(script.Parent.PetModels)

local C = UI.Colors
local Menus = {}
Menus.Toast = nil -- set by Main
Menus.Hatch = nil -- set by Main: function(eggName, count)

local column = UI.Make("Frame", {
	Name = "LeftButtons",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 16, 0.5, 0),
	Size = UDim2.fromOffset(96, 330),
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
	elseif icon == "pet" then -- a little pet face
		local view = UI.Make("ViewportFrame", { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -2), Size = UDim2.fromOffset(60, 54), BackgroundTransparency = 1, Parent = button })
		PetModels.Show(view, Config.Pets[1].Name)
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
eggs.Size = UDim2.fromOffset(480, 500)
local grid = UI.Make("Frame", { Name = "Grid", Position = UDim2.fromOffset(20, 72), Size = UDim2.new(1, -40, 0, 340), BackgroundTransparency = 1, ZIndex = 26, Parent = eggs })
UI.Make("UIGridLayout", { CellSize = UDim2.fromOffset(136, 160), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
local eggNote = UI.Label({ Name = "Note", Position = UDim2.fromOffset(20, 420), Size = UDim2.new(1, -40, 0, 66), Text = "Roll farther to win rarer eggs, then hatch them into pets! Pets boost your Sheets.", TextColor3 = C.Ink, TextWrapped = true, ZIndex = 26, Parent = eggs })
local defaultNote = eggNote.Text
local eggCards = {}

local function showInside(eggName)
	local parts = {}
	for _, pet in Config.PetsIn(eggName) do
		table.insert(parts, string.format("%s %g%%", pet.Name, pet.Chance))
	end
	eggNote.Text = eggName .. ": " .. table.concat(parts, ", ")
end

for i, zone in Config.Zones do
	local card = UI.Make("TextButton", { Name = zone.Egg, LayoutOrder = i, Text = "", AutoButtonColor = false, Selectable = false, BackgroundColor3 = zone.Color:Lerp(Color3.new(1, 1, 1), 0.7), ZIndex = 27, Parent = grid })
	UI.Corner(card, 12)
	UI.Stroke(card, 3)
	local icon = UI.Make("Frame", { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(40, 52), BackgroundColor3 = zone.Color, ZIndex = 28, Parent = card })
	UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = icon })
	UI.Stroke(icon, 3)
	local nameLabel = UI.Label({ Name = "EggName", Position = UDim2.fromOffset(4, 62), Size = UDim2.new(1, -8, 0, 22), Text = zone.Egg, ZIndex = 28, Parent = card })
	local count = UI.Label({ Name = "Count", Position = UDim2.fromOffset(4, 86), Size = UDim2.new(1, -8, 0, 20), Text = "", ZIndex = 28, Parent = card })
	local hatch1 = UI.Button({ Name = "Hatch1", Position = UDim2.fromOffset(6, 112), Size = UDim2.new(0.62, -8, 0, 40), Text = "HATCH", Color = C.Green, ZIndex = 29, Parent = card }, function()
		if Menus.Hatch then
			Menus.Close()
			Menus.Hatch(zone.Egg, 1)
		end
	end)
	local hatch3 = UI.Button({ Name = "Hatch3", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 112), Size = UDim2.new(0.38, -4, 0, 40), Text = "x3", Color = C.Blue, ZIndex = 29, Parent = card }, function()
		if Menus.Hatch then
			Menus.Close()
			Menus.Hatch(zone.Egg, 3)
		end
	end)
	card.Activated:Connect(function()
		showInside(zone.Egg)
	end)
	card.MouseEnter:Connect(function()
		showInside(zone.Egg)
	end)
	hatch1.SelectionGained:Connect(function()
		showInside(zone.Egg)
	end)
	eggCards[zone.Egg] = { Card = card, Icon = icon, Name = nameLabel, Count = count, Zone = zone, Hatch1 = hatch1, Hatch3 = hatch3, Order = i }
end

refreshers.Eggs = function(data)
	local owned = data and data.Eggs or {}
	eggNote.Text = defaultNote
	local focus = nil
	for egg, card in eggCards do
		local n = owned[egg] or 0
		card.Hatch1.Visible = n > 0
		card.Hatch3.Visible = n >= 3
		card.Hatch1.Size = n >= 3 and UDim2.new(0.62, -8, 0, 40) or UDim2.new(1, -12, 0, 40)
		if n > 0 then
			card.Icon.BackgroundColor3 = card.Zone.Color
			card.Name.Text = egg
			card.Count.Text = "x" .. UI.Short(n)
			card.Count.TextColor3 = C.Ink
			if not focus or card.Order > focus.Order then
				focus = card
			end
		else
			card.Icon.BackgroundColor3 = C.Grey
			card.Name.Text = egg == "Secret Egg" and "???" or egg
			card.Count.Text = "Roll " .. card.Zone.From .. "+ studs"
			card.Count.TextColor3 = C.Grey
		end
	end
	panels.Eggs.Focus = focus and focus.Hatch1 or nil
end

-- ===== Pets =====
local petsPanel = makePanel("Pets", "MY PETS", C.Green)
petsPanel.Size = UDim2.fromOffset(620, 520)
local petInfo = UI.Label({ Name = "Info", Position = UDim2.fromOffset(20, 66), Size = UDim2.new(1, -220, 0, 34), Text = "", TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 26, Parent = petsPanel })
local equipBest = UI.Button({ Name = "EquipBest", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 64), Size = UDim2.fromOffset(170, 40), Text = "Equip Best", Color = C.Blue, ZIndex = 27, Parent = petsPanel }, function()
	Net.Ask("EquipBest")
	UI.Sound("Upgrade")
end)
local petGrid = UI.Make("ScrollingFrame", {
	Name = "PetGrid",
	Position = UDim2.fromOffset(20, 110),
	Size = UDim2.new(1, -40, 0, 250),
	BackgroundColor3 = C.PanelDark,
	BorderSizePixel = 0,
	ScrollBarThickness = 8,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ZIndex = 26,
	Parent = petsPanel,
})
UI.Corner(petGrid, 12)
UI.Make("UIGridLayout", { CellSize = UDim2.fromOffset(100, 116), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = petGrid })
UI.Make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), Parent = petGrid })
local emptyLabel = UI.Label({ Name = "Empty", Position = UDim2.fromOffset(20, 200), Size = UDim2.new(1, -40, 0, 60), Text = "No pets yet! Open MY EGGS and hatch one.", TextColor3 = C.Grey, ZIndex = 30, Parent = petsPanel })

-- the selected pet's details
local details = UI.Make("Frame", { Name = "Details", Position = UDim2.fromOffset(20, 370), Size = UDim2.new(1, -40, 0, 134), BackgroundColor3 = C.PanelDark, Visible = false, ZIndex = 26, Parent = petsPanel })
UI.Corner(details, 12)
local detailView = UI.Make("ViewportFrame", { Name = "View", Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(118, 118), BackgroundTransparency = 1, ZIndex = 27, Parent = details })
local detailName = UI.Label({ Name = "PetName", Position = UDim2.fromOffset(134, 8), Size = UDim2.new(1, -144, 0, 32), Text = "", TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 27, Parent = details })
local detailRarity = UI.Label({ Name = "Rarity", Position = UDim2.fromOffset(134, 40), Size = UDim2.new(0.5, 0, 0, 24), Text = "", TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 27, Parent = details })
UI.TextStroke(detailRarity, 1)
local detailBoost = UI.Label({ Name = "Boost", Position = UDim2.new(0.5, 0, 0, 40), Size = UDim2.new(0.5, -10, 0, 24), Text = "", TextColor3 = C.Green, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 27, Parent = details })

local selectedId = nil
local deleteArmed = false
local function act(action)
	if not selectedId then
		return
	end
	local result = Net.Ask(action, selectedId)
	if not result.Ok and result.Error and Menus.Toast then
		Menus.Toast(result.Error)
	elseif result.Ok then
		UI.Sound("Click")
	end
end
local equipButton = UI.Button({ Name = "EquipPet", Position = UDim2.fromOffset(134, 76), Size = UDim2.fromOffset(140, 48), Text = "Equip", Color = C.Green, ZIndex = 28, Parent = details }, function()
	local data = Net.Data
	act(data and table.find(data.Equipped, selectedId) and "Unequip" or "Equip")
end)
local favButton = UI.Button({ Name = "FavPet", Position = UDim2.fromOffset(282, 76), Size = UDim2.fromOffset(130, 48), Text = "Favorite", Color = C.Gold, ZIndex = 28, Parent = details }, function()
	act("Favorite")
end)
local deleteButton
deleteButton = UI.Button({ Name = "DeletePet", Position = UDim2.fromOffset(420, 76), Size = UDim2.fromOffset(120, 48), Text = "Delete", Color = C.Red, ZIndex = 28, Parent = details }, function()
	if not deleteArmed then
		deleteArmed = true
		deleteButton.Text = "Sure?"
		return
	end
	deleteArmed = false
	act("Delete")
end)

local function findPet(data, id)
	for _, pet in data and data.Pets or {} do
		if pet.Id == id then
			return pet
		end
	end
	return nil
end

local function showDetails(data)
	local owned = findPet(data, selectedId)
	if not owned then
		selectedId = nil
		details.Visible = false
		return
	end
	local pet = Config.Pet(owned.Name)
	details.Visible = true
	if detailName.Text ~= owned.Name then
		PetModels.Show(detailView, owned.Name)
	end
	detailName.Text = owned.Name
	detailRarity.Text = pet.Rarity
	detailRarity.TextColor3 = Config.Rarities[pet.Rarity]
	detailBoost.Text = string.format("x%g Sheets", pet.Boost)
	local equipped = table.find(data.Equipped, owned.Id) ~= nil
	equipButton.Text = equipped and "Unequip" or "Equip"
	equipButton.BackgroundColor3 = equipped and C.Grey or C.Green
	favButton.Text = owned.Fav and "Unfavorite" or "Favorite"
	deleteArmed = false
	deleteButton.Text = "Delete"
	deleteButton.BackgroundColor3 = owned.Fav and C.Grey or C.Red
end

local petCards = {} -- [pet Id] = card
refreshers.Pets = function(data)
	if not data then
		return
	end
	local list = data.Pets or {}
	petInfo.Text = string.format("Equipped %d/%d   |   Sheets boost x%.1f   |   %d/%d pets", #data.Equipped, Config.PetSlots, data.PetMultiplier or 1, #list, Config.MaxPets)
	emptyLabel.Visible = #list == 0
	-- best pets first, equipped at the very front
	local sorted = table.clone(list)
	table.sort(sorted, function(a, b)
		local ea, eb = table.find(data.Equipped, a.Id) ~= nil, table.find(data.Equipped, b.Id) ~= nil
		if ea ~= eb then
			return ea
		end
		local pa, pb = Config.Pet(a.Name).Boost, Config.Pet(b.Name).Boost
		if pa ~= pb then
			return pa > pb
		end
		return a.Id < b.Id
	end)
	local keep = {}
	for order, owned in sorted do
		keep[owned.Id] = true
		local pet = Config.Pet(owned.Name)
		local card = petCards[owned.Id]
		if not card then
			card = UI.Make("TextButton", { Name = "Pet" .. owned.Id, Text = "", AutoButtonColor = false, Selectable = true, BackgroundColor3 = Config.Rarities[pet.Rarity]:Lerp(C.White, 0.7), ZIndex = 27, Parent = petGrid })
			UI.Corner(card, 10)
			UI.Make("UIStroke", { Name = "Border", Thickness = 3, Color = C.Ink, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = card })
			local view = UI.Make("ViewportFrame", { Name = "View", Position = UDim2.fromOffset(6, 4), Size = UDim2.new(1, -12, 0, 72), BackgroundTransparency = 1, ZIndex = 28, Parent = card })
			PetModels.Show(view, owned.Name)
			UI.Label({ Name = "PetName", Position = UDim2.fromOffset(4, 76), Size = UDim2.new(1, -8, 0, 18), Text = owned.Name, ZIndex = 28, Parent = card })
			UI.Label({ Name = "Boost", Position = UDim2.fromOffset(4, 94), Size = UDim2.new(1, -8, 0, 18), Text = string.format("x%g", pet.Boost), TextColor3 = Color3.fromRGB(30, 140, 60), ZIndex = 28, Parent = card })
			local tag = UI.Label({ Name = "Tag", Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(40, 18), Text = "", TextColor3 = C.White, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 29, Parent = card })
			UI.TextStroke(tag, 2)
			local id = owned.Id
			card.Activated:Connect(function()
				UI.Sound("Click")
				selectedId = id
				showDetails(Net.Data)
				UI.Select(equipButton)
			end)
			petCards[owned.Id] = card
		end
		card.LayoutOrder = order
		local equipped = table.find(data.Equipped, owned.Id) ~= nil
		card.Border.Color = equipped and C.Green or C.Ink
		card.Border.Thickness = equipped and 5 or 3
		card.Tag.Text = (equipped and "ON" or "") .. (owned.Fav and " FAV" or "")
	end
	for id, card in petCards do
		if not keep[id] then
			card:Destroy()
			petCards[id] = nil
		end
	end
	showDetails(data)
	panels.Pets.Focus = sorted[1] and petCards[sorted[1].Id] or equipBest
end

sideButton("Upgrades", "UPGRADE", C.Orange, "+")
sideButton("Eggs", "EGGS", C.Purple, "egg")
sideButton("Pets", "PETS", C.Green, "pet")

Net.ProfileChanged.Event:Connect(function(data)
	for name, refresh in refreshers do
		if panels[name].Frame.Visible then
			refresh(data)
		end
	end
end)

return Menus
