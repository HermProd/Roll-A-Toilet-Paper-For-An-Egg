-- The egg hatching show: the egg wobbles, cracks open with a flash, and your new pet pops out.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local UI = require(script.Parent.UI)
local Net = require(script.Parent.Net)
local PetModels = require(script.Parent.PetModels)

local C = UI.Colors
local Hatch = {}
Hatch.Toast = nil -- set by Main
Hatch.OnDone = nil -- set by Main

local overlay = UI.Make("Frame", {
	Name = "Hatching",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(20, 15, 35),
	BackgroundTransparency = 0.35,
	Visible = false,
	ZIndex = 80,
	Parent = UI.Root,
})
local flash = UI.Make("Frame", {
	Name = "Flash",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = C.White,
	BackgroundTransparency = 1,
	ZIndex = 95,
	Parent = overlay,
})
local row = UI.Make("Frame", {
	Name = "Row",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.46),
	Size = UDim2.fromOffset(780, 340),
	BackgroundTransparency = 1,
	ZIndex = 81,
	Parent = overlay,
})
UI.Make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 20),
	Parent = row,
})
local okButton = UI.Button({
	Name = "Awesome",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -60),
	Size = UDim2.fromOffset(240, 60),
	Text = "Awesome!",
	Color = C.Green,
	Visible = false,
	ZIndex = 90,
	Parent = overlay,
}, function()
	Hatch.Close()
end)

local busy = false

function Hatch.Close()
	overlay.Visible = false
	okButton.Visible = false
	UI.Deselect()
	for _, child in row:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	busy = false
	if Hatch.OnDone then
		Hatch.OnDone()
	end
end

local function eggFrame(color)
	local holder = UI.Make("Frame", { Name = "Slot", Size = UDim2.fromOffset(230, 330), BackgroundTransparency = 1, ZIndex = 82, Parent = row })
	local egg = UI.Make("Frame", {
		Name = "Egg",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromOffset(150, 195),
		BackgroundColor3 = color,
		ZIndex = 83,
		Parent = holder,
	})
	UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = egg })
	UI.Stroke(egg, 5)
	local shine = UI.Make("Frame", { Position = UDim2.fromScale(0.22, 0.15), Size = UDim2.fromScale(0.22, 0.2), BackgroundColor3 = C.White, BackgroundTransparency = 0.35, ZIndex = 84, Parent = egg })
	UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = shine })
	return holder, egg
end

local function reveal(holder, egg, info)
	local petName = info.Name
	local pet = Config.Pet(petName)
	egg:Destroy()
	local rarityColor = Config.Rarities[pet.Rarity] or C.Grey
	local card = UI.Make("Frame", {
		Name = "Card",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = rarityColor:Lerp(C.White, 0.75),
		ZIndex = 83,
		Parent = holder,
	})
	UI.Corner(card, 18)
	UI.Stroke(card, 5, rarityColor)
	local view = UI.Make("ViewportFrame", {
		Name = "View",
		Position = UDim2.fromOffset(15, 10),
		Size = UDim2.new(1, -30, 0, 190),
		BackgroundTransparency = 1,
		ZIndex = 84,
		Parent = card,
	})
	PetModels.Show(view, petName, info.Gold)
	local nameLabel = UI.Label({ Name = "PetName", Position = UDim2.fromOffset(10, 200), Size = UDim2.new(1, -20, 0, 40), Text = (info.Gold and "Golden " or "") .. petName, TextColor3 = C.White, ZIndex = 85, Parent = card })
	UI.TextStroke(nameLabel, 3)
	local rarity = UI.Label({ Name = "Rarity", Position = UDim2.fromOffset(10, 242), Size = UDim2.new(1, -20, 0, 32), Text = string.upper(pet.Rarity), TextColor3 = rarityColor, ZIndex = 85, Parent = card })
	UI.TextStroke(rarity, 2)
	UI.Label({ Name = "Boost", Position = UDim2.fromOffset(10, 280), Size = UDim2.new(1, -20, 0, 34), Text = string.format("x%.4g Sheets", Config.PetBoost(petName, info.Gold)), TextColor3 = C.Green, ZIndex = 85, Parent = card })
	if info.New then
		local new = UI.Label({ Name = "New", Position = UDim2.fromOffset(-14, -14), Size = UDim2.fromOffset(80, 34), Rotation = -14, Text = "NEW!", TextColor3 = C.Gold, ZIndex = 88, Parent = card })
		UI.TextStroke(new, 3)
	end
	UI.PopIn(card)
	-- spin the pet slowly
	task.spawn(function()
		local model = view:FindFirstChildOfClass("Model")
		local angle = 200
		while model and model.Parent and overlay.Visible do
			angle += 2
			model:PivotTo(CFrame.Angles(0, math.rad(angle), 0))
			task.wait(0.03)
		end
	end)
	return pet
end

-- Asks the server to hatch, then plays the show. count = 1 or 3.
function Hatch.Start(eggName, count)
	if busy then
		return
	end
	local result = Net.Ask("Hatch", eggName, count)
	if not result.Ok then
		if Hatch.Toast and result.Error then
			Hatch.Toast(result.Error)
		end
		return false
	end
	busy = true
	local zone = nil
	for i, z in Config.Zones do
		if z.Egg == eggName then
			zone = Config.Zones[i]
		end
	end
	overlay.Visible = true
	flash.BackgroundTransparency = 1
	local eggs = {}
	for _ in result.Pets do
		local holder, egg = eggFrame(zone and zone.Color or C.White)
		table.insert(eggs, { Holder = holder, Egg = egg })
		UI.PopIn(egg)
	end
	task.spawn(function()
		task.wait(0.35)
		-- wobble, faster each time
		for shake = 1, 3 do
			UI.Sound("Wobble", 0.9 + shake * 0.15)
			for _, e in eggs do
				UI.Tween(e.Egg, 0.12, { Rotation = 14 })
			end
			task.wait(0.14 - shake * 0.02)
			for _, e in eggs do
				UI.Tween(e.Egg, 0.12, { Rotation = -14 })
			end
			task.wait(0.14 - shake * 0.02)
			for _, e in eggs do
				UI.Tween(e.Egg, 0.1, { Rotation = 0 })
			end
			task.wait(0.35 - shake * 0.08)
		end
		-- crack!
		flash.BackgroundTransparency = 0
		UI.Tween(flash, 0.5, { BackgroundTransparency = 1 })
		UI.Sound("Hatch")
		local best = nil
		for i, e in eggs do
			local pet = reveal(e.Holder, e.Egg, result.Pets[i])
			if not best or pet.Boost > best.Boost then
				best = pet
			end
		end
		if best and (best.Rarity ~= "Common" and best.Rarity ~= "Uncommon") then
			UI.Sound("Rare")
		end
		for _, note in result.Notes or {} do
			if Hatch.Toast then
				Hatch.Toast(note)
			end
			UI.Sound("Rare")
		end
		task.wait(0.4)
		okButton.Visible = true
		UI.Select(okButton)
	end)
	return true
end

function Hatch.IsBusy()
	return busy
end

return Hatch
