-- The WORLDS menu (under the Rebirth button): see every world, what it unlocks at, and travel there.
-- Also changes the sky/lighting to match the world you're in.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local UI = require(script.Parent.UI)
local Net = require(script.Parent.Net)
local Menus = require(script.Parent.Menus)

local C = UI.Colors
local Worlds = {}

-- How each world looks (time of day, fog, ambient light)
local LOOKS = {
	-- (bright cartoon look like popular simulators: white outdoor light, extra saturation, soft haze)
	Park = { ClockTime = 13.5, Ambient = Color3.fromRGB(255, 255, 255), Fog = Color3.fromRGB(190, 225, 255), FogEnd = 3500, Saturation = 0.3, Brightness = 0.03, Tint = Color3.fromRGB(255, 250, 240), Haze = 0.6 },
	Mansion = { ClockTime = 17.6, Ambient = Color3.fromRGB(230, 190, 170), Fog = Color3.fromRGB(150, 90, 80), FogEnd = 2600, Saturation = 0.25, Brightness = 0.02, Tint = Color3.fromRGB(255, 235, 215), Haze = 1 },
	Sewer = { ClockTime = 19, Ambient = Color3.fromRGB(170, 220, 150), Fog = Color3.fromRGB(70, 100, 55), FogEnd = 1800, Saturation = 0.25, Brightness = 0, Tint = Color3.fromRGB(230, 255, 220), Haze = 1.5 },
	Space = { ClockTime = 0, Ambient = Color3.fromRGB(190, 180, 240), Fog = Color3.fromRGB(10, 5, 30), FogEnd = 4000, Saturation = 0.3, Brightness = 0.04, Tint = Color3.fromRGB(235, 230, 255), Haze = 0 },
}

local function difficultyText(world)
	if world.Difficulty <= 1 then
		return "Normal rolls"
	end
	return "Rolls are " .. world.Difficulty .. "x harder"
end

-- ===== The panel =====
local panel = Menus.MakePanel("Worlds", "WORLDS", C.Blue)
panel.Size = UDim2.fromOffset(600, 500)
UI.Label({ Name = "Info", Position = UDim2.fromOffset(20, 64), Size = UDim2.new(1, -40, 0, 28), Text = "Rebirth to unlock new worlds with new eggs, pets and way more Sheets!", TextColor3 = C.Grey, TextWrapped = true, ZIndex = 26, Parent = panel })
local list = UI.Make("ScrollingFrame", {
	Name = "WorldList",
	Position = UDim2.fromOffset(20, 98),
	Size = UDim2.new(1, -40, 1, -114),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 8,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ZIndex = 26,
	Parent = panel,
})
UI.Make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })

