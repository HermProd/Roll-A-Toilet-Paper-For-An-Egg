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

-- Left side: a wide Shop tile on top, then a 2-column grid of square tiles
local TILE = 62
local column = UI.Make("Frame", {
	Name = "LeftButtons",
	Position = UDim2.fromOffset(16, 64),
	Size = UDim2.fromOffset(TILE * 2 + 6, 400),
	BackgroundTransparency = 1,
	Parent = UI.Root,
})
UI.Make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = column })
local tiles = UI.Make("Frame", { Name = "Tiles", LayoutOrder = 2, Size = UDim2.fromOffset(TILE * 2 + 6, (TILE + 6) * 5), BackgroundTransparency = 1, Parent = column })
UI.Make("UIGridLayout", { CellSize = UDim2.fromOffset(TILE, TILE), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = tiles })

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
	UI.Gloss(bar)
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

local ICONS = { ["+"] = "📈", roll = "🧻", egg = "🥚", pet = "🐾", ["?"] = "📖", ["!"] = "⭐", ["7"] = "🎁", shop = "🛒" }
-- every tile has its own color, and a fixed spot in the grid
local TILE_COLORS = {
	Shop = Color3.fromRGB(235, 50, 60), Pets = Color3.fromRGB(255, 185, 40), Eggs = Color3.fromRGB(170, 90, 240),
	Upgrades = Color3.fromRGB(60, 200, 90), Paper = Color3.fromRGB(60, 150, 255), Rebirth = Color3.fromRGB(240, 80, 120),
	Worlds = Color3.fromRGB(40, 190, 200), Daily = Color3.fromRGB(255, 130, 60), Goals = Color3.fromRGB(120, 100, 255),
	Index = Color3.fromRGB(230, 170, 30), Auto = Color3.fromRGB(110, 120, 140),
}
local TILE_ORDER = { Pets = 1, Eggs = 2, Upgrades = 3, Paper = 4, Rebirth = 5, Worlds = 6, Daily = 7, Goals = 8, Index = 9, Auto = 10 }
local function sideButton(name, text, color, icon)
	local props = {
		Name = name .. "Button",
		Color = TILE_COLORS[name] or color,
		LayoutOrder = TILE_ORDER[name] or 20,
		Parent = tiles,
	}
	if name == "Shop" then -- the wide one on top
		props.Size = UDim2.fromOffset(TILE * 2 + 6, 42)
		props.LayoutOrder = 1
		props.Parent = column
		local button, label = UI.IconButton(props, ICONS[icon] or icon, text, function()
			Menus.Open(name)
		end)
		return button, label
	end
	local button, label = UI.Tile(props, ICONS[icon] or icon, text, function()
		Menus.Open(name)
	end)
	return button, label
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
local grid = UI.Make("ScrollingFrame", {
	Name = "Grid",
	Position = UDim2.fromOffset(20, 72),
	Size = UDim2.new(1, -40, 0, 340),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 8,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ZIndex = 26,
	Parent = eggs,
})
UI.Make("UIGridLayout", { CellSize = UDim2.fromOffset(128, 160), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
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

local eggWorld = {} -- [egg] = world number
for w, world in Config.Worlds do
	for _, zone in world.Zones do
		eggWorld[zone.Egg] = w
	end
end
for i, zone in Config.AllZones() do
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
	local maxWorld = data and data.MaxWorld or 1
	for egg, card in eggCards do
		local n = owned[egg] or 0
		local w = eggWorld[egg] or 1
		-- eggs from worlds you haven't unlocked only show once you have one
		card.Card.Visible = n > 0 or w <= maxWorld or w == maxWorld + 1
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
			card.Name.Text = (egg == "Secret Egg" or w > maxWorld) and "???" or egg
			card.Count.Text = w > maxWorld and ("World " .. w .. " egg")
				or w > 1 and ("World " .. w .. ": " .. card.Zone.From .. "+")
				or ("Roll " .. card.Zone.From .. "+ studs")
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

local combineButton = UI.Button({ Name = "CombinePet", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 4), Size = UDim2.fromOffset(190, 34), Text = "Make Golden", Color = C.Gold, ZIndex = 28, Parent = details }, function()
	act("Combine")
end)
detailName.Size = UDim2.new(1, -350, 0, 32)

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
	local title = (owned.Gold and "Golden " or "") .. owned.Name
	if detailName.Text ~= title then
		PetModels.Show(detailView, owned.Name, owned.Gold)
	end
	detailName.Text = title
	detailName.TextColor3 = owned.Gold and Color3.fromRGB(200, 140, 0) or C.Ink
	detailRarity.Text = pet.Rarity .. (owned.Gold and " (Golden)" or "")
	detailRarity.TextColor3 = Config.Rarities[pet.Rarity]
	detailBoost.Text = string.format("x%.4g Sheets", Config.PetBoost(owned.Name, owned.Gold))
	-- how many of this pet could be combined into a golden one
	local copies = 0
	for _, other in data.Pets do
		if other.Name == owned.Name and not other.Gold and not other.Fav then
			copies += 1
		end
	end
	combineButton.Visible = not owned.Gold
	combineButton.Text = string.format("Make Golden %d/%d", math.min(copies, Config.CombineCount), Config.CombineCount)
	combineButton.BackgroundColor3 = copies >= Config.CombineCount and C.Gold or C.Grey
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
	petInfo.Text = string.format("Equipped %d/%d   |   Sheets boost x%.1f   |   %d/%d pets", #data.Equipped, data.PetSlots or Config.PetSlots, data.PetMultiplier or 1, #list, Config.MaxPets)
	emptyLabel.Visible = #list == 0
	-- best pets first, equipped at the very front
	local sorted = table.clone(list)
	table.sort(sorted, function(a, b)
		local ea, eb = table.find(data.Equipped, a.Id) ~= nil, table.find(data.Equipped, b.Id) ~= nil
		if ea ~= eb then
			return ea
		end
		local pa, pb = Config.PetBoost(a.Name, a.Gold), Config.PetBoost(b.Name, b.Gold)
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
			PetModels.Show(view, owned.Name, owned.Gold)
			if owned.Gold then
				card.BackgroundColor3 = Color3.fromRGB(255, 225, 120)
			end
			UI.Label({ Name = "PetName", Position = UDim2.fromOffset(4, 76), Size = UDim2.new(1, -8, 0, 18), Text = owned.Name, ZIndex = 28, Parent = card })
			UI.Label({ Name = "Boost", Position = UDim2.fromOffset(4, 94), Size = UDim2.new(1, -8, 0, 18), Text = string.format("x%.4g", Config.PetBoost(owned.Name, owned.Gold)), TextColor3 = Color3.fromRGB(30, 140, 60), ZIndex = 28, Parent = card })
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
		card.Tag.Text = (equipped and "ON" or "") .. (owned.Fav and " FAV" or "") .. (owned.Gold and " GOLD" or "")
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

-- ===== Paper types =====
local paperPanel = makePanel("Paper", "TOILET PAPER", C.Blue)
paperPanel.Size = UDim2.fromOffset(600, 520)
UI.Label({ Name = "About", Position = UDim2.fromOffset(20, 64), Size = UDim2.new(1, -40, 0, 26), Text = "Better paper = faster, longer rolls, more Sheets and luckier hatches. Yours forever!", TextColor3 = C.Grey, ZIndex = 26, Parent = paperPanel })
local paperList = UI.Make("ScrollingFrame", {
	Name = "PaperList",
	Position = UDim2.fromOffset(20, 96),
	Size = UDim2.new(1, -40, 1, -112),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 8,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ZIndex = 26,
	Parent = paperPanel,
})
UI.Make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = paperList })
UI.Make("UIPadding", { PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), Parent = paperList })
local paperRows = {}
for i, paper in Config.PaperTypes do
	local rowFrame = UI.Make("Frame", { Name = paper.Name, LayoutOrder = i, Size = UDim2.new(1, 0, 0, 84), BackgroundColor3 = C.PanelDark, ZIndex = 27, Parent = paperList })
	UI.Corner(rowFrame, 12)
	local swatch = UI.Make("Frame", { Name = "Swatch", Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(60, 60), BackgroundColor3 = paper.Color, ZIndex = 28, Parent = rowFrame })
	UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = swatch })
	UI.Stroke(swatch, 3)
	if paper.Rainbow then
		UI.Make("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 90)), ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 230, 80)), ColorSequenceKeypoint.new(0.66, Color3.fromRGB(80, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 100, 255)) }), Parent = swatch })
	end
	local hole = UI.Make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.34, 0.34), BackgroundColor3 = Color3.fromRGB(185, 140, 90), ZIndex = 29, Parent = swatch })
	UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = hole })
	local title = UI.Label({ Name = "Title", Position = UDim2.fromOffset(86, 8), Size = UDim2.new(1, -290, 0, 32), Text = string.upper(paper.Name), TextColor3 = paper.Color, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 28, Parent = rowFrame })
	UI.TextStroke(title, 2)
	UI.Label({ Name = "Stats", Position = UDim2.fromOffset(86, 44), Size = UDim2.new(1, -290, 0, 30), TextWrapped = true, Text = string.format("Speed x%g  Paper x%g  Sheets x%g  Luck x%g", paper.Speed, paper.Paper, paper.Sheets, paper.Luck), TextColor3 = C.Ink, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 28, Parent = rowFrame })
	local button
	button = UI.Button({ Name = "Get", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(180, 56), Text = "", Color = C.Green, ZIndex = 29, Parent = rowFrame }, function()
		local data = Net.Data
		local result
		if data and data.Papers and data.Papers[paper.Name] then
			result = Net.Ask("EquipPaper", paper.Name)
		else
			result = Net.Ask("BuyPaper", paper.Name)
		end
		if result.Ok then
			UI.Sound(result.Bought and "Upgrade" or "Click")
			UI.PopIn(rowFrame)
		else
			UI.Shake(button)
			if Menus.Toast and result.Error then
				Menus.Toast(result.Error)
			end
		end
	end)
	paperRows[paper.Name] = { Row = rowFrame, Button = button, Paper = paper }
