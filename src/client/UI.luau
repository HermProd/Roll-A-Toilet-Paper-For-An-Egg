-- Small helpers for building the screens: colors, rounded panels, chunky buttons, tweens.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local UI = {}

UI.Colors = {
	Ink = Color3.fromRGB(35, 30, 55),
	Panel = Color3.fromRGB(250, 247, 240),
	PanelDark = Color3.fromRGB(230, 224, 212),
	Blue = Color3.fromRGB(60, 140, 255),
	Green = Color3.fromRGB(70, 200, 100),
	Red = Color3.fromRGB(240, 80, 80),
	Gold = Color3.fromRGB(255, 200, 50),
	Purple = Color3.fromRGB(150, 90, 240),
	Orange = Color3.fromRGB(255, 150, 50),
	Grey = Color3.fromRGB(150, 150, 165),
	White = Color3.new(1, 1, 1),
}
local C = UI.Colors

UI.Font = Enum.Font.FredokaOne

local player = Players.LocalPlayer
UI.Root = Instance.new("ScreenGui")
UI.Root.Name = "TPEggUI"
UI.Root.ResetOnSpawn = false
UI.Root.IgnoreGuiInset = true
UI.Root.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
UI.Root.Parent = player:WaitForChild("PlayerGui")

-- Scale everything a bit down on small screens (phones) and up on big ones (TVs)
local scale = Instance.new("UIScale")
scale.Parent = UI.Root
local function rescale()
	local size = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	scale.Scale = math.clamp(math.min(size.X / 1280, size.Y / 720) * 1.05, 0.55, 1.4)
end
rescale()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)

function UI.IsGamepad()
	return UserInputService:GetLastInputType().Name:find("Gamepad") ~= nil
end
function UI.IsTouch()
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

function UI.Make(className, props, children)
	local inst = Instance.new(className)
	for key, value in props or {} do
		if key ~= "Parent" then
			inst[key] = value
		end
	end
	for _, child in children or {} do
		child.Parent = inst
	end
	if props and props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

function UI.Corner(parent, radius)
	return UI.Make("UICorner", { CornerRadius = UDim.new(0, radius or 12), Parent = parent })
end

function UI.Stroke(parent, thickness, color)
	return UI.Make("UIStroke", {
		Thickness = thickness or 3,
		Color = color or C.Ink,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

function UI.TextStroke(label, thickness)
	return UI.Make("UIStroke", { Thickness = thickness or 2, Color = C.Ink, Parent = label })
end

function UI.Tween(inst, time, props, style, direction)
	local tween = TweenService:Create(inst, TweenInfo.new(time, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), props)
	tween:Play()
	return tween
end

-- The shiny "candy" look of simulator buttons: lighter on top, darker at the bottom
function UI.Gloss(frame, amount)
	amount = amount or 0.25
	return UI.Make("UIGradient", {
		Name = "Gloss",
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1):Lerp(Color3.new(0.5, 0.5, 0.5), amount * 0.3)),
			ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1):Lerp(Color3.new(0.5, 0.5, 0.5), amount)),
		}),
		Parent = frame,
	})
end

-- An icon: the uploaded picture (Config.UIImages) if there is one, otherwise the emoji
local EMOJI_IMAGE = {
	["🐾"] = "Pets", ["🥚"] = "Eggs", ["📈"] = "Upgrades", ["🧻"] = "Paper", ["📖"] = "Index", ["🛒"] = "Shop",
	["🎁"] = "Rewards", ["⭐"] = "Achievements", ["🍀"] = "Luck", ["⚙️"] = "Settings",
	["🔄"] = "Rebirth", ["🌍"] = "Worlds", ["🔁"] = "Auto", ["🏆"] = "Crown",
}
function UI.ImageId(key)
	local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
	local id = Config.UIImages and Config.UIImages[key]
	if type(id) == "number" and id > 0 then
		return "rbxassetid://" .. id
	end
	return nil
end
function UI.Icon(props, emoji, imageKey)
	local image = UI.ImageId(imageKey or EMOJI_IMAGE[emoji] or "")
	if image then
		props.Text = nil
		props.TextColor3 = nil
		local icon = UI.Make("ImageLabel", { BackgroundTransparency = 1, Image = image, ScaleType = Enum.ScaleType.Fit })
		for key, value in props do
			icon[key] = value
		end
		return icon
	end
	props.Text = emoji
	return UI.Label(props)
end

-- A square tile button (big icon, small name underneath), like the menus in popular simulators
function UI.Tile(props, icon, text, onClick)
	props.Text = ""
	local button = UI.Button(props, onClick)
	local pad = button:FindFirstChildOfClass("UIPadding")
	if pad then
		pad:Destroy()
	end
	local corner = button:FindFirstChildOfClass("UICorner")
	if corner then
		corner.CornerRadius = UDim.new(0, 12)
	end
	local z = (props.ZIndex or 1) + 1
	local iconLabel = UI.Icon({ Name = "Icon", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 2), Size = UDim2.new(0.78, 0, 0.66, 0), TextColor3 = C.White, ZIndex = z, Parent = button }, icon)
	local label = UI.Label({ Name = "Label", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -2), Size = UDim2.new(1, -4, 0.3, 0), Text = text, TextColor3 = C.White, ZIndex = z, Parent = button })
	UI.TextStroke(label, 2)
	UI.Wiggle(iconLabel, 7, 1.8 + math.random())
	UI.Shine(button)
	return button, label, iconLabel