local cards = {}
for w, world in Config.Worlds do
	local color = world.Zones[1].Color
	local card = UI.Make("Frame", { Name = "WorldCard" .. w, LayoutOrder = w, Size = UDim2.new(1, -12, 0, 112), BackgroundColor3 = color:Lerp(C.White, 0.7), ZIndex = 27, Parent = list })
	UI.Corner(card, 14)
	UI.Stroke(card, 3)
	local title = UI.Label({ Name = "Title", Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -200, 0, 34), Text = w .. ". " .. string.upper(world.Name), TextColor3 = world.Zones[#world.Zones].Accent, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 28, Parent = card })
	UI.TextStroke(title, 2)
	local eggs = {}
	for _, zone in world.Zones do
		table.insert(eggs, zone.Egg)
	end
	UI.Label({ Name = "Eggs", Position = UDim2.fromOffset(14, 42), Size = UDim2.new(1, -200, 0, 22), Text = table.concat(eggs, ", "), TextColor3 = C.Ink, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 28, Parent = card })
	UI.Label({ Name = "Bonus", Position = UDim2.fromOffset(14, 66), Size = UDim2.new(1, -200, 0, 20), Text = "x" .. world.Sheets .. " Sheets  |  " .. difficultyText(world), TextColor3 = Color3.fromRGB(30, 150, 60), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 28, Parent = card })
	local best = UI.Label({ Name = "Best", Position = UDim2.fromOffset(14, 88), Size = UDim2.new(1, -200, 0, 20), Text = "", TextColor3 = C.Grey, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 28, Parent = card })
	local button
	button = UI.Button({ Name = "Travel", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(170, 64), Text = "TRAVEL", Color = C.Green, ZIndex = 29, Parent = card }, function()
		local data = Net.Data
		if data and (data.Rebirths or 0) < world.Rebirths then
			UI.Shake(button)
			if Menus.Toast then
				Menus.Toast(string.format("%s unlocks at %d rebirths!", world.Name, world.Rebirths))
			end
			return
		end
		if data and data.World == w then
			Menus.Close()
			return
		end
		local result = Net.Ask("Travel", w)
		if result.Ok then
			UI.Sound("Zone", 0.8)
			Menus.Close()
			if Menus.Toast then
				Menus.Toast("Welcome to " .. world.Name .. "!")
			end
		elseif result.Error and Menus.Toast then
			Menus.Toast(result.Error)
		end
	end)
	cards[w] = { Button = button, Best = best }
end

Menus.Refreshers.Worlds = function(data)
	local rebirths = data and data.Rebirths or 0
	local here = data and data.World or 1
	for w, card in cards do
		local world = Config.Worlds[w]
		local best = w == 1 and (data and data.Best or 0) or (data and data.Bests and data.Bests[tostring(w)] or 0)
		if rebirths < world.Rebirths then
			card.Button.Text = "LOCKED\n" .. world.Rebirths .. " rebirths"
			card.Button.BackgroundColor3 = C.Grey
			card.Best.Text = "Rebirths: " .. rebirths .. "/" .. world.Rebirths
		else
			card.Button.Text = here == w and "YOU ARE HERE" or "TRAVEL"
			card.Button.BackgroundColor3 = here == w and C.Blue or C.Green
			card.Best.Text = "Your best here: " .. UI.Studs(best) .. " studs"
		end
	end
	Menus.Panels.Worlds.Focus = cards[math.min(#cards, data and data.MaxWorld or 1)].Button
end

-- ===== The button (under Rebirth, top right) =====
local worldsButton, worldsLabel = UI.IconButton({
	Name = "WorldsButton",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -16, 0, 80),
	Size = UDim2.fromOffset(190, 50),
	Color = C.Blue,
	Parent = UI.Root,
}, "🌍", "Worlds", function()
	Menus.Open("Worlds")
end)

UI.Hideable(worldsButton, "Right")
UI.Shine(worldsButton)

-- ===== Sky + lighting per world =====
local shownWorld = nil
local function apply(data)
	if not data then
		return
	end
	local w = data.World or 1
	local unlockedText = (data.MaxWorld or 1) > 1 and "Worlds (" .. (data.MaxWorld or 1) .. ")" or "Worlds"
	worldsLabel.Text = unlockedText
	if w == shownWorld then
		return
	end
	shownWorld = w
	local world = Config.Worlds[w] or Config.Worlds[1]
	local look = LOOKS[world.Theme] or LOOKS.Park
	pcall(function()
		Lighting.ClockTime = look.ClockTime
		Lighting.OutdoorAmbient = look.Ambient
		Lighting.Ambient = look.Ambient:Lerp(Color3.new(0, 0, 0), 0.5)
		Lighting.Brightness = 2.5
		Lighting.GlobalShadows = true
		Lighting.ShadowSoftness = 0.6
		Lighting.FogColor = look.Fog
		Lighting.FogEnd = look.FogEnd
		local cc = Lighting:FindFirstChild("TPColor") or Instance.new("ColorCorrectionEffect")
		cc.Name = "TPColor"
		cc.Saturation = look.Saturation
		cc.Brightness = look.Brightness
		cc.Contrast = 0.05
		cc.TintColor = look.Tint
		cc.Parent = Lighting
		local bloom = Lighting:FindFirstChild("TPBloom") or Instance.new("BloomEffect")
		bloom.Name = "TPBloom"
		bloom.Intensity = 0.4
		bloom.Size = 24
		bloom.Threshold = 0.95
		bloom.Parent = Lighting
		local air = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
		air.Density = 0.25
		air.Haze = look.Haze
		air.Color = look.Fog
		air.Decay = look.Fog
		air.Glare = 0
		air.Parent = Lighting
	end)
end
Net.ProfileChanged.Event:Connect(apply)
apply(Net.Data)

Worlds.Apply = apply
return Worlds
