-- ROLL A TOILET PAPER FOR AN EGG: all the numbers that tune the game. Both the server and players' screens
-- read this file. Change values here to rebalance (distances are in studs).
local Config = {
	GameName = "ROLL A TOILET PAPER FOR AN EGG",
	SaveKey = "TPEgg_v1", -- DataStore name (change it to wipe everyone's progress)

	-- ===== The launch meter =====
	-- The marker slides left-right-left at a steady speed (one full sweep = MeterPeriod seconds), so it's
	-- pure timing skill: stop it in the middle. Grades by how far from the middle you stopped it (0 = dead
	-- centre, 0.5 = the edge). Power = how hard that grade launches.
	MeterPeriod = 1.5,
	MeterTimeout = 12, -- seconds before an untouched meter gives up
	Grades = {
		{ Name = "PERFECT!", Within = 0.035, Power = 1.0, Color = Color3.fromRGB(60, 230, 90) },
		{ Name = "Excellent", Within = 0.08, Power = 0.88, Color = Color3.fromRGB(160, 235, 60) },
		{ Name = "Great", Within = 0.15, Power = 0.75, Color = Color3.fromRGB(250, 215, 50) },
		{ Name = "Good", Within = 0.25, Power = 0.6, Color = Color3.fromRGB(255, 160, 40) },
		{ Name = "Weak", Within = 0.51, Power = 0.4, Color = Color3.fromRGB(240, 70, 60) },
	},

	-- ===== The roll's physics (see RollSim.luau) =====
	-- Launch speed = LaunchSpeed x grade power x strength multiplier (studs per second).
	-- While rolling it slows by Friction + Drag x speed every second. Rolling lays paper on the track, so a
	-- roll with PaperLength studs of paper can roll that far before it's just the cardboard tube, which then
	-- scrapes to a stop quickly (TubeFriction, TubeDrag).
	LaunchSpeed = 55,
	Friction = 4,
	Drag = 0.25,
	TubeFriction = 10,
	TubeDrag = 1.2,
	PaperLength = 90,
	RollRadius = 3, -- a full roll (studs); it shrinks to the tube as the paper runs out
	TubeRadius = 0.8,
	RollWidth = 4,

	-- ===== Upgrades (bought with Sheets) =====
	-- Each level adds PerLevel to the multiplier (level 1 = x1). Price = BaseCost x Growth^(level-1).
	--   Strength: launch speed x multiplier.  Endurance: paper on the roll x multiplier (it rolls longer
	--   before it's just the tube, and the roll looks bigger).
	-- Tuned (with tools/sim) so a player who keeps upgrading reaches: Bathroom on launch 2, Golden ~1 min,
	-- Rainbow ~3 min, Diamond ~7 min, Secret ~1 hour (more ways to get stronger come with pets and rebirths).
	Upgrades = {
		{ Id = "Strength", Name = "STRENGTH", About = "Throw your roll harder so it goes faster.", PerLevel = 0.35, BaseCost = 20, Growth = 1.13, Max = 200, Color = Color3.fromRGB(240, 80, 80) },
		{ Id = "Endurance", Name = "ENDURANCE", About = "More paper on your roll, so it rolls longer.", PerLevel = 0.35, BaseCost = 25, Growth = 1.14, Max = 200, Color = Color3.fromRGB(60, 140, 255) },
	},

	-- ===== Sheets (money) =====
	-- Every run pays SheetsPerStud per stud rolled, plus a bonus for the launch grade.
	SheetsPerStud = 0.3,
	GradeBonus = { ["PERFECT!"] = 10, Excellent = 5, Great = 2, Good = 0, Weak = 0 },
	StartingSheets = 0,

	-- ===== Egg zones along the track (World 1: The Bathroom) =====
	-- Where the roll stops decides the egg. From = start of the zone in studs from the launch line.
	Zones = {
		{ Egg = "Basic Egg", From = 0, Color = Color3.fromRGB(235, 240, 250), Accent = Color3.fromRGB(150, 170, 200) },
		{ Egg = "Bathroom Egg", From = 100, Color = Color3.fromRGB(120, 200, 255), Accent = Color3.fromRGB(40, 130, 230) },
		{ Egg = "Golden Egg", From = 250, Color = Color3.fromRGB(255, 215, 80), Accent = Color3.fromRGB(230, 160, 20) },
		{ Egg = "Rainbow Egg", From = 500, Color = Color3.fromRGB(255, 120, 200), Accent = Color3.fromRGB(150, 90, 255) },
		{ Egg = "Diamond Egg", From = 1000, Color = Color3.fromRGB(140, 240, 255), Accent = Color3.fromRGB(60, 200, 240) },
		{ Egg = "Secret Egg", From = 2000, Color = Color3.fromRGB(70, 40, 110), Accent = Color3.fromRGB(200, 60, 255) },
	},
	TrackLength = 2600, -- studs of track after the launch line (a roll can't go past the end wall)
	-- Where things are in the world: rolls start on the launch line at Z = LaunchZ and roll toward +Z,
	-- each launch pad has its own lane (X), and the track floor's top is at FloorY.
	Track = { LaunchZ = 60, FloorY = 0.5, Width = 56, Lanes = { -21, -7, 7, 21 } },

	-- Built-in Roblox sounds for now. For nicer ones, find sounds in the Creator Store (Toolbox > Audio)
	-- and paste their IDs here like "rbxassetid://123456".
	Sounds = {
		Click = { Id = "rbxasset://sounds/clickfast.wav", Volume = 0.35, Pitch = 1.1 },
		MeterTick = { Id = "rbxasset://sounds/clickfast.wav", Volume = 0.15, Pitch = 1.6 },
		Launch = { Id = "rbxasset://sounds/swoosh.wav", Volume = 0.8, Pitch = 0.8 },
		Perfect = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.7, Pitch = 1.5 },
		Grade = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.5, Pitch = 1 },
		Rolling = { Id = "rbxasset://sounds/swoosh.wav", Volume = 0.25, Pitch = 0.45 },
		Zone = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.6, Pitch = 1.2 },
		Egg = { Id = "rbxasset://sounds/victory.wav", Volume = 0.6, Pitch = 1 },
		Upgrade = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.5, Pitch = 1.3 },
	},
}

