-- The AUTO button (top right, under WORLDS) and its menu: Auto Roll and Auto Hatch.
-- The server does the real work (Launch.luau); this just shows the switches.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local UI = require(script.Parent.UI)
local Net = require(script.Parent.Net)
local Menus = require(script.Parent.Menus)

local C = UI.Colors
local Auto = {}

local function toast(text)
	if Menus.Toast then
		Menus.Toast(text)
	end
end

local panel = Menus.MakePanel("Auto", "AUTO", C.Blue)
panel.Size = UDim2.fromOffset(500, 430)
local lockText = UI.Label({ Name = "Lock", Position = UDim2.fromOffset(20, 66), Size = UDim2.new(1, -40, 0, 30), Text = "", TextColor3 = C.Red, ZIndex = 26, Parent = panel })
UI.TextStroke(lockText, 1)

local switches = {}
local function switch(y, key, title, about)
	local card = UI.Make("Frame", { Name = key .. "Card", Position = UDim2.fromOffset(20, y), Size = UDim2.new(1, -40, 0, 120), BackgroundColor3 = C.PanelDark, ZIndex = 26, Parent = panel })
	UI.Corner(card, 14)
	local t = UI.Label({ Name = "Title", Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -170, 0, 34), Text = title, TextColor3 = C.Blue, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 27, Parent = card })
	UI.TextStroke(t, 2)
	UI.Label({ Name = "About", Position = UDim2.fromOffset(14, 44), Size = UDim2.new(1, -170, 0, 66), Text = about, TextColor3 = C.Ink, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 27, Parent = card })
	local button
	button = UI.Button({ Name = key, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(130, 60), Text = "OFF", Color = C.Grey, ZIndex = 28, Parent = card }, function()
		local data = Net.Data
		if not (data and data.AutoUnlocked) then
			UI.Shake(button)
			toast("AUTO unlocks at " .. Config.Auto.Rebirths .. " rebirth (or with the Smart Auto pass)!")
			return
		end
		local on = data.Settings and data.Settings[key]
		local result = Net.Ask("Setting", key, not on)
		if result.Ok then
			UI.Sound("Click")
			if key == "AutoRoll" and not on then
				toast("Auto Roll ON: stand on a pad and launch once!")
			end
		elseif result.Error then
			toast(result.Error)
		end
	end)
	switches[key] = button
	return button
end
Menus.Panels.Auto.Focus = switch(104, "AutoRoll", "AUTO ROLL", "Launch once from a pad and it keeps launching by itself (" .. Config.Auto.Grade .. " power). Press yourself for a better hit!")
switch(234, "AutoHatch", "AUTO HATCH", "Eggs you win hatch right away. Turn it off to watch the hatch show.")
UI.Label({ Name = "Pass", Position = UDim2.fromOffset(20, 364), Size = UDim2.new(1, -40, 0, 50), Text = "Smart Auto pass (SHOP): AUTO right away, and auto launches hit " .. string.upper(Config.Auto.SmartGrade) .. "!", TextColor3 = C.Grey, TextWrapped = true, ZIndex = 26, Parent = panel })

local autoButton, autoLabel = UI.IconButton({
	Name = "AutoButton",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -16, 0, 140),
	Size = UDim2.fromOffset(190, 50),
	Color = C.Grey,
	Parent = UI.Root,
}, "🔁", "Auto", function()
	Menus.Open("Auto")
end)

UI.Hideable(autoButton, "Right")
UI.Shine(autoButton)

local function refresh(data)
	if not data then
		return
	end
	local unlocked = data.AutoUnlocked == true
	local s = data.Settings or {}
	lockText.Text = unlocked and "" or ("LOCKED: rebirth " .. Config.Auto.Rebirths .. " time to unlock AUTO!")
	for key, button in switches do
		local on = unlocked and s[key] == true
		button.Text = unlocked and (on and "ON" or "OFF") or "LOCKED"
		button.BackgroundColor3 = on and C.Green or C.Grey
	end
	local any = unlocked and (s.AutoRoll or s.AutoHatch)
	autoLabel.Text = any and "Auto: ON" or "Auto"
	autoButton.BackgroundColor3 = any and C.Green or (unlocked and C.Blue or C.Grey)
end
Menus.Refreshers.Auto = refresh
Net.ProfileChanged.Event:Connect(refresh)
refresh(Net.Data)

return Auto
