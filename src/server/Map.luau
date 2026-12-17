-- Builds every world when the server starts: World 1's spawn plaza, 4 launch pads per world, each world's
-- long track with its egg zones, distance markers and giant themed stuff. Worlds sit side by side
-- (Config.WorldSpacing apart on X); you travel between them from the Worlds menu. It's built by code (not saved parts) so
-- changing Config (zone distances, track length...) moves everything to match.
--
-- Layout: you spawn on the plaza, walk onto a pad, and the roll launches from the launch line (Z = LaunchZ)
-- down the track toward +Z. Lane X positions = Config.Track.Lanes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local Map = {}

local T = Config.Track
local HALF = T.Width / 2
local START = T.LaunchZ
local FINISH = T.LaunchZ + Config.TrackLength
local MAX_PART = 2000 -- Roblox parts can't be longer than 2048 studs

local FONT = Enum.Font.FredokaOne
local WHITE = Color3.new(1, 1, 1)
local INK = Color3.fromRGB(35, 30, 55)

local root

local function part(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	for key, value in props do
		if key ~= "Parent" then
			p[key] = value
		end
	end
	p.Parent = props.Parent or root
	return p
end

-- A long part along the track (split into pieces so no piece is too long)
local function strip(name, x, y, z0, z1, width, height, props, parent)
	local z = z0
	while z < z1 - 0.01 do
		local len = math.min(MAX_PART, z1 - z)
		local p = part({
			Name = name,
			Size = Vector3.new(width, height, len),
			CFrame = CFrame.new(x, y, z + len / 2),
			Parent = parent,
		})
		for key, value in props or {} do
			p[key] = value
		end
		z += len
	end
end

-- Big text on one face of a part
local function sign(p, text, color, face, textColor)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face or Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0.2
	gui.Parent = p
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = color or WHITE
	label.BackgroundTransparency = color and 0 or 1
	label.Font = FONT
	label.TextScaled = true
	label.Text = text
	label.TextColor3 = textColor or WHITE
	label.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 4
	stroke.Color = INK
	stroke.Parent = label
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.04, 0)
	pad.PaddingRight = UDim.new(0.04, 0)
	pad.PaddingTop = UDim.new(0.08, 0)
	pad.PaddingBottom = UDim.new(0.08, 0)
	pad.Parent = label
	return label
end

local function lighter(color, amount)
	return color:Lerp(WHITE, amount)
end

-- An egg shape (a stretched ball)
function Map.Egg(cframe, size, color, parent)
	local egg = part({
		Name = "Egg",
		Size = Vector3.new(size, size * 1.3, size),
		CFrame = cframe,
		Color = color,
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		Parent = parent,
	})
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = egg
	return egg
end

-- A toilet paper roll lying on its side, rolling direction +Z (the roll's axis is X)
function Map.Roll(cframe, radius, parent)
	local model = Instance.new("Model")
	model.Name = "ToiletPaper"
	local w = Config.RollWidth
	local rot = CFrame.Angles(0, 0, 0) -- cylinder parts already point along X
	part({ Name = "Paper", Shape = Enum.PartType.Cylinder, Size = Vector3.new(w, radius * 2, radius * 2), CFrame = cframe * rot, Color = Color3.fromRGB(250, 250, 248), Material = Enum.Material.Fabric, CanCollide = false, Parent = model })
	part({ Name = "Tube", Shape = Enum.PartType.Cylinder, Size = Vector3.new(w + 0.1, Config.TubeRadius * 2, Config.TubeRadius * 2), CFrame = cframe * rot, Color = Color3.fromRGB(185, 140, 90), Material = Enum.Material.Cardboard, CanCollide = false, Parent = model })
	part({ Name = "Hole", Shape = Enum.PartType.Cylinder, Size = Vector3.new(w + 0.14, Config.TubeRadius * 1.5, Config.TubeRadius * 1.5), CFrame = cframe * rot, Color = Color3.fromRGB(45, 35, 30), CanCollide = false, Parent = model })
	model.PrimaryPart = model.Paper
	model.Parent = parent or root
	return model
end

-- ===== Giant bathroom decorations =====
local function toilet(x, z, facing, parent)
	local base = CFrame.new(x, T.FloorY, z) * CFrame.Angles(0, facing, 0)
	local white = Color3.fromRGB(245, 248, 252)
	local m = Instance.new("Model")
	m.Name = "GiantToilet"
	part({ Name = "Base", Size = Vector3.new(10, 8, 12), CFrame = base * CFrame.new(0, 4, 0), Color = white, Parent = m })
	part({ Name = "Bowl", Shape = Enum.PartType.Cylinder, Size = Vector3.new(5, 18, 18), CFrame = base * CFrame.new(0, 10, -2) * CFrame.Angles(0, 0, math.pi / 2), Color = white, Parent = m })
	part({ Name = "Water", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 14, 14), CFrame = base * CFrame.new(0, 12.4, -2) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(90, 190, 255), Material = Enum.Material.Glass, Transparency = 0.2, Parent = m })
	part({ Name = "Seat", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1, 19, 19), CFrame = base * CFrame.new(0, 12.9, -2) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(200, 225, 255), Transparency = 0, Parent = m })
	part({ Name = "Tank", Size = Vector3.new(16, 16, 6), CFrame = base * CFrame.new(0, 20, 9), Color = white, Parent = m })
	part({ Name = "Lid", Size = Vector3.new(17, 1.2, 7), CFrame = base * CFrame.new(0, 28.6, 9), Color = Color3.fromRGB(200, 225, 255), Parent = m })
	part({ Name = "Handle", Size = Vector3.new(3, 1, 1), CFrame = base * CFrame.new(-6, 24, 5.6), Color = Color3.fromRGB(190, 195, 205), Material = Enum.Material.Metal, Parent = m })
	-- the hole in the seat
	part({ Name = "SeatHole", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.1, 12, 12), CFrame = base * CFrame.new(0, 12.95, -2) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(90, 190, 255), Material = Enum.Material.Glass, Transparency = 0.2, Parent = m })
	m.Parent = parent
