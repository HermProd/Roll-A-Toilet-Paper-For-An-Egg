-- The launch meter: a marker slides back and forth over colored zones. Stop it in the green middle for a
-- PERFECT! launch. Stop with a click, a tap anywhere, Space, or A / R2 on a controller.
-- (The server checks the timing and decides the grade; this only draws it and sends when you pressed.)
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local UI = require(script.Parent.UI)
local Net = require(script.Parent.Net)

local C = UI.Colors
local Meter = {}

Meter.OnCharge = nil -- function(info or nil) set by Main (camera)
Meter.OnGrade = nil -- function(gradeName) set by Main (camera shake)

local WIDTH, HEIGHT = 560, 54

local holder = UI.Make("Frame", {
	Name = "Meter",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -110),
	Size = UDim2.fromOffset(WIDTH, HEIGHT + 90),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 20,
	Parent = UI.Root,
})
local title = UI.Label({
	Name = "Title",
	Size = UDim2.new(1, 0, 0, 40),
	Text = "STOP IT IN THE GREEN!",
	TextColor3 = C.White,
	ZIndex = 21,
	Parent = holder,
})
UI.TextStroke(title, 3)
local bar = UI.Make("Frame", {
	Name = "Bar",
	Position = UDim2.fromOffset(0, 46),
	Size = UDim2.fromOffset(WIDTH, HEIGHT),
	BackgroundColor3 = Config.Grades[#Config.Grades].Color,
	ClipsDescendants = false,
	ZIndex = 21,
	Parent = holder,
})
UI.Corner(bar, 14)
UI.Stroke(bar, 4)
-- the grade zones, widest first so the narrow ones sit on top (all centered)
for i = #Config.Grades - 1, 1, -1 do
	local grade = Config.Grades[i]
	local band = UI.Make("Frame", {
		Name = "Band_" .. grade.Name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(grade.Within * 2, 0, 1, i == 1 and 6 or 0),
		BackgroundColor3 = grade.Color,
		BorderSizePixel = 0,
		ZIndex = 22 + (#Config.Grades - i),
		Parent = bar,
	})
	if i == 1 then
		UI.Corner(band, 4)
		UI.Stroke(band, 2, C.White)
	end
end
local marker = UI.Make("Frame", {
	Name = "Marker",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0, 0.5),
	Size = UDim2.new(0, 10, 1, 26),
	BackgroundColor3 = C.White,
	ZIndex = 30,
	Parent = bar,
})
UI.Corner(marker, 4)
UI.Stroke(marker, 3)
local hint = UI.Label({
	Name = "Hint",
	Position = UDim2.fromOffset(0, HEIGHT + 56),
	Size = UDim2.new(1, 0, 0, 30),
	Text = "",
	TextColor3 = C.White,
	ZIndex = 21,
	Parent = holder,
})
UI.TextStroke(hint, 2)

-- Tap/click anywhere on the screen to stop the meter
local catcher = UI.Make("TextButton", {
	Name = "TapCatcher",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "",
	Visible = false,
	Selectable = false,
	ZIndex = 15,
	Parent = UI.Root,
})

local cancelButton = UI.Button({
	Name = "StepOff",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -40),
	Size = UDim2.fromOffset(150, 46),
	Text = "Step off",
	Color = C.Grey,
	Visible = false,
	ZIndex = 40,
	Parent = UI.Root,
}, function()
	Meter.Cancel()
end)

-- The big "PERFECT!" text
local popup = UI.Label({
	Name = "GradePopup",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.36),
	Size = UDim2.fromOffset(620, 110),
	Text = "",
	Visible = false,
	ZIndex = 50,
	Parent = UI.Root,
})
UI.TextStroke(popup, 5)

local running = false
local started = 0
local stopped = false
local lastHalf = nil
local connection = nil

local function hideMeter()
	running = false
	catcher.Visible = false
	cancelButton.Visible = false
	if connection then
		connection:Disconnect()
		connection = nil
	end
	ContextActionService:UnbindAction("TPRelease")
	ContextActionService:UnbindAction("TPStepOff")
