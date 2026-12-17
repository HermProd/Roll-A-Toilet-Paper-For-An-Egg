-- Builds World 1 (The Bathroom) when the server starts: the spawn plaza, 4 launch pads, the long track
-- with its egg zones, distance markers and giant bathroom stuff. It's built by code (not saved parts) so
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

	-- ===== Spawn plaza (bathroom tiles) =====
	local plazaZ0, plazaZ1 = -40, START
	part({ Name = "Plaza", Size = Vector3.new(96, 1, plazaZ1 - plazaZ0), CFrame = CFrame.new(0, T.FloorY - 0.5, (plazaZ0 + plazaZ1) / 2), Color = Color3.fromRGB(225, 235, 245), Material = Enum.Material.Slate })
	for i = -5, 5 do -- tile grout lines
		part({ Name = "Grout", Size = Vector3.new(0.25, 0.05, plazaZ1 - plazaZ0), CFrame = CFrame.new(i * 8, T.FloorY + 0.02, (plazaZ0 + plazaZ1) / 2), Color = Color3.fromRGB(190, 200, 215), CanCollide = false })
	end
	for z = plazaZ0 + 8, plazaZ1 - 1, 8 do
		part({ Name = "Grout", Size = Vector3.new(96, 0.05, 0.25), CFrame = CFrame.new(0, T.FloorY + 0.02, z), Color = Color3.fromRGB(190, 200, 215), CanCollide = false })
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
	-- back wall of the plaza with the title
	local back = part({ Name = "BackWall", Size = Vector3.new(96, 30, 2), CFrame = CFrame.new(0, T.FloorY + 15, plazaZ0 - 1), Color = Color3.fromRGB(175, 215, 240) })
	sign(back, "STAND ON A PAD TO LAUNCH YOUR TOILET PAPER!", nil, Enum.NormalId.Back, Color3.fromRGB(255, 235, 120))
	for _, x in { -49, 49 } do
		part({ Name = "SideWall", Size = Vector3.new(2, 30, plazaZ1 - plazaZ0), CFrame = CFrame.new(x, T.FloorY + 15, (plazaZ0 + plazaZ1) / 2), Color = Color3.fromRGB(175, 215, 240) })
	end
	-- leaderboards along the plaza walls (filled in by Leaderboards.luau)
	Map.Boards = {}
	for _, info in { { "Best", -1, -8 }, { "Hatched", -1, 14 }, { "Rebirths", 1, -8 }, { "Perfects", 1, 14 } } do
		local key, side, z = info[1], info[2], info[3]
		local board = part({
			Name = "Leaderboard_" .. key,
			Size = Vector3.new(16, 20, 1),
			-- the Front face points into the plaza
			CFrame = CFrame.new(side * 47, T.FloorY + 12, z) * CFrame.Angles(0, side * math.pi / 2, 0),
			Color = INK,
		})
		Map.Boards[key] = board
	end
	standingRoll(-38, -28, decor)
	standingRoll(38, -28, decor)
	duck(-38, 30, 9, math.rad(140), decor)
	soap(38, 30, Color3.fromRGB(255, 170, 210), decor)

	-- Title arch over the start of the track
	for _, x in { -HALF - 3, HALF + 3 } do
		part({ Name = "TitlePillar", Size = Vector3.new(4, 30, 4), CFrame = CFrame.new(x, T.FloorY + 15, START + 8), Color = Color3.fromRGB(250, 250, 248), Material = Enum.Material.Fabric })
	end
	local title = part({ Name = "Title", Size = Vector3.new(T.Width + 10, 8, 2), CFrame = CFrame.new(0, T.FloorY + 31, START + 8), Color = Color3.fromRGB(120, 200, 255) })
	sign(title, Config.GameName, nil, Enum.NormalId.Front, Color3.fromRGB(255, 235, 120))
	sign(title, "GO FOR THE SECRET EGG!", nil, Enum.NormalId.Back)

	-- ===== Launch pads =====
	local pads = Instance.new("Folder")
	pads.Name = "Pads"
	pads.Parent = root
	local padColors = { Color3.fromRGB(255, 110, 110), Color3.fromRGB(255, 200, 70), Color3.fromRGB(90, 210, 120), Color3.fromRGB(110, 160, 255) }
	Map.Pads = {}
	for i, x in T.Lanes do
		local pad = part({
			Name = "Pad" .. i,
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.6, 10, 10),
			CFrame = CFrame.new(x, T.FloorY + 0.3, START - 9) * CFrame.Angles(0, 0, math.pi / 2),
			Color = padColors[i],
			Material = Enum.Material.Neon,
			Parent = pads,
		})
		local ring = part({ Name = "PadRing", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 11.5, 11.5), CFrame = pad.CFrame * CFrame.new(-0.15, 0, 0), Color = INK, Parent = pads })
		ring.CanCollide = false
		-- where the player stands while launching (facing the track)
		local stand = CFrame.new(x, T.FloorY + 3, START - 9) * CFrame.Angles(0, math.pi, 0)
		local promptPart = part({ Name = "Prompt" .. i, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(x, T.FloorY + 3, START - 9), Transparency = 1, CanCollide = false, CanQuery = false, Parent = pads })
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Launch!"
		prompt.ObjectText = "Toilet Paper"
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 9
		prompt.RequiresLineOfSight = false
		prompt.Parent = promptPart
		-- the roll waiting on the launch line
		local display = Map.Roll(CFrame.new(x, T.FloorY + Config.RollRadius, START), Config.RollRadius, pads)
		display.Name = "Display" .. i
		local label = part({ Name = "PadSign" .. i, Size = Vector3.new(9, 2.4, 0.4), CFrame = CFrame.new(x, T.FloorY + 1.2, START - 14.5) * CFrame.Angles(0, math.pi, 0), Color = padColors[i], CanCollide = false, Parent = pads })
		sign(label, "PAD " .. i, nil, Enum.NormalId.Front)
		Map.Pads[i] = { Lane = x, Stand = stand, Prompt = prompt, Display = display }
	end
	-- the launch line
	part({ Name = "LaunchLine", Size = Vector3.new(T.Width, 0.08, 1.2), CFrame = CFrame.new(0, T.FloorY + 0.04, START - Config.RollRadius - 0.6), Color = Color3.fromRGB(255, 70, 70), Material = Enum.Material.Neon, CanCollide = false })

	-- ===== The track: one floor color per egg zone =====
	local track = Instance.new("Folder")
	track.Name = "Track"
	track.Parent = root
	for i, zone in Config.Zones do
		-- (a roll is "in" a zone once its middle passes the zone's line at START + From)
		local z0 = i == 1 and START - Config.RollRadius - 1.2 or START + zone.From
		local nextZone = Config.Zones[i + 1]
		local z1 = nextZone and START + nextZone.From or FINISH + 20
		strip("Floor_" .. zone.Egg, 0, T.FloorY - 0.5, z0, z1, T.Width, 1, { Color = lighter(zone.Color, 0.35) }, track)
		for _, x in { -14, 0, 14 } do
			strip("LaneLine", x, T.FloorY + 0.03, z0, z1, 0.35, 0.06, { Color = lighter(zone.Accent, 0.4), CanCollide = false }, track)
		end
		for _, side in { -1, 1 } do
			strip("Rail", side * (HALF + 1), T.FloorY + 1.5, z0, z1, 2, 3, { Color = zone.Accent }, track)
			-- the bathroom floor beside the track
			strip("SideFloor", side * (HALF + 2 + 40), T.FloorY - 0.6, z0, z1, 80, 1, { Color = lighter(zone.Color, 0.6), Material = Enum.Material.Slate }, track)
			strip("Wall", side * (HALF + 84), T.FloorY + 30, z0, z1, 4, 60, { Color = lighter(zone.Accent, 0.55) }, track)
		end
		if zone.From > 0 then
			-- the gate into this zone, with its egg on top
			local gz = START + zone.From - Config.RollRadius -- (so gz + RollRadius = the zone line)
			part({ Name = "ZoneLine", Size = Vector3.new(T.Width, 0.1, 1.4), CFrame = CFrame.new(0, T.FloorY + 0.05, gz + Config.RollRadius), Color = zone.Accent, Material = Enum.Material.Neon, CanCollide = false, Parent = track })
			for _, side in { -1, 1 } do
				part({ Name = "GatePillar", Size = Vector3.new(3, 24, 3), CFrame = CFrame.new(side * (HALF + 3), T.FloorY + 12, gz + Config.RollRadius), Color = zone.Accent, Parent = track })
			end
			local beam = part({ Name = "Gate_" .. zone.Egg, Size = Vector3.new(T.Width + 9, 6, 2), CFrame = CFrame.new(0, T.FloorY + 26, gz + Config.RollRadius), Color = zone.Color, Parent = track })
			local text = string.upper(zone.Egg) .. "  |  " .. zone.From .. " STUDS"
			sign(beam, text, zone.Accent, Enum.NormalId.Front)
			sign(beam, text, zone.Accent, Enum.NormalId.Back)
			local egg = Map.Egg(CFrame.new(0, T.FloorY + 35, gz + Config.RollRadius), 8, zone.Color, track)
			egg.Material = zone.Egg == "Diamond Egg" and Enum.Material.Glass or zone.Egg == "Secret Egg" and Enum.Material.Neon or Enum.Material.SmoothPlastic
			-- eggs sitting along the zone line
			for _, side in { -1, 1 } do
				Map.Egg(CFrame.new(side * (HALF + 11), T.FloorY + 3.4, gz + Config.RollRadius), 5, zone.Color, track).CanCollide = true
			end
		end
	end

	-- ===== Distance markers: a line every 50 studs, a sign every 100 =====
	local markers = Instance.new("Folder")
	markers.Name = "Markers"
	markers.Parent = root
	for d = 50, Config.TrackLength - 1, 50 do
		local isZone = false
		for _, zone in Config.Zones do
			if zone.From == d then
				isZone = true
			end
		end
		local z = START + d + Config.RollRadius -- the roll's front edge
		if not isZone then
			part({ Name = "Line" .. d, Size = Vector3.new(T.Width, 0.07, d % 100 == 0 and 0.8 or 0.4), CFrame = CFrame.new(0, T.FloorY + 0.035, z - Config.RollRadius), Color = WHITE, Transparency = d % 100 == 0 and 0.1 or 0.45, CanCollide = false, Parent = markers })
		end
		if d % 100 == 0 then
			for _, side in { -1, 1 } do
				part({ Name = "SignPost", Size = Vector3.new(0.6, 6, 0.6), CFrame = CFrame.new(side * (HALF + 6), T.FloorY + 3, z - Config.RollRadius), Color = Color3.fromRGB(190, 195, 205), Parent = markers })
				local board = part({ Name = "Sign" .. d, Size = Vector3.new(8, 4, 0.4), CFrame = CFrame.new(side * (HALF + 6), T.FloorY + 7.5, z - Config.RollRadius), Color = WHITE, Parent = markers })
				sign(board, tostring(d), Color3.fromRGB(60, 140, 255), Enum.NormalId.Front)
			end
		end
	end

	-- ===== Giant bathroom things beside the track =====
	local d, n = 80, 0
	while d < Config.TrackLength - 40 do
		n += 1
		local side = n % 2 == 0 and 1 or -1
		local x = side * (HALF + 28)
		local z = START + d
		local kind = n % 4
		if kind == 1 then
			toilet(x, z, side > 0 and -math.pi / 2 or math.pi / 2, decor)
		elseif kind == 2 then
			duck(x, z, 10 + (n % 3) * 3, side > 0 and math.rad(-70) or math.rad(70), decor)
		elseif kind == 3 then
			standingRoll(x, z, decor)
		else
			soap(x, z, n % 8 == 0 and Color3.fromRGB(150, 230, 190) or Color3.fromRGB(255, 170, 210), decor)
		end
		d += 110
	end

	-- the end wall: no roll gets past this
	local endWall = part({ Name = "EndWall", Size = Vector3.new(T.Width + 172, 60, 4), CFrame = CFrame.new(0, T.FloorY + 30, FINISH + Config.RollRadius + 2), Color = Color3.fromRGB(70, 40, 110) })
	sign(endWall, "THE END... FOR NOW", nil, Enum.NormalId.Front, Color3.fromRGB(255, 235, 120))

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