end

local function duck(x, z, size, facing, parent)
	local base = CFrame.new(x, T.FloorY, z) * CFrame.Angles(0, facing, 0)
	local yellow = Color3.fromRGB(255, 215, 40)
	local m = Instance.new("Model")
	m.Name = "RubberDuck"
	part({ Name = "Body", Shape = Enum.PartType.Ball, Size = Vector3.one * size, CFrame = base * CFrame.new(0, size * 0.45, 0), Color = yellow, Parent = m })
	part({ Name = "Head", Shape = Enum.PartType.Ball, Size = Vector3.one * size * 0.6, CFrame = base * CFrame.new(0, size * 0.95, -size * 0.25), Color = yellow, Parent = m })
	part({ Name = "Beak", Size = Vector3.new(size * 0.3, size * 0.1, size * 0.25), CFrame = base * CFrame.new(0, size * 0.92, -size * 0.6), Color = Color3.fromRGB(255, 130, 30), Parent = m })
	for _, side in { -1, 1 } do
		part({ Name = "Eye", Shape = Enum.PartType.Ball, Size = Vector3.one * size * 0.1, CFrame = base * CFrame.new(side * size * 0.15, size * 1.05, -size * 0.52), Color = INK, Parent = m })
	end
	m.Parent = parent
end

local function soap(x, z, color, parent)
	part({ Name = "Soap", Size = Vector3.new(12, 4, 7), CFrame = CFrame.new(x, T.FloorY + 2, z) * CFrame.Angles(0, math.rad(20), 0), Color = color, Material = Enum.Material.SmoothPlastic, Parent = parent })
	for i = 1, 4 do
		part({ Name = "Bubble", Shape = Enum.PartType.Ball, Size = Vector3.one * (1.2 + i * 0.5), CFrame = CFrame.new(x + i * 1.5 - 3, T.FloorY + 5 + i * 1.6, z + (i % 2) * 2), Color = Color3.fromRGB(220, 240, 255), Material = Enum.Material.Glass, Transparency = 0.45, CanCollide = false, Parent = parent })
	end
end

local function standingRoll(x, z, parent) -- a giant spare roll standing up
	part({ Name = "SpareRoll", Shape = Enum.PartType.Cylinder, Size = Vector3.new(14, 16, 16), CFrame = CFrame.new(x, T.FloorY + 7, z) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(250, 250, 248), Material = Enum.Material.Fabric, Parent = parent })
	part({ Name = "SpareTube", Shape = Enum.PartType.Cylinder, Size = Vector3.new(14.2, 5, 5), CFrame = CFrame.new(x, T.FloorY + 7, z) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(185, 140, 90), Material = Enum.Material.Cardboard, Parent = parent })
end

-- ===== Themed decorations for the other worlds =====
local function chandelier(x, z, parent) -- Mansion: a hanging crystal chandelier
	local gold = Color3.fromRGB(255, 205, 70)
	part({ Name = "Chain", Size = Vector3.new(0.6, 20, 0.6), CFrame = CFrame.new(x, T.FloorY + 50, z), Color = gold, Material = Enum.Material.Metal, CanCollide = false, Parent = parent })
	part({ Name = "Ring", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.5, 14, 14), CFrame = CFrame.new(x, T.FloorY + 39, z) * CFrame.Angles(0, 0, math.pi / 2), Color = gold, Material = Enum.Material.Metal, CanCollide = false, Parent = parent })
	for k = 0, 5 do
		local a = k * math.pi / 3
		part({ Name = "Crystal", Shape = Enum.PartType.Ball, Size = Vector3.one * 2.2, CFrame = CFrame.new(x + math.cos(a) * 6, T.FloorY + 36.5, z + math.sin(a) * 6), Color = Color3.fromRGB(210, 240, 255), Material = Enum.Material.Glass, Transparency = 0.25, CanCollide = false, Parent = parent })
		local flame = part({ Name = "Candle", Size = Vector3.new(0.8, 2, 0.8), CFrame = CFrame.new(x + math.cos(a) * 6, T.FloorY + 41, z + math.sin(a) * 6), Color = Color3.fromRGB(255, 220, 120), Material = Enum.Material.Neon, CanCollide = false, Parent = parent })
		if k == 0 then
			local light = Instance.new("PointLight")
			light.Range = 30
			light.Brightness = 1.5
			light.Color = Color3.fromRGB(255, 220, 160)
			light.Parent = flame
		end
	end
end

local function goldToilet(x, z, facing, parent) -- Mansion: a golden throne
	local m = Instance.new("Folder")
	toilet(x, z, facing, m)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") and p.Name ~= "Water" and p.Name ~= "SeatHole" then
			p.Color = Color3.fromRGB(255, 205, 60)
			p.Material = Enum.Material.Metal
		end
	end
	m.Parent = parent
end

local function painting(x, z, side, color, parent) -- Mansion: a framed painting on the wall
	local frame = part({ Name = "Frame", Size = Vector3.new(1, 18, 26), CFrame = CFrame.new(x, T.FloorY + 26, z), Color = Color3.fromRGB(255, 200, 60), Material = Enum.Material.Metal, Parent = parent })
	part({ Name = "Canvas", Size = Vector3.new(1.2, 14, 22), CFrame = frame.CFrame * CFrame.new(-side * 0.1, 0, 0), Color = color, Parent = parent })
	-- a little duck portrait
	part({ Name = "Portrait", Shape = Enum.PartType.Ball, Size = Vector3.one * 7, CFrame = frame.CFrame * CFrame.new(-side * 0.9, -1, 0), Color = Color3.fromRGB(255, 215, 40), Parent = parent })
end

local function pillar(x, z, color, parent) -- Mansion: a marble column
	part({ Name = "Column", Shape = Enum.PartType.Cylinder, Size = Vector3.new(44, 7, 7), CFrame = CFrame.new(x, T.FloorY + 22, z) * CFrame.Angles(0, 0, math.pi / 2), Color = color, Material = Enum.Material.Marble, Parent = parent })
	part({ Name = "ColumnBase", Size = Vector3.new(10, 3, 10), CFrame = CFrame.new(x, T.FloorY + 1.5, z), Color = color, Material = Enum.Material.Marble, Parent = parent })
	part({ Name = "ColumnTop", Size = Vector3.new(10, 3, 10), CFrame = CFrame.new(x, T.FloorY + 44, z), Color = color, Material = Enum.Material.Marble, Parent = parent })