end

refreshers.Paper = function(data)
	if not data or not data.Papers then
		return
	end
	local focus = nil
	for i, paper in Config.PaperTypes do
		local row = paperRows[paper.Name]
		local owned = data.Papers[paper.Name]
		local previous = Config.PaperTypes[i - 1]
		if data.Paper == paper.Name then
			row.Button.Text = "IN USE"
			row.Button.BackgroundColor3 = C.Grey
		elseif owned then
			row.Button.Text = "Use"
			row.Button.BackgroundColor3 = C.Blue
		elseif paper.Secret then
			row.Button.Text = "Complete the Index"
			row.Button.BackgroundColor3 = C.Grey
		elseif previous and not data.Papers[previous.Name] then
			row.Button.Text = "Locked"
			row.Button.BackgroundColor3 = C.Grey
		else
			row.Button.Text = UI.Short(paper.Cost) .. " Sheets"
			row.Button.BackgroundColor3 = data.Sheets >= paper.Cost and C.Green or C.Grey
			focus = focus or row.Button
		end
	end
	panels.Paper.Focus = focus or paperRows[data.Paper] and paperRows[data.Paper].Button
end

-- ===== Pet index =====
local indexPanel = makePanel("Index", "PET INDEX", C.Gold)
indexPanel.Size = UDim2.fromOffset(640, 540)
local indexInfo = UI.Label({ Name = "Info", Position = UDim2.fromOffset(20, 64), Size = UDim2.new(1, -40, 0, 28), Text = "", ZIndex = 26, Parent = indexPanel })
local indexList = UI.Make("ScrollingFrame", {
	Name = "IndexList",
	Position = UDim2.fromOffset(20, 98),
	Size = UDim2.new(1, -40, 1, -150),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 8,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ZIndex = 26,
	Parent = indexPanel,
})
UI.Make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = indexList })
UI.Label({ Name = "Goal", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 20, 1, -12), Size = UDim2.new(1, -40, 0, 36), Text = "Each finished egg page: +" .. math.floor(Config.IndexBonus * 100) .. "% Sheets forever. Finish every Backyard page: SECRET paper!", TextColor3 = C.Purple, TextWrapped = true, ZIndex = 26, Parent = indexPanel })
local indexSlots = {} -- [pet name] = { View, Name }
local indexPages = {} -- [egg] = { Count }
for i, zone in Config.AllZones() do
	local page = UI.Make("Frame", { Name = zone.Egg, LayoutOrder = i, Size = UDim2.new(1, -12, 0, 128), BackgroundColor3 = zone.Color:Lerp(C.White, 0.75), ZIndex = 27, Parent = indexList })
	UI.Corner(page, 12)
	local title = UI.Label({ Name = "Title", Position = UDim2.fromOffset(12, 4), Size = UDim2.new(0.6, 0, 0, 26), Text = string.upper(zone.Egg), TextColor3 = zone.Accent, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 28, Parent = page })
	UI.TextStroke(title, 1)
	local count = UI.Label({ Name = "Count", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 4), Size = UDim2.new(0.4, 0, 0, 26), Text = "", TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 28, Parent = page })
	indexPages[zone.Egg] = { Count = count, Page = page }
	for j, pet in Config.PetsIn(zone.Egg) do
		local slot = UI.Make("Frame", { Name = pet.Name, Position = UDim2.fromOffset(12 + (j - 1) * 146, 32), Size = UDim2.fromOffset(138, 90), BackgroundColor3 = C.White, BackgroundTransparency = 0.3, ZIndex = 28, Parent = page })
		UI.Corner(slot, 10)
		local view = UI.Make("ViewportFrame", { Name = "View", Position = UDim2.fromOffset(4, 2), Size = UDim2.new(1, -8, 0, 62), BackgroundTransparency = 1, ZIndex = 29, Parent = slot })
		PetModels.Show(view, pet.Name)
		local label = UI.Label({ Name = "PetName", Position = UDim2.fromOffset(4, 64), Size = UDim2.new(1, -8, 0, 22), Text = "???", ZIndex = 29, Parent = slot })
		indexSlots[pet.Name] = { View = view, Name = label, Pet = pet }
	end
