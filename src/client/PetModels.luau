-- Builds the 3D look of each pet from its Shape and colors in Config.Pets (used for the pets that follow
-- players, the hatch reveal and the pet cards). The pet's front faces -Z.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local PetModels = {}

local INK = Color3.fromRGB(30, 25, 40)

local function part(model, props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	for key, value in props do
		p[key] = value
	end
	p.Parent = model
	return p
end

local function ball(model, size, offset, color, material)
	return part(model, { Name = "Ball", Shape = Enum.PartType.Ball, Size = Vector3.one * size, CFrame = CFrame.new(offset), Color = color, Material = material or Enum.Material.SmoothPlastic })
end

local function eyes(model, center, spread, size)
	for _, side in { -1, 1 } do
		local eye = ball(model, size, center + Vector3.new(side * spread, 0, 0), INK)
		eye.Name = "Eye"
		local shine = ball(model, size * 0.35, center + Vector3.new(side * spread + size * 0.15, size * 0.18, -size * 0.38), Color3.new(1, 1, 1))
		shine.Name = "Shine"
	end
end

local builders = {}

builders.Roll = function(m, pet)
	part(m, { Name = "Body", Shape = Enum.PartType.Cylinder, Size = Vector3.new(2, 2, 2), CFrame = CFrame.Angles(0, 0, math.pi / 2), Color = pet.Color, Material = Enum.Material.Fabric })
	part(m, { Name = "Tube", Shape = Enum.PartType.Cylinder, Size = Vector3.new(2.04, 0.8, 0.8), CFrame = CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(185, 140, 90), Material = Enum.Material.Cardboard })
	part(m, { Name = "Hole", Shape = Enum.PartType.Cylinder, Size = Vector3.new(2.08, 0.55, 0.55), CFrame = CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(45, 35, 30) })
	part(m, { Name = "Stripe", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.25, 2.04, 2.04), CFrame = CFrame.new(0, -0.35, 0) * CFrame.Angles(0, 0, math.pi / 2), Color = pet.Accent })
	eyes(m, Vector3.new(0, 0.25, -0.95), 0.35, 0.32)
end

builders.Duck = function(m, pet)
	ball(m, 1.9, Vector3.new(0, 0, 0.15), pet.Color)
	ball(m, 1.3, Vector3.new(0, 0.95, -0.45), pet.Color)
	part(m, { Name = "Beak", Size = Vector3.new(0.6, 0.22, 0.55), CFrame = CFrame.new(0, 0.82, -1.2), Color = pet.Accent })
	part(m, { Name = "Tail", Size = Vector3.new(0.5, 0.5, 0.5), CFrame = CFrame.new(0, 0.45, 1.05) * CFrame.Angles(math.rad(35), 0, 0), Color = pet.Color })
	eyes(m, Vector3.new(0, 1.1, -1.0), 0.3, 0.26)
end

builders.Blob = function(m, pet)
	part(m, { Name = "Body", Shape = Enum.PartType.Ball, Size = Vector3.new(2.2, 2.2, 2.2), CFrame = CFrame.new(), Color = pet.Color, Material = Enum.Material.Glass, Transparency = 0.15 })
	ball(m, 0.5, Vector3.new(-0.5, 0.6, -0.7), pet.Accent).Transparency = 0.2
	ball(m, 0.3, Vector3.new(0.6, 0.75, -0.55), pet.Accent).Transparency = 0.2
	eyes(m, Vector3.new(0, 0.15, -1.0), 0.38, 0.32)
end

builders.Bear = function(m, pet)
	ball(m, 1.7, Vector3.new(0, -0.25, 0.1), pet.Color)
	ball(m, 1.5, Vector3.new(0, 1.0, -0.15), pet.Color)
	for _, side in { -1, 1 } do
		ball(m, 0.55, Vector3.new(side * 0.55, 1.75, -0.1), pet.Accent)
		ball(m, 0.5, Vector3.new(side * 0.55, -0.95, -0.35), pet.Color) -- feet
	end
	ball(m, 0.6, Vector3.new(0, 0.82, -0.75), pet.Accent) -- snout
	ball(m, 0.22, Vector3.new(0, 0.95, -1.03), INK) -- nose
	eyes(m, Vector3.new(0, 1.2, -0.82), 0.32, 0.25)