end

function Meter.ShowGrade(gradeName)
	local grade = nil
	for _, g in Config.Grades do
		if g.Name == gradeName then
			grade = g
		end
	end
	if not grade then
		return
	end
	popup.Text = grade.Name
	popup.TextColor3 = grade.Color
	popup.TextTransparency = 0
	popup.Rotation = math.random(-6, 6)
	UI.PopIn(popup)
	if grade.Name == "PERFECT!" then
		UI.Sound("Perfect")
	else
		UI.Sound("Grade", 0.7 + grade.Power * 0.4)
	end
	UI.Sound("Launch")
	task.delay(1.1, function()
		if popup.Text == grade.Name then
			UI.Tween(popup, 0.4, { TextTransparency = 1 })
			task.wait(0.4)
			if popup.TextTransparency > 0.9 then
				popup.Visible = false
			end
		end
	end)
	if Meter.OnGrade then
		Meter.OnGrade(grade.Name)
	end
end

local function release()
	if not running or stopped then
		return
	end
	local elapsed = os.clock() - started
	if elapsed < 0.25 then
		return -- (ignore the press that started it)
	end
	stopped = true
	local result = Net.Ask("Release", elapsed)
	if not result.Ok then
		stopped = false -- (keep going: it didn't count)
		return
	end
	-- show where it really stopped (the server's answer)
	marker.Position = UDim2.fromScale(result.Position or Config.MeterPosition(elapsed), 0.5)
	hideMeter()
	Meter.ShowGrade(result.Grade)
	task.delay(0.6, function()
		if not running then
			holder.Visible = false
		end
	end)
end

function Meter.Cancel()
	if not running then
		return
	end
	hideMeter()
	holder.Visible = false
	Net.Ask("CancelCharge")
end

function Meter.Start(info)
	running = true
	stopped = false
	started = os.clock()
	lastHalf = nil
	holder.Visible = true
	UI.PopIn(holder)
	catcher.Visible = true
	cancelButton.Visible = true
	hint.Text = UI.IsGamepad() and "Press A to launch!" or UI.IsTouch() and "Tap to launch!" or "Click or press Space to launch!"
	if info and info.Auto then
		hint.Text = "AUTO is launching for you... or hit it yourself!"
	end
	ContextActionService:BindActionAtPriority("TPRelease", function(_, state)
		if state == Enum.UserInputState.Begin then
			release()
		end
		return Enum.ContextActionResult.Sink
	end, false, 3000, Enum.KeyCode.ButtonA, Enum.KeyCode.ButtonR2, Enum.KeyCode.Space, Enum.KeyCode.Return)
	ContextActionService:BindActionAtPriority("TPStepOff", function(_, state)
		if state == Enum.UserInputState.Begin then
			Meter.Cancel()
		end
		return Enum.ContextActionResult.Sink
	end, false, 3000, Enum.KeyCode.ButtonB)
	connection = RunService.RenderStepped:Connect(function()
		if stopped then
			return
		end
		local t = os.clock() - started
		local position = Config.MeterPosition(t)
		marker.Position = UDim2.fromScale(position, 0.5)
		local half = position < 0.5
		if half ~= lastHalf then
			lastHalf = half
			UI.Sound("MeterTick")
		end
	end)
	if Meter.OnCharge then
		Meter.OnCharge(info)
	end
end

catcher.Activated:Connect(release)

Net.Charge.OnClientEvent:Connect(function(info)
	if info and info.Released then
		-- Auto Roll launched it
		if running then
			stopped = true
			marker.Position = UDim2.fromScale(info.Position or 0.5, 0.5)
			hideMeter()
			Meter.ShowGrade(info.Grade)
			task.delay(0.6, function()
				if not running then
					holder.Visible = false
				end
			end)
		end
	elseif info then
		Meter.Start(info)
	else
		hideMeter()
		holder.Visible = false
		if Meter.OnCharge then
			Meter.OnCharge(nil)
		end
	end
end)

return Meter