end

-- A wide simulator-style button: big emoji icon on the left, label on the right
function UI.IconButton(props, icon, text, onClick)
	props.Text = ""
	local button = UI.Button(props, onClick)
	local iconLabel = UI.Icon({ Name = "Icon", Position = UDim2.fromOffset(-4, -4), Size = UDim2.new(0, 54, 1, 8), TextColor3 = C.White, ZIndex = (props.ZIndex or 1) + 1, Parent = button }, icon)
	local label = UI.Label({ Name = "Label", Position = UDim2.fromOffset(50, 0), Size = UDim2.new(1, -50, 1, 0), Text = text, TextColor3 = C.White, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = (props.ZIndex or 1) + 1, Parent = button })
	UI.TextStroke(label, 2)
	UI.Wiggle(iconLabel, 9, 2 + math.random())
	UI.Shine(button)
	return button, label, iconLabel
end

function UI.Panel(props)
	local frame = UI.Make("Frame", {
		BackgroundColor3 = C.Panel,
		BorderSizePixel = 0,
	})
	for key, value in props do
		frame[key] = value
	end
	UI.Corner(frame, 16)
	UI.Stroke(frame, 4)
	return frame
end

function UI.Label(props)
	local label = UI.Make("TextLabel", {
		BackgroundTransparency = 1,
		Font = UI.Font,
		TextColor3 = C.Ink,
		TextScaled = true,
	})
	for key, value in props do
		label[key] = value
	end
	return label
end