end

local function pipe(x, z, parent) -- Sewer: a giant pipe pouring slime
	local metal = Color3.fromRGB(95, 105, 95)
	part({ Name = "Pipe", Shape = Enum.PartType.Cylinder, Size = Vector3.new(30, 12, 12), CFrame = CFrame.new(x, T.FloorY + 22, z), Color = metal, Material = Enum.Material.CorrodedMetal, Parent = parent })
	part({ Name = "PipeRim", Shape = Enum.PartType.Cylinder, Size = Vector3.new(2, 14, 14), CFrame = CFrame.new(x - math.sign(x - Map._ox) * 15, T.FloorY + 22, z), Color = Color3.fromRGB(70, 75, 70), Material = Enum.Material.CorrodedMetal, Parent = parent })
	part({ Name = "SlimeFall", Size = Vector3.new(6, 22, 6), CFrame = CFrame.new(x - math.sign(x - Map._ox) * 15, T.FloorY + 11, z), Color = Color3.fromRGB(120, 255, 80), Material = Enum.Material.Neon, Transparency = 0.3, CanCollide = false, Parent = parent })
	part({ Name = "Puddle", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 22, 22), CFrame = CFrame.new(x - math.sign(x - Map._ox) * 15, T.FloorY + 0.2, z) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(110, 230, 70), Material = Enum.Material.Neon, Transparency = 0.2, CanCollide = false, Parent = parent })
end

local function barrel(x, z, parent) -- Sewer: a toxic barrel
	part({ Name = "Barrel", Shape = Enum.PartType.Cylinder, Size = Vector3.new(12, 8, 8), CFrame = CFrame.new(x, T.FloorY + 6, z) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(240, 200, 40), Material = Enum.Material.Metal, Parent = parent })
	part({ Name = "Goo", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, 7, 7), CFrame = CFrame.new(x, T.FloorY + 12.1, z) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(140, 255, 60), Material = Enum.Material.Neon, CanCollide = false, Parent = parent })
end

local function grate(x, z, parent) -- Sewer: a rusty floor grate with green glow
	for k = -2, 2 do
		part({ Name = "GrateBar", Size = Vector3.new(1, 0.4, 14), CFrame = CFrame.new(x + k * 2.6, T.FloorY + 0.1, z), Color = Color3.fromRGB(60, 55, 50), Material = Enum.Material.CorrodedMetal, CanCollide = false, Parent = parent })
	end
	part({ Name = "Glow", Size = Vector3.new(13, 0.1, 14), CFrame = CFrame.new(x, T.FloorY + 0.02, z), Color = Color3.fromRGB(90, 220, 60), Material = Enum.Material.Neon, CanCollide = false, Parent = parent })
end

local function planet(x, y, z, size, color, ring, parent) -- Space: a floating planet
	part({ Name = "Planet", Shape = Enum.PartType.Ball, Size = Vector3.one * size, CFrame = CFrame.new(x, y, z), Color = color, Material = Enum.Material.SmoothPlastic, CanCollide = false, Parent = parent })
	if ring then
		part({ Name = "PlanetRing", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.5, size * 1.8, size * 1.8), CFrame = CFrame.new(x, y, z) * CFrame.Angles(0.3, 0, math.pi / 2 + 0.3), Color = lighter(color, 0.4), Material = Enum.Material.Neon, Transparency = 0.35, CanCollide = false, Parent = parent })
	end
end

local function rocket(x, z, parent) -- Space: a toilet-paper rocket
	local white = Color3.fromRGB(250, 250, 248)
	part({ Name = "RocketBody", Shape = Enum.PartType.Cylinder, Size = Vector3.new(26, 9, 9), CFrame = CFrame.new(x, T.FloorY + 15, z) * CFrame.Angles(0, 0, math.pi / 2), Color = white, Material = Enum.Material.Fabric, Parent = parent })
	part({ Name = "RocketNose", Shape = Enum.PartType.Ball, Size = Vector3.one * 9, CFrame = CFrame.new(x, T.FloorY + 28, z), Color = Color3.fromRGB(255, 90, 70), Parent = parent })
	for k = 0, 2 do
		local a = k * math.pi * 2 / 3
		part({ Name = "Fin", Size = Vector3.new(1, 7, 5), CFrame = CFrame.new(x + math.cos(a) * 5, T.FloorY + 4, z + math.sin(a) * 5) * CFrame.Angles(0, -a, 0), Color = Color3.fromRGB(255, 90, 70), Parent = parent })
	end
	part({ Name = "Flame", Shape = Enum.PartType.Ball, Size = Vector3.new(6, 5, 6), CFrame = CFrame.new(x, T.FloorY + 1.5, z), Color = Color3.fromRGB(255, 170, 40), Material = Enum.Material.Neon, CanCollide = false, Parent = parent })
end

local function stars(ox, z0, z1, parent) -- Space: glowing stars in the sky
	local rng = Random.new(42)
	for _ = 1, 70 do
		local x = ox + rng:NextNumber(-260, 260)
		local z = rng:NextNumber(z0, z1)
		local y = T.FloorY + rng:NextNumber(70, 200)
		part({ Name = "Star", Shape = Enum.PartType.Ball, Size = Vector3.one * rng:NextNumber(1, 3), CFrame = CFrame.new(x, y, z), Color = Color3.fromRGB(255, 250, 220), Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, Parent = parent })
	end
end