end

builders.Cube = function(m, pet)
	part(m, { Name = "Body", Size = Vector3.new(1.9, 1.9, 1.9), CFrame = CFrame.new(), Color = pet.Color })
	part(m, { Name = "Band", Size = Vector3.new(1.94, 0.35, 1.94), CFrame = CFrame.new(0, -0.45, 0), Color = pet.Accent })
	for _, side in { -1, 1 } do
		part(m, { Name = "Arm", Size = Vector3.new(0.35, 0.9, 0.5), CFrame = CFrame.new(side * 1.1, -0.2, 0), Color = pet.Accent })
	end
	eyes(m, Vector3.new(0, 0.35, -0.97), 0.4, 0.34)
end

local GOLD = Color3.fromRGB(255, 200, 40)

-- A finished pet model (anchored, no collisions). Its pivot is the middle of the body.
-- gold = the golden version. (A name ending in "*" also means golden.)
function PetModels.Build(name, gold)
	if string.sub(name, -1) == "*" then
		name, gold = string.sub(name, 1, -2), true
	end
	local pet = Config.Pet(name)
	local model = Instance.new("Model")
	model.Name = name
	if not pet then
		return model
	end
	local root = part(model, { Name = "Root", Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(), Transparency = 1 })
	model.PrimaryPart = root
	;(builders[pet.Shape] or builders.Blob)(model, pet)
	-- fancy pets sparkle (and Secret ones glow)
	if pet.Rarity == "Legendary" or pet.Rarity == "Secret" then
		local sparkles = Instance.new("ParticleEmitter")
		sparkles.Color = ColorSequence.new(Config.Rarities[pet.Rarity])
		sparkles.LightEmission = 1
		sparkles.Size = NumberSequence.new(0.25, 0)
		sparkles.Lifetime = NumberRange.new(0.6, 1.2)
		sparkles.Speed = NumberRange.new(0.5, 1.5)
		sparkles.SpreadAngle = Vector2.new(180, 180)
		sparkles.Rate = pet.Rarity == "Secret" and 14 or 7
		sparkles.Parent = root
	end
	if gold then
		for _, p in model:GetChildren() do
			if p:IsA("BasePart") and p.Name ~= "Eye" and p.Name ~= "Shine" and p.Name ~= "Root" then
				p.Color = p.Color:Lerp(GOLD, 0.75)
				p.Material = Enum.Material.Metal
				p.Reflectance = 0.15
			end
		end
		local shine = Instance.new("ParticleEmitter")
		shine.Color = ColorSequence.new(GOLD)
		shine.LightEmission = 1
		shine.Size = NumberSequence.new(0.3, 0)
		shine.Lifetime = NumberRange.new(0.5, 1)
		shine.Speed = NumberRange.new(0.5, 1.5)
		shine.SpreadAngle = Vector2.new(180, 180)
		shine.Rate = 8
		shine.Parent = root
	end
	if pet.Rarity == "Secret" then
		for _, p in model:GetChildren() do
			if p:IsA("BasePart") and p.Color == pet.Accent then
				p.Material = Enum.Material.Neon
			end
		end
	end
	return model
end

-- Shows a pet inside a ViewportFrame (for menus and the hatch reveal)
function PetModels.Show(viewport, name, gold)
	viewport:ClearAllChildren()
	local model = PetModels.Build(name, gold)
	model:PivotTo(CFrame.Angles(0, math.rad(200), 0))
	model.Parent = viewport
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.CFrame = CFrame.lookAt(Vector3.new(1.6, 1.4, -6.2), Vector3.new(0, 0.3, 0))
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	viewport.Ambient = Color3.fromRGB(200, 200, 200)
	viewport.LightColor = Color3.new(1, 1, 1)
	viewport.LightDirection = Vector3.new(-1, -1, 1)
	return model
end

return PetModels
