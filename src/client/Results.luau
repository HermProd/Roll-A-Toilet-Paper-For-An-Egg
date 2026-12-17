-- The panel after your roll stops: grade, distance, new record, the egg you won and the Sheets you earned.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local UI = require(script.Parent.UI)
local Net = require(script.Parent.Net)

local C = UI.Colors
local Results = {}
Results.OnClose = nil -- set by Main

local panel = UI.Panel({
	Name = "Results",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.56),
	Size = UDim2.fromOffset(420, 400),
	Visible = false,
	ZIndex = 30,
	Parent = UI.Root,
})
local gradeText = UI.Label({ Name = "Grade", Position = UDim2.fromOffset(20, 14), Size = UDim2.new(1, -40, 0, 40), Text = "", ZIndex = 31, Parent = panel })
UI.TextStroke(gradeText, 3)
local distanceText = UI.Label({ Name = "Distance", Position = UDim2.fromOffset(20, 56), Size = UDim2.new(1, -40, 0, 64), Text = "", ZIndex = 31, Parent = panel })
local recordText = UI.Label({ Name = "Record", Position = UDim2.fromOffset(20, 120), Size = UDim2.new(1, -40, 0, 30), Text = "NEW RECORD!", TextColor3 = C.White, ZIndex = 31, Parent = panel })
UI.TextStroke(recordText, 3)

local eggBox = UI.Make("Frame", {
	Name = "EggBox",
	Position = UDim2.fromOffset(30, 158),
	Size = UDim2.new(1, -60, 0, 110),
	BackgroundColor3 = C.PanelDark,
	ZIndex = 31,
	Parent = panel,
})
UI.Corner(eggBox, 14)
local eggIcon = UI.Make("Frame", {
	Name = "Egg",
	Position = UDim2.fromOffset(18, 12),
	Size = UDim2.fromOffset(66, 86),
	ZIndex = 32,
	Parent = eggBox,
})
UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = eggIcon })
UI.Stroke(eggIcon, 3)
local eggShine = UI.Make("Frame", { Name = "Shine", Position = UDim2.fromScale(0.22, 0.16), Size = UDim2.fromScale(0.22, 0.2), BackgroundColor3 = C.White, BackgroundTransparency = 0.35, ZIndex = 33, Parent = eggIcon })
UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = eggShine })
UI.Label({ Name = "YouGot", Position = UDim2.fromOffset(100, 14), Size = UDim2.new(1, -110, 0, 24), Text = "YOU GOT", TextColor3 = C.Grey, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 32, Parent = eggBox })
local eggName = UI.Label({ Name = "EggName", Position = UDim2.fromOffset(100, 40), Size = UDim2.new(1, -110, 0, 40), Text = "", TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 32, Parent = eggBox })
UI.TextStroke(eggName, 2)
local eggNote = UI.Label({ Name = "Note", Position = UDim2.fromOffset(100, 80), Size = UDim2.new(1, -110, 0, 20), Text = "", TextColor3 = C.Grey, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 32, Parent = eggBox })

local sheetsText = UI.Label({ Name = "Sheets", Position = UDim2.fromOffset(20, 276), Size = UDim2.new(1, -40, 0, 40), Text = "", TextColor3 = C.Green, ZIndex = 31, Parent = panel })
UI.TextStroke(sheetsText, 2)

local continueButton = UI.Button({
	Name = "Continue",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -18),
	Size = UDim2.fromOffset(220, 56),
	Text = "Continue",
	Color = C.Green,
	ZIndex = 32,
	Parent = panel,
}, function()
	Results.Close()
end)

local shownAt = 0
function Results.Close()
	if not panel.Visible then
		return
	end
	panel.Visible = false
	UI.Deselect()
	if Results.OnClose then
		Results.OnClose()
	end
end

function Results.Show(result)
	local grade = Config.Grades[#Config.Grades]
	for _, g in Config.Grades do
		if g.Name == result.Grade then
			grade = g
		end
	end
	gradeText.Text = grade.Name
	gradeText.TextColor3 = grade.Color
	distanceText.Text = UI.Studs(result.Distance) .. " studs"
	recordText.Visible = result.NewRecord == true
	local zones = Config.Worlds[result.World or 1].Zones
	local zone = zones[result.Zone] or zones[1]
	eggIcon.BackgroundColor3 = zone.Color
	eggBox.BackgroundColor3 = zone.Color:Lerp(Color3.new(1, 1, 1), 0.7)
	eggName.Text = result.Egg
	eggName.TextColor3 = zone.Color
	eggNote.Text = "Hatch it in MY EGGS for a pet!"
	eggNote.TextColor3 = C.Grey
	local hatched = result.Hatched
	if hatched and hatched.Name then
		local pet = Config.Pet(hatched.Name)
		eggNote.Text = "Auto hatched: " .. (hatched.Gold and "Golden " or "") .. hatched.Name .. (hatched.New and " (NEW!)" or "")
		eggNote.TextColor3 = pet and Config.Rarities[pet.Rarity] or C.Green
		if pet and (pet.Rarity == "Legendary" or pet.Rarity == "Secret") then
			UI.Sound("Rare")
		end
	elseif hatched and hatched.Error then
		eggNote.Text = hatched.Error
		eggNote.TextColor3 = C.Red
	end
	sheetsText.Text = "+" .. UI.Short(result.Sheets) .. " Sheets" .. ((result.PetBoost or 1) > 1.001 and string.format("  (pets x%.1f)", result.PetBoost) or "")
	UI.PopIn(panel)
	UI.Sound("Egg", result.NewRecord and 1.1 or 1)
	if result.NewRecord then
		recordText.TextColor3 = C.Gold
		task.spawn(function()
			for i = 1, 6 do
				recordText.TextColor3 = i % 2 == 0 and C.Gold or C.Orange
				task.wait(0.15)
			end
		end)
	end
	UI.Select(continueButton)
	-- Auto Roll: close by itself so the next launch can go
	if result.Auto then
		shownAt += 1
		local mine = shownAt
		task.delay(1.6, function()
			if shownAt == mine then
				Results.Close()
			end
		end)
	end
end

function Results.IsOpen()
	return panel.Visible
end

Net.Result.OnClientEvent:Connect(Results.Show)

return Results