-- One giant thing beside the track at (x, z), picked by world theme and a counter
local function themeDecor(theme, n, x, z, side, ox, parent)
	local kind = n % 4
	if theme == "Mansion" then
		if kind == 1 then
			goldToilet(x, z, side > 0 and -math.pi / 2 or math.pi / 2, parent)
		elseif kind == 2 then
			pillar(x, z, Color3.fromRGB(240, 235, 230), parent)
		elseif kind == 3 then
			painting(ox + side * (HALF + 81.4), z, side, n % 8 == 3 and Color3.fromRGB(60, 90, 160) or Color3.fromRGB(150, 40, 60), parent)
			duck(x, z, 9, side > 0 and math.rad(-70) or math.rad(70), parent)
		else
			pillar(x, z, Color3.fromRGB(240, 235, 230), parent)
		end
		chandelier(ox, z, parent)
	elseif theme == "Sewer" then
		if kind == 1 or kind == 3 then
			pipe(ox + side * (HALF + 68), z, parent)
		elseif kind == 2 then
			barrel(x, z, parent)
			barrel(x + side * 10, z + 8, parent)
		else
			grate(x, z, parent)
			duck(x, z + 14, 8, side > 0 and math.rad(-70) or math.rad(70), parent)
		end
	elseif theme == "Space" then
		if kind == 1 then
			rocket(x, z, parent)
		elseif kind == 2 then
			planet(x + side * 20, T.FloorY + 55, z, 30, n % 8 == 2 and Color3.fromRGB(255, 160, 90) or Color3.fromRGB(110, 170, 255), true, parent)
		elseif kind == 3 then
			toilet(x, z, side > 0 and -math.pi / 2 or math.pi / 2, parent)
		else
			planet(x + side * 30, T.FloorY + 80, z, 20, Color3.fromRGB(190, 120, 255), false, parent)
		end
	else
		if kind == 1 then
			toilet(x, z, side > 0 and -math.pi / 2 or math.pi / 2, parent)
		elseif kind == 2 then
			duck(x, z, 10 + (n % 3) * 3, side > 0 and math.rad(-70) or math.rad(70), parent)
		elseif kind == 3 then
			standingRoll(x, z, parent)
		else
			soap(x, z, n % 8 == 0 and Color3.fromRGB(150, 230, 190) or Color3.fromRGB(255, 170, 210), parent)
		end
	end
end

-- ===== Cartoon park pieces (grass, fences, trees, cliffs, waterfalls) =====
local GRASS1 = Color3.fromRGB(110, 205, 75)
local GRASS2 = Color3.fromRGB(85, 180, 60)
local WOOD = Color3.fromRGB(150, 100, 60)
local WOOD_DARK = Color3.fromRGB(115, 75, 45)
local STONE = Color3.fromRGB(150, 150, 165)
local STONE_DARK = Color3.fromRGB(115, 115, 130)

-- Checkered grass: a dark base with light squares on top
local function checker(cx, z0, z1, width, square, light, dark, parent)
	strip("Grass", cx, T.FloorY - 0.5, z0, z1, width, 1, { Color = dark, Material = Enum.Material.SmoothPlastic }, parent)
	local cols = math.floor(width / square + 0.5)
	local row = 0
	local z = z0
	while z < z1 - 0.01 do
		local len = math.min(square, z1 - z)
		for c = 0, cols - 1 do
			if (c + row) % 2 == 0 then
				part({ Name = "GrassTile", Size = Vector3.new(width / cols, 0.06, len), CFrame = CFrame.new(cx - width / 2 + (c + 0.5) * width / cols, T.FloorY + 0.02, z + len / 2), Color = light, CanCollide = false, CanQuery = false, Parent = parent })
			end
		end
		row += 1
		z += len
	end
end

-- A wooden fence along Z (posts + two rails)
local function fence(x, z0, z1, color, parent)
	color = color or WOOD
	for _, h in { 1.6, 3.2 } do
		strip("FenceRail", x, T.FloorY + h, z0, z1, 0.5, 0.6, { Color = color }, parent)
	end
	local z = z0
	while z <= z1 do
		part({ Name = "FencePost", Size = Vector3.new(1.2, 4.4, 1.2), CFrame = CFrame.new(x, T.FloorY + 2.2, z), Color = WOOD_DARK:Lerp(color, 0.4), Parent = parent })
		z += 10
	end
end

-- A blocky cartoon tree
local function tree(x, z, size, parent)
	part({ Name = "Trunk", Size = Vector3.new(2.4, 8, 2.4) * size, CFrame = CFrame.new(x, T.FloorY + 4 * size, z), Color = WOOD, Parent = parent })
	part({ Name = "Leaves", Size = Vector3.new(11, 7, 11) * size, CFrame = CFrame.new(x, T.FloorY + 10.5 * size, z) * CFrame.Angles(0, math.rad(15), 0), Color = GRASS2, Parent = parent })
	part({ Name = "Leaves", Size = Vector3.new(7, 5, 7) * size, CFrame = CFrame.new(x + 0.5, T.FloorY + 15.5 * size, z - 0.5) * CFrame.Angles(0, math.rad(40), 0), Color = GRASS1, Parent = parent })
end

-- A blocky stone cliff with grass on top (also keeps players in)
local function cliff(x, z, width, length, height, parent, grassColor)
	part({ Name = "Cliff", Size = Vector3.new(width, height, length), CFrame = CFrame.new(x, T.FloorY + height / 2 - 1, z), Color = STONE, Material = Enum.Material.Slate, Parent = parent })
	part({ Name = "CliffTop", Size = Vector3.new(width + 1, 2, length + 1), CFrame = CFrame.new(x, T.FloorY + height, z), Color = grassColor or GRASS1, Parent = parent })
	part({ Name = "CliffBlock", Size = Vector3.new(width * 0.5, height * 0.35, length * 0.45), CFrame = CFrame.new(x - width * 0.3, T.FloorY + height * 0.2, z + length * 0.2), Color = STONE_DARK, Material = Enum.Material.Slate, Parent = parent })
end

