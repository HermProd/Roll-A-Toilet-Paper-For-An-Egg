-- The launch: stand on a pad -> the timing meter starts -> stop it -> the roll goes.
--
-- Fair play: the server times the meter itself. The player's game says how long it waited before pressing;
-- the server only accepts that if it fits the time the server measured (allowing for the player's ping),
-- otherwise it uses its own time. The server then works out the whole run with RollSim (the same code every
-- player's screen uses to draw it), so the distance, egg and Sheets are always decided here.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local RollSim = require(ReplicatedStorage.Shared.RollSim)
local Remotes = require(script.Parent.Remotes)
local PlayerData = require(script.Parent.PlayerData)
local Rewards = require(script.Parent.Rewards)
local Pets = require(script.Parent.Pets)

local Launch = {}

local pads = {} -- [i] = { Lane, Stand, Prompt, Display, Owner, State = nil | "Charging" | "Rolling" }
local active = {} -- [player] = { Pad, State, ChargeStart, Token }
local map = nil

local START_DELAY = 0.15 -- the roll starts this long after the server decides it (time to reach everyone)

local function autoRolling(data)
	return data ~= nil and data.Settings.AutoRoll == true and PlayerData.AutoUnlocked(data)
end

local function gradeNamed(name)
	for _, g in Config.Grades do
		if g.Name == name then
			return g
		end
	end
	return Config.Grades[#Config.Grades]
end

local scheduleAuto -- (below)

local function freeze(player, frozen)
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	if frozen then
		humanoid:SetAttribute("TPWalk", humanoid:GetAttribute("TPWalk") or humanoid.WalkSpeed)
		humanoid.WalkSpeed = 0
		humanoid.JumpHeight = 0
		humanoid.JumpPower = 0
	else
		humanoid.WalkSpeed = humanoid:GetAttribute("TPWalk") or 16
		humanoid:SetAttribute("TPWalk", nil)
		humanoid.JumpHeight = 7.2
		humanoid.JumpPower = 50
	end
end

local function freePad(index, owner)
	local pad = pads[index]
	if not pad or pad.Owner ~= owner then
		return
	end
	pad.Owner = nil
	pad.State = nil
	pad.Prompt.Enabled = true
	if map then
		map.SetDisplayVisible(index, true)
	end
end

-- Stops a meter that's running (they left, it timed out, or they cancelled)
local function cancel(player)
	local a = active[player]
	if not a or a.State ~= "Charging" then
		return
	end
	active[player] = nil
	freePad(a.Pad, player)
	freeze(player, false)
	if player.Parent then
		Remotes.Charge:FireClient(player, nil)
	end
end

function Launch.StartCharge(player, index, teleport)
	local pad = pads[index]
	local data = PlayerData.Get(player)
	if not pad or not data then
		return
	end
	if active[player] then
		return -- already launching or still rolling
	end
	if pad.Owner then
		Remotes.Toast:FireClient(player, "That pad is busy, try another one!")
		return
	end
	local world = Config.Worlds[pad.World or 1]
	if data.Rebirths < world.Rebirths then
		Remotes.Toast:FireClient(player, string.format("%s unlocks at %d rebirths!", world.Name, world.Rebirths))
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or (not teleport and (root.Position - pad.Stand.Position).Magnitude > 16) then
		return
	end
	pad.Owner = player
	pad.State = "Charging"
	pad.Prompt.Enabled = false
	local token = {}
	active[player] = { Pad = index, State = "Charging", ChargeStart = os.clock(), Token = token }
	-- stand them on the pad, facing the track
	character:PivotTo(pad.Stand)
	freeze(player, true)
	local auto = autoRolling(data)
	Remotes.Charge:FireClient(player, { Pad = index, Lane = pad.Lane, World = pad.World or 1, Auto = auto })
	if auto then
		scheduleAuto(player, token)
	end
	task.delay(Config.MeterTimeout, function()
		local a = active[player]
		if a and a.Token == token and a.State == "Charging" then
			cancel(player)
		end
	end)
end

-- How long the meter really ran: the player's own number if it's believable, otherwise the server's
function Launch.MeterTime(serverElapsed, clientElapsed, ping)
	if type(clientElapsed) ~= "number" or clientElapsed ~= clientElapsed then
		return serverElapsed, false
	end
	-- They pressed, then it took their ping to reach us, so their time is a bit less than ours.
	-- It can't be more than ours, and only so much less.
	local slack = math.clamp((ping or 0) * 2, 0, 0.6) + 0.12
	if clientElapsed <= serverElapsed + 0.03 and clientElapsed >= serverElapsed - slack then
		return clientElapsed, true
	end
	return serverElapsed, false
end

function Launch.Speed(grade, speedMultiplier)
	return Config.LaunchSpeed * grade.Power * speedMultiplier
end

local function award(player, a, run, grade)
	active[player] = nil
	freePad(a.Pad, player)
	local data = PlayerData.Get(player)
	if not data or not player.Parent then
		return
	end
	local w = a.World or 1
	local distance = math.floor(run.Distance * 10) / 10
	local zoneIndex, zone = Config.ZoneAt(distance, w)
	local stats = PlayerData.Stats(data, w)
	local petBoost = stats.PetBoost
	local sheets = math.floor((distance * Config.SheetsPerStud + (Config.GradeBonus[grade.Name] or 0)) * stats.Sheets)
	local best = PlayerData.WorldBest(data, w)
	local newRecord = distance > best
	data.Sheets += sheets
	data.Launches += 1
	data.TotalDistance += distance
	if grade.Name == "PERFECT!" then
		data.Perfects += 1
	end
	if newRecord then
		if w == 1 then
			data.Best = distance
		else
			data.Bests[tostring(w)] = distance
		end
		best = distance
	end
	data.Eggs[zone.Egg] = (data.Eggs[zone.Egg] or 0) + 1
	-- Auto Hatch: open it right away
	local hatched = nil
	if data.Settings.AutoHatch and PlayerData.AutoUnlocked(data) then
		local h = Pets.Hatch(player, zone.Egg, 1)
		if h.Ok then
			hatched = h.Pets[1]
			for _, note in h.Notes do
				Remotes.Toast:FireClient(player, note)
			end
		else
			hatched = { Error = h.Error or "Couldn't hatch" }
		end
	end
	PlayerData.Send(player)
	Rewards.CheckAchievements(player)
	-- Auto Roll: go again from the same pad (if they're still standing there)
	if autoRolling(data) then
		task.delay(Config.Auto.Again, function()
			local d = PlayerData.Get(player)
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local pad = pads[a.Pad]
			if autoRolling(d) and not active[player] and root and pad and (root.Position - pad.Stand.Position).Magnitude <= 16 then
				Launch.StartCharge(player, a.Pad)
			end
		end)
	end
	Remotes.Result:FireClient(player, {
		Distance = distance,
		Grade = grade.Name,
		NewRecord = newRecord,
		Best = best,
		World = w,
		Egg = zone.Egg,
		Zone = zoneIndex,
		Sheets = sheets,
		PetBoost = petBoost,
		Multiplier = stats.Sheets,
		Hatched = hatched,
		Auto = autoRolling(data),
	})
end

function Launch.Release(player, clientElapsed)
	local a = active[player]
	if not a or a.State ~= "Charging" then
		return { Ok = false }
	end
	local data = PlayerData.Get(player)
	if not data then
		return { Ok = false }
	end
	local serverElapsed = os.clock() - a.ChargeStart
	local ping = 0
	pcall(function()
		ping = player:GetNetworkPing()
	end)
	local t = Launch.MeterTime(serverElapsed, clientElapsed, ping)
	if t < 0.2 then
		return { Ok = false } -- (too early: a stray tap from walking onto the pad)
	end
	local position = Config.MeterPosition(t)
	local grade = Config.Grade(math.abs(position - 0.5))
	return Launch.Go(player, a, data, grade, position)
end

-- Sends the roll (after a press, or by Auto Roll)
function Launch.Go(player, a, data, grade, position)
	local pad = pads[a.Pad]
	a.World = pad.World or 1
	local stats = PlayerData.Stats(data, a.World)
	local speed = Launch.Speed(grade, stats.SpeedMultiplier)
	local paper = stats.PaperLength
	local run = RollSim.Run(RollSim.Options(Config, speed, paper))

	a.State = "Rolling"
	pad.State = "Rolling"
	freeze(player, false)
	if map then
		map.SetDisplayVisible(a.Pad, false)
	end
	Remotes.Roll:FireAllClients({
		UserId = player.UserId,
		Pad = a.Pad,
		Lane = pad.Lane,
		World = a.World,
		Speed = speed,
		PaperLength = paper,
		PaperType = data.Paper,
		Grade = grade.Name,
		Distance = run.Distance,
		Start = workspace:GetServerTimeNow() + START_DELAY,
	})
	task.delay(START_DELAY + run.Duration + 0.1, award, player, a, run, grade)
	return { Ok = true, Grade = grade.Name, Position = position }
end

-- Auto Roll: if the meter is still going after a moment, launch it for them
scheduleAuto = function(player, token)
	task.delay(Config.Auto.Wait, function()
		local a = active[player]
		local data = PlayerData.Get(player)
		if not a or a.Token ~= token or a.State ~= "Charging" or not autoRolling(data) then
			return
		end
		local grade = gradeNamed(data.Passes.SmartAuto and Config.Auto.SmartGrade or Config.Auto.Grade)
		local result = Launch.Go(player, a, data, grade, 0.5 + grade.Within * 0.8)
		if result.Ok then
			Remotes.Charge:FireClient(player, { Released = true, Grade = grade.Name, Position = result.Position })
		end
	end)
end

-- Auto Roll was just turned on: finish a meter that's already running
function Launch.AutoNow(player)
	local a = active[player]
	if a and a.State == "Charging" then
		scheduleAuto(player, a.Token)
	end
end

-- The LAUNCH button: take the nearest free pad in the world they're in
function Launch.QuickLaunch(player)
	local data = PlayerData.Get(player)
	if not data then
		return { Ok = false }
	end
	if active[player] then
		return { Ok = false, Error = "Wait for your roll to stop first!" }
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return { Ok = false }
	end
	local best, bestDistance = nil, math.huge
	for index, pad in pads do
		if (pad.World or 1) == data.World and not pad.Owner then
			local d = (root.Position - pad.Stand.Position).Magnitude
			if not best or d < bestDistance then
				best, bestDistance = index, d
			end
		end
	end
	if not best then
		return { Ok = false, Error = "All pads are busy, try again in a moment!" }
	end
	Launch.StartCharge(player, best, true)
	return { Ok = active[player] ~= nil }
end

function Launch.Cancel(player)
	cancel(player)
	return { Ok = true }
end

function Launch.IsBusy(player)
	return active[player] ~= nil
end

function Launch.Init(mapModule, padList)
	map = mapModule
	pads = padList
	for index, pad in pads do
		pad.Prompt.Triggered:Connect(function(player)
			Launch.StartCharge(player, index)
		end)
	end
	Players.PlayerRemoving:Connect(function(player)
		local a = active[player]
		if a then
			active[player] = nil
			freePad(a.Pad, player) -- (a roll already on its way still finishes on everyone's screens)
		end
	end)
end

return Launch