function Config.Grade(offset) -- offset = 0..0.5 from the middle of the meter
	for _, grade in Config.Grades do
		if offset <= grade.Within then
			return grade
		end
	end
	return Config.Grades[#Config.Grades]
end

-- Where the meter marker is (0..1) after `t` seconds: a steady back-and-forth
function Config.MeterPosition(t)
	local phase = (t / Config.MeterPeriod) % 1
	return phase < 0.5 and phase * 2 or (1 - phase) * 2
end

function Config.Upgrade(id)
	for _, upgrade in Config.Upgrades do
		if upgrade.Id == id then
			return upgrade
		end
	end
	return nil
end

function Config.UpgradeMultiplier(id, level)
	return 1 + Config.Upgrade(id).PerLevel * (level - 1)
end

function Config.UpgradeCost(id, level) -- cost to go from `level` to `level + 1`
	local upgrade = Config.Upgrade(id)
	return math.floor(upgrade.BaseCost * upgrade.Growth ^ (level - 1) + 0.5)
end

-- How much paper a roll has, and how big it looks (more paper = a bigger roll, up to 2x)
function Config.PaperFor(enduranceLevel)
	return Config.PaperLength * Config.UpgradeMultiplier("Endurance", enduranceLevel)
end
function Config.RollScaleFor(paperLength)
	return math.clamp(math.sqrt(paperLength / Config.PaperLength), 1, 2)
end

-- The egg zone a distance lands in (index, zone)
function Config.ZoneAt(distance)
	local index = 1
	for i, zone in Config.Zones do
		if distance >= zone.From then
			index = i
		end
	end
	return index, Config.Zones[index]
end

return Config