-- A waterfall pouring down a cliff face (side = which way the face points on X, or nil for +Z)
local function waterfall(x, z, height, side, parent)
	local size = side and Vector3.new(1, height, 10) or Vector3.new(10, height, 1)
	part({ Name = "Waterfall", Size = size, CFrame = CFrame.new(x, T.FloorY + height / 2, z), Color = Color3.fromRGB(80, 190, 255), Material = Enum.Material.Glass, Transparency = 0.15, CanCollide = false, Parent = parent })
	part({ Name = "Splash", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 14, 14), CFrame = CFrame.new(x + (side or 0) * 4, T.FloorY + 0.15, z + (side and 0 or 4)) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(190, 235, 255), Material = Enum.Material.Neon, Transparency = 0.3, CanCollide = false, Parent = parent })
end

-- A windmill (decoration)
local function windmill(x, y, z, parent)
	part({ Name = "MillTower", Size = Vector3.new(10, 22, 10), CFrame = CFrame.new(x, y + 11, z), Color = Color3.fromRGB(235, 220, 195), Parent = parent })
	part({ Name = "MillRoof", Size = Vector3.new(12, 6, 12), CFrame = CFrame.new(x, y + 25, z) * CFrame.Angles(0, math.rad(45), 0), Color = Color3.fromRGB(200, 80, 70), Parent = parent })
	for k = 0, 3 do
		part({ Name = "MillBlade", Size = Vector3.new(2.5, 16, 0.4), CFrame = CFrame.new(x, y + 20, z + 5.5) * CFrame.Angles(0, 0, math.rad(20 + k * 90)) * CFrame.new(0, 8.5, 0), Color = WOOD, Parent = parent })
	end
end

-- A wooden notice board standing on posts, with lines of text (emoji work too)
local function noticeBoard(cframe, lines, parent)
	local board = part({ Name = "NoticeBoard", Size = Vector3.new(16, 14, 1), CFrame = cframe * CFrame.new(0, 11, 0), Color = WOOD, Parent = parent })
	for _, sx in { -6.5, 6.5 } do
		part({ Name = "BoardPost", Size = Vector3.new(1.4, 18, 1.4), CFrame = cframe * CFrame.new(sx, 9, 0.6), Color = WOOD_DARK, Parent = parent })
	end
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	gui.Parent = board
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 6)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Parent = gui
	for i, line in lines do
		local label = Instance.new("TextLabel")
		label.LayoutOrder = i
		label.Size = UDim2.new(0.92, 0, 1 / #lines, -10)
		label.BackgroundTransparency = 1
		label.Font = FONT
		label.TextScaled = true
		label.Text = line[1]
		label.TextColor3 = line[2] or WHITE
		label.Parent = gui
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 3
		stroke.Color = Color3.fromRGB(60, 35, 20)
		stroke.Parent = label
	end
	return board
end

-- A stone gate (two blocky pillars + a wooden beam with text), used for zone lines and the title arch
local function stoneGate(cx, z, text, beamColor, textColor, parent)
	for _, side in { -1, 1 } do
		local x = cx + side * (HALF + 4)
		part({ Name = "GatePillar", Size = Vector3.new(6, 26, 6), CFrame = CFrame.new(x, T.FloorY + 13, z), Color = STONE, Material = Enum.Material.Slate, Parent = parent })
		for k = 0, 2 do
			part({ Name = "GateBlock", Size = Vector3.new(6.4, 2, 6.4), CFrame = CFrame.new(x, T.FloorY + 5 + k * 8, z), Color = STONE_DARK, Material = Enum.Material.Slate, Parent = parent })
		end
		part({ Name = "GateCap", Size = Vector3.new(7.5, 2, 7.5), CFrame = CFrame.new(x, T.FloorY + 27, z), Color = GRASS1, Parent = parent })
	end
	local beam = part({ Name = "GateBeam", Size = Vector3.new(T.Width + 12, 7, 2), CFrame = CFrame.new(cx, T.FloorY + 24, z), Color = beamColor or WOOD, Parent = parent })
	if text then
		sign(beam, text, nil, Enum.NormalId.Front, textColor)
		sign(beam, text, nil, Enum.NormalId.Back, textColor)
	end
	return beam
end

-- A crown (on top of gates)
local function crown(x, y, z, parent)
	local gold = Color3.fromRGB(255, 205, 50)
	part({ Name = "CrownBase", Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 8, 8), CFrame = CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.pi / 2), Color = gold, Material = Enum.Material.Metal, Parent = parent })
	for k = 0, 4 do
		local a = k * math.pi * 2 / 5
		part({ Name = "CrownPoint", Size = Vector3.new(1.6, 3.5, 1.6), CFrame = CFrame.new(x + math.cos(a) * 3.4, y + 2.8, z + math.sin(a) * 3.4) * CFrame.Angles(0, -a, math.rad(10)), Color = gold, Material = Enum.Material.Metal, Parent = parent })
		part({ Name = "CrownGem", Shape = Enum.PartType.Ball, Size = Vector3.one * 1.3, CFrame = CFrame.new(x + math.cos(a) * 3.5, y + 4.8, z + math.sin(a) * 3.5), Color = Color3.fromRGB(255, 70, 110), Material = Enum.Material.Neon, Parent = parent })
	end
end

