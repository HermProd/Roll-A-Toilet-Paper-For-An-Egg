-- Draws everyone's toilet paper rolls. The server sends "someone launched at this speed"; every player's
-- game then plays the exact same run with RollSim (so all screens agree with the server's distance).
-- The roll spins, unrolls a paper trail behind it, shrinks down to the cardboard tube, and stops.
-- Your own roll gets a camera that follows it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local RollSim = require(ReplicatedStorage.Shared:WaitForChild("RollSim"))
local UI = require(script.Parent.UI)
local Net = require(script.Parent.Net)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local T = Config.Track

local Rolls = {}
Rolls.OnOwnUpdate = nil -- function(distance, speed, paperLeft 0..1, finished) set by Main (the HUD)

local STRIPES = 8
local PAPER = Color3.fromRGB(250, 250, 248)
local STRIPE_A = Color3.fromRGB(205, 215, 230)
local STRIPE_B = Color3.fromRGB(150, 200, 255)
local TUBE_MARK = Color3.fromRGB(120, 85, 50)
local folder = Instance.new("Folder")
folder.Name = "TPRolls"
folder.Parent = workspace

local active = {} -- list of rolls being drawn
local cameraMode = nil -- nil | "Pad" | "Follow"
local cameraTarget = nil -- the roll the camera follows
local padView = nil
local shake = 0

local function part(props, parent)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	for key, value in props do
		p[key] = value
	end
	p.Parent = parent
	return p
end

local function build(name, scale)
	local model = Instance.new("Model")
	model.Name = name
	local w = Config.RollWidth * scale
	local r = Config.RollRadius * scale
	local tube = Config.TubeRadius * scale
	local parts = {}
	parts.Paper = part({ Name = "Paper", Shape = Enum.PartType.Cylinder, Size = Vector3.new(w, r * 2, r * 2), Color = PAPER, Material = Enum.Material.Fabric }, model)
	parts.Tube = part({ Name = "Tube", Shape = Enum.PartType.Cylinder, Size = Vector3.new(w + 0.1, tube * 2, tube * 2), Color = Color3.fromRGB(185, 140, 90), Material = Enum.Material.Cardboard }, model)
	parts.Hole = part({ Name = "Hole", Shape = Enum.PartType.Cylinder, Size = Vector3.new(w + 0.14, tube * 1.5, tube * 1.5), Color = Color3.fromRGB(45, 35, 30) }, model)
	-- little marks on the paper so you can see it spinning
	parts.Stripes = {}
	for i = 1, STRIPES do
		parts.Stripes[i] = part({ Name = "Stripe", Size = Vector3.new(w + 0.04, 0.1, 0.35), Color = i % 2 == 0 and STRIPE_A or STRIPE_B }, model)
	end
	-- the paper laid on the track behind it
	parts.Trail = part({ Name = "Trail", Size = Vector3.new(w * 0.92, 0.06, 0.1), Color = PAPER, Material = Enum.Material.Fabric, CastShadow = false }, model)
	-- a loose flap of paper between the roll and the trail
	parts.Flap = part({ Name = "Flap", Size = Vector3.new(w * 0.92, 0.06, 1), Color = PAPER, Material = Enum.Material.Fabric, CastShadow = false }, model)
	-- bits of paper flying off
	local attachment = Instance.new("Attachment")
	attachment.Parent = parts.Paper
	local bits = Instance.new("ParticleEmitter")
	bits.Color = ColorSequence.new(PAPER)
	bits.LightEmission = 0.2
	bits.Size = NumberSequence.new(0.35, 0.1)
	bits.Transparency = NumberSequence.new(0, 1)
	bits.Lifetime = NumberRange.new(0.4, 0.8)
	bits.Speed = NumberRange.new(4, 9)
	bits.SpreadAngle = Vector2.new(40, 40)
	bits.Acceleration = Vector3.new(0, -25, 0)
	bits.EmissionDirection = Enum.NormalId.Top
	bits.Rate = 0
	bits.Parent = attachment
	parts.Bits = bits
	parts.Attachment = attachment
	model.PrimaryPart = parts.Paper
	model.Parent = folder
	return model, parts
end

local function nameTag(model, text, color, radius)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(200, 40)
	gui.StudsOffsetWorldSpace = Vector3.new(0, radius + 2.5, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 250
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = UI.Font
	label.TextScaled = true
	label.Text = text
	label.TextColor3 = color
	label.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = UI.Colors.Ink
	stroke.Parent = label
	gui.Adornee = model.PrimaryPart
	gui.Parent = model
	return gui
end

local function place(roll, x, speed)
	local parts = roll.Parts
	local r = RollSim.Radius(x, roll.PaperLength, roll.FullRadius, roll.Tube)
	roll.Angle += (x - roll.LastX) / math.max(r, 0.1)
	roll.LastX = x
	local center = Vector3.new(roll.Lane, T.FloorY + r, T.LaunchZ + x)
	local spin = CFrame.new(center) * CFrame.Angles(roll.Angle, 0, 0)
	local paperLeft = r > roll.Tube + 0.04
	parts.Paper.Size = Vector3.new(roll.Width, r * 2, r * 2)
	parts.Paper.CFrame = spin
	parts.Paper.Transparency = paperLeft and 0 or 1
	parts.Tube.CFrame = spin
	parts.Hole.CFrame = spin
	for i, stripe in parts.Stripes do
		local a = (i / STRIPES) * math.pi * 2
		stripe.CFrame = spin * CFrame.Angles(a, 0, 0) * CFrame.new(0, r - 0.03, 0)
		-- (once the paper is gone the marks show on the cardboard tube instead)
		stripe.Color = paperLeft and (i % 2 == 0 and STRIPE_A or STRIPE_B) or TUBE_MARK
		stripe.Transparency = (paperLeft or i % 2 == 0) and 0 or 1
	end
	-- the paper on the floor runs from the launch line to where the roll touches the track
	local laid = math.min(x, roll.PaperLength)
	local trailStart = T.LaunchZ
	local trailEnd = T.LaunchZ + laid
	if laid > 0.05 then
		parts.Trail.Transparency = roll.TrailFade
		parts.Trail.Size = Vector3.new(roll.Width * 0.92, 0.06, laid)
		parts.Trail.CFrame = CFrame.new(roll.Lane, T.FloorY + 0.04, (trailStart + trailEnd) / 2)
	else
		parts.Trail.Transparency = 1
	end
	-- the flap: from the floor up to the back of the roll while there's still paper
	if paperLeft and laid > 0.5 then
		local from = Vector3.new(roll.Lane, T.FloorY + 0.05, trailEnd)
		local to = center + Vector3.new(0, -r * 0.35, -r * 0.94)
		local length = (to - from).Magnitude
		parts.Flap.Size = Vector3.new(roll.Width * 0.92, 0.06, length)
		parts.Flap.CFrame = CFrame.lookAt((from + to) / 2, to)
		parts.Flap.Transparency = 0
	else
		parts.Flap.Transparency = 1
	end
	parts.Bits.Rate = paperLeft and math.clamp(speed * 0.6, 0, 40) or 0
	parts.Attachment.WorldPosition = center + Vector3.new(0, -r * 0.8, -r * 0.5)
	return center, r
end

local function remove(roll)
	local index = table.find(active, roll)
	if index then
		table.remove(active, index)
	end
	if cameraTarget == roll then
		cameraTarget = nil
	end
	roll.Model:Destroy()
end

-- Fade the roll and its trail away, then remove it
local function fadeOut(roll)
	if roll.Fading then
		return
	end
	roll.Fading = true
	task.spawn(function()
		for i = 1, 20 do
			local a = i / 20
			roll.TrailFade = a
			for _, p in roll.Model:GetDescendants() do
				if p:IsA("BasePart") and p.Transparency < 1 then
					p.Transparency = math.max(p.Transparency, a)
				end
			end
			task.wait(0.05)
		end
		remove(roll)
	end)
end

Rolls.ShowOthers = true -- (Settings: hide other players' rolls)

function Rolls.Launch(info)
	local own = info.UserId == player.UserId
	if not own and not Rolls.ShowOthers then
		return nil
	end
	local paper = info.PaperLength or Config.PaperLength
	local scale = Config.RollScaleFor(paper) -- (more paper = a bigger roll)
	local fullRadius = Config.RollRadius * scale
	local run = RollSim.Run(RollSim.Options(Config, info.Speed, paper))
	local model, parts = build(own and "MyRoll" or "Roll_" .. info.UserId, scale)
	-- the paper type's look
	local look = Config.PaperType(info.PaperType or "Basic White")
	for _, p in { parts.Paper, parts.Trail, parts.Flap } do
		p.Color = look.Color
		if look.Neon then
			p.Material = Enum.Material.Neon
		elseif look.Material then
			p.Material = Enum.Material[look.Material]
		end
	end
	parts.Bits.Color = ColorSequence.new(look.Color)
	local roll = {
		PaperLength = paper,
		FullRadius = fullRadius,
		Tube = Config.TubeRadius * scale,
		Width = Config.RollWidth * scale,
		Model = model,
		Parts = parts,
		Run = run,
		Lane = info.Lane,
		Start = info.Start,
		Own = own,
		Rainbow = look.Rainbow,
		Angle = 0,
		LastX = 0,
		TrailFade = 0,
		Done = false,
		Zone = 1,
	}
	local other = Players:GetPlayerByUserId(info.UserId)
	if not own then -- (no tag on your own roll: less clutter)
		nameTag(model, other and other.DisplayName or "?", UI.Colors.White, fullRadius)
	end
	place(roll, 0, 0)
	table.insert(active, roll)
	if own then
		cameraTarget = roll
		cameraMode = "Follow"
	end
	return roll
end

-- ===== The camera =====
local function setScriptable()
	if camera.CameraType ~= Enum.CameraType.Scriptable then
		camera.CameraType = Enum.CameraType.Scriptable
	end
end

function Rolls.PadCamera(info)
	if info then
		cameraMode = "Pad"
		local x = info.Lane or 0
		padView = CFrame.lookAt(Vector3.new(x + 9, T.FloorY + 11, T.LaunchZ - 24), Vector3.new(x, T.FloorY + 2, T.LaunchZ + 30))
		setScriptable()
		camera.CFrame = camera.CFrame:Lerp(padView, 0.5)
	elseif cameraMode == "Pad" then
		Rolls.ReleaseCamera()
	end
end

function Rolls.ReleaseCamera()
	cameraMode = nil
	cameraTarget = nil
	camera.CameraType = Enum.CameraType.Custom
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		camera.CameraSubject = humanoid
	end
end

function Rolls.Shake(amount)
	shake = math.max(shake, amount)
end

RunService.RenderStepped:Connect(function(dt)
	local now = workspace:GetServerTimeNow()
	for i = #active, 1, -1 do
		local roll = active[i]
		if not roll.Fading then
			local t = now - roll.Start
			local x, speed = RollSim.At(roll.Run, math.max(0, t))
			local center = place(roll, x, speed)
			local finished = t >= roll.Run.Duration
			if roll.Own and Rolls.OnOwnUpdate and not roll.Done then
				local left = math.clamp(1 - x / roll.PaperLength, 0, 1)
				Rolls.OnOwnUpdate(x, speed, left, finished)
			end
			if finished and not roll.Done then
				roll.Done = true
				roll.Parts.Bits.Rate = 0
				roll.DoneAt = now
			end
			-- other people's rolls clear away on their own; yours stays until you close the results
			if roll.Done and (not roll.Own or cameraTarget ~= roll) and now - roll.DoneAt > 3 then
				fadeOut(roll)
			end
			roll.Center = center
			if roll.Rainbow then
				local color = Color3.fromHSV((now * 0.25) % 1, 0.55, 1)
				roll.Parts.Paper.Color = color
				roll.Parts.Flap.Color = color
				roll.Parts.Trail.Color = Color3.fromHSV((now * 0.25 + 0.5) % 1, 0.45, 1)
			end
		end
	end

	-- camera
	if cameraMode == "Follow" and cameraTarget and cameraTarget.Center then
		setScriptable()
		local c = cameraTarget.Center
		local _, speed = RollSim.At(cameraTarget.Run, math.max(0, now - cameraTarget.Start))
		local back = 20 + math.clamp(speed * 0.08, 0, 10) -- pull back a bit when it's fast
		local goal = CFrame.lookAt(c + Vector3.new(12, 8 + back * 0.15, -back), c + Vector3.new(0, 0, 12))
		camera.CFrame = camera.CFrame:Lerp(goal, math.clamp(dt * 6, 0, 1))
	elseif cameraMode == "Pad" and padView then
		setScriptable()
		camera.CFrame = camera.CFrame:Lerp(padView, math.clamp(dt * 5, 0, 1))
	end
	if shake > 0.01 and camera.CameraType == Enum.CameraType.Scriptable then
		camera.CFrame *= CFrame.new((math.random() - 0.5) * shake, (math.random() - 0.5) * shake, 0)
		shake *= math.exp(-dt * 8)
	end
end)

-- After you close your results, your roll fades away and the camera comes back to you
function Rolls.FinishOwn()
	local target = cameraTarget
	Rolls.ReleaseCamera()
	for _, roll in active do
		if roll.Own then
			fadeOut(roll)
		end
	end
	return target
end

Net.Roll.OnClientEvent:Connect(Rolls.Launch)

-- If your character respawns, don't leave the camera stuck
player.CharacterAdded:Connect(function()
	if cameraMode == "Pad" then
		Rolls.ReleaseCamera()
	end
end)

return Rolls