end

refreshers.Index = function(data)
	local index = data and data.Index or {}
	local pages, _, found, total = Config.IndexProgress(index)
	indexInfo.Text = string.format("Found %d/%d pets   |   Pages done %d/%d   |   Bonus +%d%% Sheets", found, total, pages, #Config.AllZones(), math.floor(pages * Config.IndexBonus * 100 + 0.5))
	for name, slot in indexSlots do
		local got = index[name] == true
		-- pets you haven't found are black shadows
		slot.View.ImageColor3 = got and C.White or Color3.new(0, 0, 0)
		slot.View.ImageTransparency = got and 0 or 0.35
		slot.Name.Text = got and name or "???"
		slot.Name.TextColor3 = got and Config.Rarities[slot.Pet.Rarity] or C.Grey
	end
	for egg, page in indexPages do
		local n, all = 0, 0
		for _, pet in Config.PetsIn(egg) do
			all += 1
			if index[pet.Name] then
				n += 1
			end
		end
		page.Count.Text = n == all and ("COMPLETE! +" .. math.floor(Config.IndexBonus * 100) .. "%") or (n .. "/" .. all)
		page.Count.TextColor3 = n == all and Color3.fromRGB(30, 150, 60) or C.Ink
	end
end

-- ===== Rebirth =====
local rebirthPanel = makePanel("Rebirth", "REBIRTH", C.Red)
rebirthPanel.Size = UDim2.fromOffset(500, 470)
local rebirthCount = UI.Label({ Name = "Count", Position = UDim2.fromOffset(20, 70), Size = UDim2.new(1, -40, 0, 44), Text = "", TextColor3 = C.Red, ZIndex = 26, Parent = rebirthPanel })
UI.TextStroke(rebirthCount, 2)
local rebirthNow = UI.Label({ Name = "Now", Position = UDim2.fromOffset(20, 120), Size = UDim2.new(1, -40, 0, 30), Text = "", ZIndex = 26, Parent = rebirthPanel })
local rebirthNext = UI.Label({ Name = "Next", Position = UDim2.fromOffset(20, 154), Size = UDim2.new(1, -40, 0, 30), Text = "", TextColor3 = Color3.fromRGB(30, 150, 60), ZIndex = 26, Parent = rebirthPanel })
UI.Label({ Name = "Warning", Position = UDim2.fromOffset(20, 194), Size = UDim2.new(1, -40, 0, 52), TextWrapped = true, Text = "Rebirthing resets your Sheets, Strength and Endurance. You KEEP your pets, eggs, paper and best distance.", TextColor3 = C.Grey, ZIndex = 26, Parent = rebirthPanel })
local barBack = UI.Make("Frame", { Name = "Bar", Position = UDim2.fromOffset(40, 262), Size = UDim2.new(1, -80, 0, 34), BackgroundColor3 = C.PanelDark, ZIndex = 26, Parent = rebirthPanel })
UI.Corner(barBack, 10)
UI.Stroke(barBack, 3)
local barFill = UI.Make("Frame", { Name = "Fill", Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.Green, ZIndex = 27, Parent = barBack })
UI.Corner(barFill, 10)
local barText = UI.Label({ Name = "Text", Size = UDim2.fromScale(1, 1), Text = "", TextColor3 = C.Ink, ZIndex = 28, Parent = barBack })
local rebirthArmed = false
local rebirthButton
rebirthButton = UI.Button({ Name = "DoRebirth", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.fromOffset(280, 70), Text = "REBIRTH", Color = C.Red, ZIndex = 27, Parent = rebirthPanel }, function()
	local data = Net.Data
	if not data or data.Sheets < (data.RebirthCost or math.huge) then
		UI.Shake(rebirthButton)
		if Menus.Toast then
			Menus.Toast("You need more Sheets to rebirth.")
		end
		return
	end
	if not rebirthArmed then
		rebirthArmed = true
		rebirthButton.Text = "Are you sure?"
		return
	end
	rebirthArmed = false
	local result = Net.Ask("Rebirth")
	if result.Ok then
		UI.Sound("Rare")
		if Menus.Toast then
			Menus.Toast("REBIRTH " .. result.Rebirths .. "! Everything earns more now.")
		end
		Menus.Close()
	elseif result.Error and Menus.Toast then
		Menus.Toast(result.Error)
	end
end)
panels.Rebirth.Focus = rebirthButton

refreshers.Rebirth = function(data)
	if not data then
		return
	end
	local r = data.Rebirths or 0
	rebirthArmed = false
	rebirthButton.Text = "REBIRTH"
	rebirthCount.Text = "Rebirths: " .. r
	rebirthNow.Text = string.format("Now: Sheets x%g   Launch power x%g", 1 + r * Config.RebirthSheets, 1 + r * Config.RebirthPower)
	rebirthNext.Text = string.format("After: Sheets x%g   Launch power x%g", 1 + (r + 1) * Config.RebirthSheets, 1 + (r + 1) * Config.RebirthPower)
	local cost = data.RebirthCost or Config.RebirthCost(r)
	barFill.Size = UDim2.fromScale(math.clamp(data.Sheets / cost, 0, 1), 1)
	barText.Text = UI.Short(data.Sheets) .. " / " .. UI.Short(cost) .. " Sheets"
	rebirthButton.BackgroundColor3 = data.Sheets >= cost and C.Red or C.Grey
end

-- (all blue like popular simulators, the icon tells them apart)
sideButton("Pets", "Pets", C.Blue, "pet")
sideButton("Eggs", "Eggs", C.Blue, "egg")
sideButton("Upgrades", "Upgrades", C.Blue, "+")
sideButton("Paper", "Paper", C.Blue, "roll")
sideButton("Index", "Index", C.Blue, "?")

-- Rebirth lives in the top right (with how many rebirths you have)
local rebirthTop, rebirthLabel = sideButton("Rebirth", "Rebirth", C.Red, "🔄")
-- how close you are to the next rebirth (like "76%")
local rebirthBadge = UI.Label({ Name = "Percent", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 1), Size = UDim2.fromOffset(34, 16), Text = "", TextColor3 = C.White, ZIndex = 5, Parent = rebirthTop })
UI.TextStroke(rebirthBadge, 2)
local function updateTop(data)
	if data then
		local ready = data.Sheets >= (data.RebirthCost or math.huge)
		rebirthLabel.Text = ready and "Rebirth!" or "Rebirth"
		rebirthBadge.Text = ready and "100%" or (math.floor(math.clamp(data.Sheets / (data.RebirthCost or 1), 0, 1) * 100) .. "%")
	end
end
local rebirthPulse = UI.Pulse(rebirthTop, Color3.fromRGB(255, 240, 120))
rebirthPulse.On = false
UI.Shine(rebirthTop)
Net.ProfileChanged.Event:Connect(function(data)
	updateTop(data)
	rebirthPulse.On = data ~= nil and data.Sheets >= (data.RebirthCost or math.huge)
end)
updateTop(Net.Data)
UI.Hideable(column, "Left")
-- the left buttons pop in one after another when you join
task.delay(0.3, function()
	local list = {}
	for _, b in column:GetChildren() do
		if b:IsA("GuiButton") then
			table.insert(list, b)
		end
	end
	for _, b in tiles:GetChildren() do
		if b:IsA("GuiButton") then
			table.insert(list, b)
		end
	end
	table.sort(list, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	for i, b in list do
		task.delay(i * 0.07, UI.PopIn, b)
	end
end)

-- (Extras.luau adds more menus with these)
Menus.MakePanel = makePanel
Menus.SideButton = sideButton
Menus.Refreshers = refreshers
Menus.Panels = panels

Net.ProfileChanged.Event:Connect(function(data)
	for name, refresh in refreshers do
		if panels[name].Frame.Visible then
			refresh(data)
		end
	end
end)

return Menus