-- ===== World 1's spawn area: a sunny backyard =====
local function buildPlaza(decor)
	local plazaZ0, plazaZ1 = -40, START
	-- (one invisible floor so nothing falls through the grass tiles' seams)
	part({ Name = "Plaza", Size = Vector3.new(96, 1, plazaZ1 - plazaZ0), CFrame = CFrame.new(0, T.FloorY - 0.5, (plazaZ0 + plazaZ1) / 2), Color = GRASS2 })
	checker(0, plazaZ0, plazaZ1, 96, 12, GRASS1, GRASS2, decor)
	-- the stone launch platform the pads stand on
	part({ Name = "LaunchStone", Size = Vector3.new(66, 0.4, 20), CFrame = CFrame.new(0, T.FloorY + 0.2, START - 11), Color = STONE, Material = Enum.Material.Slate, Parent = decor })
	for _, x in { -33, 33 } do
		part({ Name = "LaunchStoneEnd", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 20, 20), CFrame = CFrame.new(x, T.FloorY + 0.2, START - 11) * CFrame.Angles(0, 0, math.pi / 2), Color = STONE, Material = Enum.Material.Slate, Parent = decor })
	end
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.CFrame = CFrame.new(0, T.FloorY - 0.4, 0) * CFrame.Angles(0, math.pi, 0) -- face the track
	spawn.Color = Color3.fromRGB(120, 200, 255)
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.Transparency = 0.2
	spawn.Duration = 0
	spawn.Neutral = true
	spawn.Parent = root
	-- a cliff behind the spawn, with a waterfall and a windmill
	local back = part({ Name = "BackWall", Size = Vector3.new(120, 32, 6), CFrame = CFrame.new(0, T.FloorY + 15, plazaZ0 - 3), Color = STONE, Material = Enum.Material.Slate })
	part({ Name = "CliffTop", Size = Vector3.new(121, 2, 7), CFrame = CFrame.new(0, T.FloorY + 32, plazaZ0 - 3), Color = GRASS1, Parent = decor })
	sign(back, "STAND ON A PAD (OR PRESS LAUNCH!) TO ROLL YOUR TOILET PAPER!", nil, Enum.NormalId.Back, Color3.fromRGB(255, 235, 120))
	waterfall(40, plazaZ0 + 0.5, 32, nil, decor)
	windmill(-34, T.FloorY + 33, plazaZ0 - 3, decor)
	tree(-20, plazaZ0 - 8, 1.3, decor)
	tree(22, plazaZ0 - 10, 1.1, decor)
	-- fences + cliffs along the sides
	for _, side in { -1, 1 } do
		fence(side * 48, plazaZ0, plazaZ1 - 4, WOOD, decor)
		cliff(side * 62, (plazaZ0 + plazaZ1) / 2 - 2, 24, plazaZ1 - plazaZ0 + 6, 30, decor)
		part({ Name = "SideWall", Size = Vector3.new(2, 30, plazaZ1 - plazaZ0), CFrame = CFrame.new(side * 50, T.FloorY + 15, (plazaZ0 + plazaZ1) / 2), Transparency = 1 })
	end
	-- leaderboards along the plaza sides (filled in by Leaderboards.luau)
	Map.Boards = {}
	for _, info in { { "Best", -1, -8 }, { "Hatched", -1, 14 }, { "Rebirths", 1, -8 }, { "Perfects", 1, 14 } } do
		local key, side, z = info[1], info[2], info[3]
		local board = part({
			Name = "Leaderboard_" .. key,
			Size = Vector3.new(16, 20, 1),
			-- the Front face points into the plaza
			CFrame = CFrame.new(side * 46, T.FloorY + 12, z) * CFrame.Angles(0, side * math.pi / 2, 0),
			Color = INK,
		})
		part({ Name = "BoardFrame", Size = Vector3.new(1.2, 21.5, 17.5), CFrame = CFrame.new(side * 46.8, T.FloorY + 12, z), Color = WOOD })
		Map.Boards[key] = board
	end
	standingRoll(-36, -26, decor)
	duck(-36, 32, 9, math.rad(140), decor)
	soap(36, 32, Color3.fromRGB(255, 170, 210), decor)
	tree(36, -26, 1, decor)
	-- the "how to play" board beside the pads
	noticeBoard(CFrame.new(40, T.FloorY, START - 14) * CFrame.Angles(0, math.rad(200), 0), {
		{ "🧻 Roll far!", Color3.fromRGB(255, 255, 255) },
		{ "🥚 Better eggs!", Color3.fromRGB(150, 230, 255) },
		{ "👑 Higher rarity!", Color3.fromRGB(255, 215, 80) },
	}, decor)
end

-- ===== The landing platform of worlds 2+ (where you arrive when you travel) =====
local function buildLanding(w, world, ox, decor)
	local z0, z1 = 0, START
	part({ Name = "Landing", Size = Vector3.new(96, 1, z1 - z0 + 4), CFrame = CFrame.new(ox, T.FloorY - 0.5, (z0 + z1) / 2 - 2), Color = world.Ground, Material = world.Theme == "Space" and Enum.Material.Glass or Enum.Material.Slate, Parent = decor })
	local back = part({ Name = "BackWall", Size = Vector3.new(96, 30, 2), CFrame = CFrame.new(ox, T.FloorY + 15, z0 - 5), Color = world.Wall, Parent = decor })
	sign(back, string.upper(world.Name) .. "  |  x" .. world.Sheets .. " SHEETS", nil, Enum.NormalId.Back, Color3.fromRGB(255, 235, 120))
	for _, x in { -49, 49 } do
		part({ Name = "SideWall", Size = Vector3.new(2, 30, z1 - z0 + 4), CFrame = CFrame.new(ox + x, T.FloorY + 15, (z0 + z1) / 2 - 2), Color = world.Wall, Parent = decor })
	end
	-- where travellers appear (facing the track)
	local arrive = part({ Name = "Arrive" .. w, Size = Vector3.new(12, 0.2, 12), CFrame = CFrame.new(ox, T.FloorY + 0.1, 12), Color = Color3.fromRGB(120, 200, 255), Material = Enum.Material.Neon, Transparency = 0.4, CanCollide = false, Parent = decor })
	Map.Arrivals[w] = arrive.CFrame * CFrame.new(0, 3, 0) * CFrame.Angles(0, math.pi, 0)
	-- title arch
	for _, x in { -HALF - 3, HALF + 3 } do
		part({ Name = "TitlePillar", Size = Vector3.new(4, 30, 4), CFrame = CFrame.new(ox + x, T.FloorY + 15, START + 8), Color = world.Wall, Parent = decor })
	end
	local title = part({ Name = "Title", Size = Vector3.new(T.Width + 10, 8, 2), CFrame = CFrame.new(ox, T.FloorY + 31, START + 8), Color = world.Zones[1].Color, Parent = decor })
	sign(title, string.upper(world.Name), nil, Enum.NormalId.Front, Color3.fromRGB(255, 235, 120))
	sign(title, "WORLD " .. w, nil, Enum.NormalId.Back)
end