-- A chunky button that squishes when pressed. Works with mouse, touch and controller.
-- Plays one of Config.Sounds (only on this player's device). pitch = extra pitch change (optional).
local soundObjects = {}
UI.Muted = false -- (Settings > Sound effects)
function UI.Sound(name, pitch)
	if UI.Muted then
		return
	end
	local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
	local info = Config.Sounds and Config.Sounds[name]
	if not info then
		return
	end
	local sound = soundObjects[name]
	if not sound then
		sound = Instance.new("Sound")
		sound.Name = "TP_Sfx_" .. name
		sound.SoundId = info.Id
		sound.Volume = info.Volume or 0.5
		sound.Parent = SoundService
		soundObjects[name] = sound
	end
	sound.PlaybackSpeed = (info.Pitch or 1) * (pitch or 1)
	pcall(SoundService.PlayLocalSound, SoundService, sound)
end

function UI.Button(props, onClick)
	local color = props.Color or C.Blue
	props.Color = nil
	local button = UI.Make("TextButton", {
		BackgroundColor3 = color,
		AutoButtonColor = false,
		Font = UI.Font,
		TextColor3 = C.White,
		TextScaled = true,
		Selectable = true,
		BorderSizePixel = 0,
	})
	for key, value in props do
		button[key] = value
	end
	UI.Corner(button, 14)
	UI.Stroke(button, 3)
	UI.TextStroke(button, 2)
	UI.Gloss(button)
	UI.Make("UIPadding", {
		PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
		PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
		Parent = button,
	})
	local s = UI.Make("UIScale", { Parent = button })
	button.MouseEnter:Connect(function()
		UI.Tween(s, 0.12, { Scale = 1.07 })
	end)
	button.MouseLeave:Connect(function()
		UI.Tween(s, 0.12, { Scale = 1 })
	end)
	button.SelectionGained:Connect(function()
		UI.Tween(s, 0.12, { Scale = 1.07 })
	end)
	button.SelectionLost:Connect(function()
		UI.Tween(s, 0.12, { Scale = 1 })
	end)
	button.Activated:Connect(function()
		UI.Sound("Click")
		s.Scale = 0.9
		UI.Tween(s, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		if onClick then
			onClick()
		end
	end)
	return button
end

-- ===== Always-on animations (one loop drives them all) =====
local animated = {}
local function addAnim(entry)
	entry.Phase = entry.Phase or math.random() * 10
	table.insert(animated, entry)
	return entry
end

-- Rocks something back and forth (icons)
function UI.Wiggle(obj, degrees, speed)
	return addAnim({ Kind = "Wiggle", Obj = obj, Amp = degrees or 8, Speed = speed or 2.2 })
end

-- Makes a button's outline throb (to say "press me!"); returns a handle with .On
function UI.Pulse(button, color)
	local stroke = button:FindFirstChildOfClass("UIStroke")
	return addAnim({ Kind = "Pulse", Obj = button, Stroke = stroke, Color = color or Color3.new(1, 1, 1), Speed = 5, On = true })
end

-- A shiny streak that sweeps across a button every few seconds
function UI.Shine(button)
	button.ClipsDescendants = true
	local streak = UI.Make("Frame", {
		Name = "Shine",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(-0.5, 0.5),
		Size = UDim2.new(0, 22, 3, 0),
		Rotation = 20,
		BackgroundColor3 = C.White,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = button.ZIndex + 2,
		Parent = button,
	})
	return addAnim({ Kind = "Shine", Obj = streak, Period = 3.5 + math.random() * 2.5 })
end

-- Spins slowly (sun rays, sparkles)
function UI.Spin(obj, speed)
	return addAnim({ Kind = "Spin", Obj = obj, Speed = speed or 30 })
end

RunService.RenderStepped:Connect(function()
	local t = os.clock()
	for i = #animated, 1, -1 do
		local a = animated[i]
		local obj = a.Obj
		if not obj.Parent then
			table.remove(animated, i)
		elseif a.Kind == "Wiggle" then
			obj.Rotation = math.sin(t * a.Speed + a.Phase) * a.Amp
		elseif a.Kind == "Spin" then
			obj.Rotation = (t * a.Speed) % 360
		elseif a.Kind == "Pulse" then
			if a.Stroke then
				local k = a.On and (math.sin(t * a.Speed + a.Phase) + 1) / 2 or 0
				a.Stroke.Thickness = 3 + k * 3
				a.Stroke.Color = C.Ink:Lerp(a.Color, k)
			end
		elseif a.Kind == "Shine" then
			local cycle = (t + a.Phase) % a.Period
			local x = cycle < 0.7 and (-0.3 + cycle / 0.7 * 1.6) or -0.5
			obj.Position = UDim2.fromScale(x, 0.5)
		end
	end
end)

-- ===== Sliding the side/corner buttons off the screen while your roll goes =====
local hideables = {}
-- direction: "Left", "Right", "Up" or "Down" (which way it leaves)
function UI.Hideable(frame, direction)
	table.insert(hideables, { Frame = frame, Home = frame.Position, Direction = direction })
end
UI.HudHidden = false
function UI.SetHudHidden(hidden)
	if UI.HudHidden == hidden then
		return
	end
	UI.HudHidden = hidden
	for _, h in hideables do
		local home = h.Home
		local goal = home
		if hidden then
			local dx = h.Direction == "Left" and -500 or h.Direction == "Right" and 500 or 0
			local dy = h.Direction == "Up" and -300 or h.Direction == "Down" and 400 or 0
			goal = home + UDim2.fromOffset(dx, dy)
		end
		UI.Tween(h.Frame, hidden and 0.35 or 0.45, { Position = goal }, hidden and Enum.EasingStyle.Quad or Enum.EasingStyle.Back, hidden and Enum.EasingDirection.In or Enum.EasingDirection.Out)
	end
end

-- Text that floats up and fades (like "+250")
function UI.FloatText(text, position, color)
	local label = UI.Label({
		Name = "FloatText",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		Size = UDim2.fromOffset(220, 40),
		Text = text,
		TextColor3 = color or C.White,
		ZIndex = 70,
		Parent = UI.Root,
	})
	UI.TextStroke(label, 3)
	UI.PopIn(label)
	UI.Tween(label, 1.1, { Position = position - UDim2.fromOffset(0, 60), TextTransparency = 1 })
	task.delay(1.15, function()
		label:Destroy()
	end)
	return label
end

-- Pops a frame in (scale from small, with a little bounce)
function UI.PopIn(frame)
	local s = frame:FindFirstChildOfClass("UIScale") or UI.Make("UIScale", { Parent = frame })
	s.Scale = 0.6
	frame.Visible = true
	UI.Tween(s, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
end

function UI.Shake(frame)
	local start = frame.Position
	task.spawn(function()
		for i = 1, 6 do
			frame.Position = start + UDim2.fromOffset((i % 2 == 0 and -1 or 1) * (12 - i * 2), 0)
			task.wait(0.03)
		end
		frame.Position = start
	end)
end

-- Point the controller at a button (so Xbox players can just press A)
function UI.Select(object)
	if UI.IsGamepad() and object and object.Visible then
		GuiService.SelectedObject = object
	end
end

function UI.Deselect()
	GuiService.SelectedObject = nil
end

-- 1234 -> "1.23K", 5600000 -> "5.6M"
local SUFFIXES = { "", "K", "M", "B", "T", "Qd", "Qn", "Sx" }
function UI.Short(n)
	n = math.floor(n or 0)
	local i = 1
	local value = n
	while math.abs(value) >= 1000 and i < #SUFFIXES do
		value /= 1000
		i += 1
	end
	if i == 1 then
		return tostring(n)
	end
	local text = value >= 100 and string.format("%d", value) or value >= 10 and string.format("%.1f", value) or string.format("%.2f", value)
	if text:find("%.") then
		text = text:gsub("0+$", "")
		text = text:gsub("%.$", "")
	end
	return text .. SUFFIXES[i]
end

-- Distance in studs with one decimal: "123.4"
function UI.Studs(d)
	return string.format("%.1f", math.floor((d or 0) * 10) / 10)
end

function UI.FormatTime(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

return UI