-- ===== One world's 4 launch pads =====
local padColors = { Color3.fromRGB(255, 110, 110), Color3.fromRGB(255, 200, 70), Color3.fromRGB(90, 210, 120), Color3.fromRGB(110, 160, 255) }
local function buildPads(w, ox, folder)
	for k, lx in T.Lanes do
		local x = ox + lx
		local i = (w - 1) * #T.Lanes + k
		local pad = part({
			Name = "Pad" .. i,
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.6, 10, 10),
			CFrame = CFrame.new(x, T.FloorY + 0.3, START - 9) * CFrame.Angles(0, 0, math.pi / 2),
			Color = padColors[k],
			Material = Enum.Material.Neon,
			Parent = folder,
		})
		local ring = part({ Name = "PadRing", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 11.5, 11.5), CFrame = pad.CFrame * CFrame.new(-0.15, 0, 0), Color = INK, Parent = folder })
		ring.CanCollide = false
		-- where the player stands while launching (facing the track)
		local stand = CFrame.new(x, T.FloorY + 3, START - 9) * CFrame.Angles(0, math.pi, 0)
		local promptPart = part({ Name = "Prompt" .. i, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(x, T.FloorY + 3, START - 9), Transparency = 1, CanCollide = false, CanQuery = false, Parent = folder })
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Launch!"
		prompt.ObjectText = "Toilet Paper"
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 9
		prompt.RequiresLineOfSight = false
		prompt.Parent = promptPart
		-- the roll waiting on the launch line
		local display = Map.Roll(CFrame.new(x, T.FloorY + Config.RollRadius, START), Config.RollRadius, folder)
		display.Name = "Display" .. i
		local label = part({ Name = "PadSign" .. i, Size = Vector3.new(9, 2.4, 0.4), CFrame = CFrame.new(x, T.FloorY + 1.2, START - 14.5) * CFrame.Angles(0, math.pi, 0), Color = padColors[k], CanCollide = false, Parent = folder })
		sign(label, "PAD " .. k, nil, Enum.NormalId.Front)
		Map.Pads[i] = { Lane = x, Stand = stand, Prompt = prompt, Display = display, World = w }
	end
	-- the launch line
	part({ Name = "LaunchLine", Size = Vector3.new(T.Width, 0.08, 1.2), CFrame = CFrame.new(ox, T.FloorY + 0.04, START - Config.RollRadius - 0.6), Color = Color3.fromRGB(255, 70, 70), Material = Enum.Material.Neon, CanCollide = false, Parent = folder })
end

-- ===== One world's track: one floor color per egg zone, markers, decorations, end wall =====
local function buildTrack(w, world, ox, decor)
	local track = Instance.new("Folder")
	track.Name = "Track" .. w
	track.Parent = root
	local zones = world.Zones
	local park = world.Theme == "Park"
	local fenceColor = park and WOOD or world.Wall:Lerp(Color3.fromRGB(255, 210, 120), 0.3)
	if park then
		checker(ox, START - Config.RollRadius - 1.2, FINISH + 20, T.Width, 14, GRASS1, GRASS2, track)
	end
	local material = world.Theme == "Mansion" and Enum.Material.Wood or world.Theme == "Sewer" and Enum.Material.Cobblestone or world.Theme == "Space" and Enum.Material.Glass or Enum.Material.SmoothPlastic
	for i, zone in zones do
		-- (a roll is "in" a zone once its middle passes the zone's line at START + From)
		local z0 = i == 1 and START - Config.RollRadius - 1.2 or START + zone.From
		local nextZone = zones[i + 1]
		local z1 = nextZone and START + nextZone.From or FINISH + 20
		if park then
			-- each egg zone's color runs along the track edges
			for _, side in { -1, 1 } do
				strip("ZoneEdge", ox + side * (HALF - 1), T.FloorY + 0.05, z0, z1, 2, 0.1, { Color = zone.Color, Material = Enum.Material.Neon, CanCollide = false }, track)
			end
		else
			strip("Floor_" .. zone.Egg, ox, T.FloorY - 0.5, z0, z1, T.Width, 1, { Color = lighter(zone.Color, 0.35), Material = material }, track)
			for _, x in { -14, 0, 14 } do
				strip("LaneLine", ox + x, T.FloorY + 0.03, z0, z1, 0.35, 0.06, { Color = lighter(zone.Accent, 0.4), CanCollide = false }, track)
			end
		end
		for _, side in { -1, 1 } do
			fence(ox + side * (HALF + 1), z0, z1, fenceColor, track)
			-- the floor beside the track
			strip("SideFloor", ox + side * (HALF + 2 + 40), T.FloorY - 0.6, z0, z1, 80, 1, { Color = park and GRASS2 or world.Ground, Material = park and Enum.Material.SmoothPlastic or material }, track)
			if park then
				strip("Wall", ox + side * (HALF + 84), T.FloorY + 30, z0, z1, 4, 60, { Transparency = 1 }, track)
			else
				strip("Wall", ox + side * (HALF + 84), T.FloorY + 30, z0, z1, 4, 60, { Color = world.Wall, Transparency = world.Theme == "Space" and 0.85 or 0 }, track)
			end
		end
		if zone.From > 0 then
			-- the gate into this zone, with its egg on top
			local gz = START + zone.From
			part({ Name = "ZoneLine", Size = Vector3.new(T.Width, 0.1, 1.4), CFrame = CFrame.new(ox, T.FloorY + 0.05, gz), Color = zone.Accent, Material = Enum.Material.Neon, CanCollide = false, Parent = track })
			local text = string.upper(zone.Egg) .. "  |  " .. zone.From .. " STUDS"
			local beam = stoneGate(ox, gz, nil, zone.Color, nil, track)
			beam.Name = "Gate_" .. zone.Egg
			sign(beam, text, zone.Accent, Enum.NormalId.Front)
			sign(beam, text, zone.Accent, Enum.NormalId.Back)
			local egg = Map.Egg(CFrame.new(ox, T.FloorY + 34, gz), 8, zone.Color, track)
			if i == #zones then
				crown(ox, T.FloorY + 41, gz, track)
			end
			egg.Material = (zone.Egg == "Diamond Egg" or zone.Egg == "Chandelier Egg") and Enum.Material.Glass
				or (zone.Egg == "Secret Egg" or zone.Egg == "Toxic Egg" or zone.Egg == "Black Hole Egg") and Enum.Material.Neon
				or Enum.Material.SmoothPlastic
			-- eggs sitting along the zone line
			for _, side in { -1, 1 } do
				Map.Egg(CFrame.new(ox + side * (HALF + 11), T.FloorY + 3.4, gz), 5, zone.Color, track).CanCollide = true
			end
		end
	end

	-- distance markers: a line every 50 studs, a sign every 100
	for d = 50, Config.TrackLength - 1, 50 do
		local isZone = false
		for _, zone in zones do
			if zone.From == d then
				isZone = true
			end
		end
		local z = START + d
		if not isZone then
			part({ Name = "Line" .. d, Size = Vector3.new(T.Width, 0.07, d % 100 == 0 and 0.8 or 0.4), CFrame = CFrame.new(ox, T.FloorY + 0.035, z), Color = WHITE, Transparency = d % 100 == 0 and 0.1 or 0.45, CanCollide = false, Parent = track })
		end
		if d % 100 == 0 then
			for _, side in { -1, 1 } do
				part({ Name = "SignPost", Size = Vector3.new(0.6, 6, 0.6), CFrame = CFrame.new(ox + side * (HALF + 6), T.FloorY + 3, z), Color = Color3.fromRGB(190, 195, 205), Parent = track })
				local board = part({ Name = "Sign" .. d, Size = Vector3.new(8, 4, 0.4), CFrame = CFrame.new(ox + side * (HALF + 6), T.FloorY + 7.5, z), Color = WHITE, Parent = track })
				sign(board, tostring(d), Color3.fromRGB(60, 140, 255), Enum.NormalId.Front)
			end
		end
	end

	-- giant themed things beside the track
	Map._ox = ox
	local d, n = 80, 0
	while d < Config.TrackLength - 40 do
		n += 1
		local side = n % 2 == 0 and 1 or -1
		themeDecor(world.Theme, n, ox + side * (HALF + 28), START + d, side, ox, decor)
		d += 110
	end
	if world.Theme == "Space" then
		stars(ox, -40, FINISH, decor)
	end
	if park then
		-- trees, cliffs and waterfalls along both sides
		local rng = Random.new(7)
		local zc = START
		local k = 0
		while zc < FINISH + 20 do
			k += 1
			for _, side in { -1, 1 } do
				cliff(ox + side * (HALF + 94), zc + 20, 24, 41, rng:NextInteger(26, 48), decor)
				if k % 7 == (side > 0 and 3 or 6) then
					waterfall(ox + side * (HALF + 81.5), zc + 20, 30, -side, decor)
				end
				tree(ox + side * rng:NextNumber(HALF + 52, HALF + 74), zc + rng:NextNumber(0, 40), rng:NextNumber(0.8, 1.4), decor)
				if k % 2 == 0 then
					tree(ox + side * rng:NextNumber(HALF + 8, HALF + 14), zc + rng:NextNumber(0, 40), rng:NextNumber(0.6, 0.9), decor)
				end
			end
			zc += 40
		end
	end

	-- the end wall: no roll gets past this
	local endWall = part({ Name = "EndWall", Size = Vector3.new(T.Width + 172, 60, 4), CFrame = CFrame.new(ox, T.FloorY + 30, FINISH + Config.RollRadius + 2), Color = park and STONE or world.Wall, Material = park and Enum.Material.Slate or Enum.Material.SmoothPlastic, Parent = track })
	if park then
		part({ Name = "CliffTop", Size = Vector3.new(T.Width + 174, 2, 6), CFrame = CFrame.new(ox, T.FloorY + 60, FINISH + Config.RollRadius + 2), Color = GRASS1, Parent = track })
		goldToilet(ox, FINISH - 14, 0, track)
		crown(ox, T.FloorY + 34, FINISH - 10, track)
	end
	sign(endWall, "THE END... FOR NOW", nil, Enum.NormalId.Front, Color3.fromRGB(255, 235, 120))
end

function Map.Build()
	local old = workspace:FindFirstChild("Map")
	if old then
		old:Destroy()
	end
	root = Instance.new("Folder")
	root.Name = "Map"

	local decor = Instance.new("Folder")
	decor.Name = "Decorations"
	decor.Parent = root

	Map.Pads = {}
	Map.Arrivals = { CFrame.new(0, T.FloorY + 3, 0) * CFrame.Angles(0, math.pi, 0) }
	buildPlaza(decor)

	-- World 1's title arch over the start of the track
	local title = stoneGate(0, START + 8, nil, Color3.fromRGB(40, 70, 130), nil, decor)
	title.Name = "Title"
	sign(title, Config.GameName, nil, Enum.NormalId.Front, Color3.fromRGB(255, 235, 120))
	sign(title, "GO FOR THE SECRET EGG!", nil, Enum.NormalId.Back, Color3.fromRGB(255, 235, 120))
	crown(0, T.FloorY + 31, START + 8, decor)

	local pads = Instance.new("Folder")
	pads.Name = "Pads"
	pads.Parent = root
	for w, world in Config.Worlds do
		local ox = Config.WorldX(w)
		if w > 1 then
			buildLanding(w, world, ox, decor)
		end
		buildPads(w, ox, pads)
		buildTrack(w, world, ox, decor)
	end

	root.Parent = workspace
	return Map.Pads
end

-- Where on the track a distance is (the roll's center)
function Map.RollPosition(lane, distance, radius)
	return Vector3.new(lane, T.FloorY + radius, START + distance)
end

function Map.SetDisplayVisible(padIndex, visible)
	local pad = Map.Pads and Map.Pads[padIndex]
	if not pad then
		return
	end
	for _, p in pad.Display:GetDescendants() do
		if p:IsA("BasePart") then
			p.Transparency = visible and 0 or 1
		end
	end
end

return Map
