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
	-- Tuned with tools/sim/balance.luau (a pretend player who plays well, with pets, paper and rebirths):
	-- Golden egg ~2 min, Diamond ~9 min, 1st rebirth ~23 min, Secret egg ~30 min, Radioactive paper
	-- ~1h20, Alien paper ~3h, Cosmic paper 8h+. Real players are slower.
	Upgrades = {
		{ Id = "Strength", Name = "STRENGTH", About = "Throw your roll harder so it goes faster.", PerLevel = 0.35, BaseCost = 20, Growth = 1.22, Max = 200, Color = Color3.fromRGB(240, 80, 80) },
		{ Id = "Endurance", Name = "ENDURANCE", About = "More paper on your roll, so it rolls longer.", PerLevel = 0.35, BaseCost = 25, Growth = 1.23, Max = 200, Color = Color3.fromRGB(60, 140, 255) },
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

	-- ===== Worlds =====
	-- Each world has its own track (built WorldSpacing studs to the side of the last one) with its own
	-- egg zones. Rolling is harder there (launch speed and paper are divided by Difficulty) but every Sheet
	-- is worth more (Sheets multiplier). Unlock a world by reaching that many rebirths.
	-- World 1's zones are the Zones list above.
	WorldSpacing = 400,
	Worlds = {
		{ Name = "The Backyard", Rebirths = 0, Difficulty = 1, Sheets = 1, Theme = "Park",
			Ground = Color3.fromRGB(225, 235, 245), Wall = Color3.fromRGB(175, 215, 240) },
		{ Name = "The Mansion", Rebirths = 3, Difficulty = 3, Sheets = 3, Theme = "Mansion",
			Ground = Color3.fromRGB(120, 70, 45), Wall = Color3.fromRGB(110, 30, 45),
			Zones = {
				{ Egg = "Mansion Egg", From = 0, Color = Color3.fromRGB(170, 40, 60), Accent = Color3.fromRGB(255, 200, 60) },
				{ Egg = "Chandelier Egg", From = 700, Color = Color3.fromRGB(200, 240, 255), Accent = Color3.fromRGB(255, 220, 120) },
				{ Egg = "Royal Egg", From = 1800, Color = Color3.fromRGB(120, 50, 170), Accent = Color3.fromRGB(255, 210, 60) },
			} },
		{ Name = "The Sewer", Rebirths = 6, Difficulty = 8, Sheets = 10, Theme = "Sewer",
			Ground = Color3.fromRGB(70, 80, 60), Wall = Color3.fromRGB(90, 95, 85),
			Zones = {
				{ Egg = "Sewer Egg", From = 0, Color = Color3.fromRGB(120, 125, 110), Accent = Color3.fromRGB(150, 200, 70) },
				{ Egg = "Slime Egg", From = 700, Color = Color3.fromRGB(110, 230, 90), Accent = Color3.fromRGB(40, 150, 50) },
				{ Egg = "Toxic Egg", From = 1800, Color = Color3.fromRGB(190, 255, 50), Accent = Color3.fromRGB(110, 60, 160) },
			} },
		{ Name = "Space Bathroom", Rebirths = 10, Difficulty = 24, Sheets = 40, Theme = "Space",
			Ground = Color3.fromRGB(30, 30, 50), Wall = Color3.fromRGB(20, 15, 40),
			Zones = {
				{ Egg = "Rocket Egg", From = 0, Color = Color3.fromRGB(230, 235, 250), Accent = Color3.fromRGB(255, 120, 40) },
				{ Egg = "Galaxy Egg", From = 700, Color = Color3.fromRGB(150, 80, 255), Accent = Color3.fromRGB(80, 220, 255) },
				{ Egg = "Black Hole Egg", From = 1800, Color = Color3.fromRGB(40, 25, 60), Accent = Color3.fromRGB(200, 80, 255) },
			} },
	},

	-- ===== Paper types (bought once with Sheets, kept forever, even after rebirth) =====
	-- Equip one at a time. Speed/Paper multiply launch speed and how much paper is on the roll, Sheets
	-- multiplies money, Luck makes rarer pets more likely when hatching (x2 luck = about twice the chance of the rarest pet).
	-- Look = how the roll is drawn (Color, Material, Neon glow, Rainbow = color cycling).
	PaperTypes = {
		{ Name = "Basic White", Cost = 0, Speed = 1, Paper = 1, Sheets = 1, Luck = 1, Color = Color3.fromRGB(250, 250, 248) },
		{ Name = "Golden", Cost = 2500, Speed = 1.15, Paper = 1.15, Sheets = 1.25, Luck = 1.1, Color = Color3.fromRGB(255, 210, 60), Material = "Metal" },
		{ Name = "Rainbow", Cost = 25000, Speed = 1.3, Paper = 1.3, Sheets = 1.6, Luck = 1.25, Color = Color3.fromRGB(255, 120, 200), Rainbow = true },
		{ Name = "Diamond", Cost = 250000, Speed = 1.5, Paper = 1.5, Sheets = 2.2, Luck = 1.4, Color = Color3.fromRGB(150, 240, 255), Material = "Glass" },
		{ Name = "Radioactive", Cost = 2500000, Speed = 1.75, Paper = 1.75, Sheets = 3, Luck = 1.6, Color = Color3.fromRGB(110, 255, 60), Neon = true },
		{ Name = "Alien", Cost = 25000000, Speed = 2, Paper = 2, Sheets = 4.5, Luck = 1.85, Color = Color3.fromRGB(60, 230, 170), Neon = true },
		{ Name = "Cosmic", Cost = 250000000, Speed = 2.4, Paper = 2.4, Sheets = 7, Luck = 2.2, Color = Color3.fromRGB(140, 70, 255), Neon = true },
		-- Secret: can't be bought. You get it by completing the whole Pet Index.
		{ Name = "Secret", Cost = -1, Speed = 3, Paper = 3, Sheets = 12, Luck = 3, Color = Color3.fromRGB(20, 10, 30), Neon = true, Secret = true },
	},

	-- ===== Rebirth =====
	-- Costs Sheets (RebirthBaseCost x RebirthGrowth^rebirths). Resets your Sheets and upgrades (keeps eggs,
	-- pets and paper types). Every rebirth: +RebirthSheets to your Sheets multiplier and
	-- +RebirthPower launch power, so you climb back faster each time.
	RebirthBaseCost = 25000,
	RebirthGrowth = 4,
	RebirthSheets = 0.5,
	RebirthPower = 0.3,

	-- ===== Pet index + golden pets =====
	-- Hatch every pet from an egg to complete its page: +IndexBonus Sheets each. Complete all -> Secret paper.
	IndexBonus = 0.1,
	CombineCount = 5, -- 5 of the same pet -> 1 golden one
	GoldBoost = 2.5, -- a golden pet's extra boost is 2.5x (a x1.4 pet becomes x2)
	GoldChance = 0.01, -- 1% chance a hatched pet is golden straight away

	-- ===== Pets =====
	-- Hatch an egg to get one of its pets. Chance = % (each egg's chances add up to 100).
	-- Equipped pets multiply the Sheets you earn: Sheets x (1 + each pet's (Boost - 1)).
	-- Shape = how it looks: "Roll" (a little toilet paper roll), "Duck", "Blob", "Bear", "Cube".
	PetSlots = 3, -- how many pets can be equipped at once
	MaxPets = 60, -- how many pets you can keep
	Rarities = {
		Common = Color3.fromRGB(190, 195, 205),
		Uncommon = Color3.fromRGB(90, 210, 110),
		Rare = Color3.fromRGB(70, 150, 255),
		Epic = Color3.fromRGB(170, 90, 255),
		Legendary = Color3.fromRGB(255, 190, 40),
		Secret = Color3.fromRGB(255, 60, 120),
	},
	Pets = {
		-- Basic Egg
		{ Name = "Toilet Paper Baby", Egg = "Basic Egg", Chance = 60, Boost = 1.05, Rarity = "Common", Shape = "Roll", Color = Color3.fromRGB(250, 250, 248), Accent = Color3.fromRGB(255, 170, 200) },
		{ Name = "Soap Bubble", Egg = "Basic Egg", Chance = 30, Boost = 1.1, Rarity = "Common", Shape = "Blob", Color = Color3.fromRGB(190, 230, 255), Accent = Color3.fromRGB(255, 255, 255) },
		{ Name = "Rubber Ducky", Egg = "Basic Egg", Chance = 9, Boost = 1.2, Rarity = "Uncommon", Shape = "Duck", Color = Color3.fromRGB(255, 215, 40), Accent = Color3.fromRGB(255, 130, 30) },
		{ Name = "Plunger Pup", Egg = "Basic Egg", Chance = 1, Boost = 1.5, Rarity = "Rare", Shape = "Bear", Color = Color3.fromRGB(200, 60, 60), Accent = Color3.fromRGB(120, 80, 50) },
		-- Bathroom Egg
		{ Name = "Sponge Buddy", Egg = "Bathroom Egg", Chance = 55, Boost = 1.15, Rarity = "Common", Shape = "Cube", Color = Color3.fromRGB(255, 225, 80), Accent = Color3.fromRGB(80, 190, 90) },
		{ Name = "Toothbrush Bunny", Egg = "Bathroom Egg", Chance = 30, Boost = 1.25, Rarity = "Uncommon", Shape = "Bear", Color = Color3.fromRGB(120, 200, 255), Accent = Color3.fromRGB(255, 255, 255) },
		{ Name = "Shower Cat", Egg = "Bathroom Egg", Chance = 13, Boost = 1.4, Rarity = "Rare", Shape = "Bear", Color = Color3.fromRGB(160, 160, 175), Accent = Color3.fromRGB(90, 190, 255) },
		{ Name = "Bubble Bath Bear", Egg = "Bathroom Egg", Chance = 2, Boost = 1.8, Rarity = "Epic", Shape = "Bear", Color = Color3.fromRGB(255, 180, 220), Accent = Color3.fromRGB(220, 240, 255) },
		-- Golden Egg
		{ Name = "Golden Duck", Egg = "Golden Egg", Chance = 55, Boost = 1.3, Rarity = "Uncommon", Shape = "Duck", Color = Color3.fromRGB(255, 200, 50), Accent = Color3.fromRGB(255, 240, 160) },
		{ Name = "Golden Roll Pup", Egg = "Golden Egg", Chance = 30, Boost = 1.5, Rarity = "Rare", Shape = "Roll", Color = Color3.fromRGB(255, 210, 70), Accent = Color3.fromRGB(200, 140, 20) },
		{ Name = "Gilded Faucet Fox", Egg = "Golden Egg", Chance = 13, Boost = 1.8, Rarity = "Epic", Shape = "Bear", Color = Color3.fromRGB(255, 160, 40), Accent = Color3.fromRGB(255, 230, 120) },
		{ Name = "King Flush", Egg = "Golden Egg", Chance = 2, Boost = 2.5, Rarity = "Legendary", Shape = "Cube", Color = Color3.fromRGB(255, 220, 90), Accent = Color3.fromRGB(230, 60, 60) },
		-- Rainbow Egg
		{ Name = "Rainbow Soap Slime", Egg = "Rainbow Egg", Chance = 55, Boost = 1.6, Rarity = "Rare", Shape = "Blob", Color = Color3.fromRGB(255, 120, 200), Accent = Color3.fromRGB(120, 220, 255) },
		{ Name = "Prism Plunger", Egg = "Rainbow Egg", Chance = 30, Boost = 2, Rarity = "Epic", Shape = "Cube", Color = Color3.fromRGB(150, 90, 255), Accent = Color3.fromRGB(255, 230, 80) },
		{ Name = "Rainbow Toilet Dragon", Egg = "Rainbow Egg", Chance = 13, Boost = 2.6, Rarity = "Legendary", Shape = "Duck", Color = Color3.fromRGB(90, 220, 150), Accent = Color3.fromRGB(255, 100, 180) },
		{ Name = "Unicorn of the Tub", Egg = "Rainbow Egg", Chance = 2, Boost = 3.5, Rarity = "Legendary", Shape = "Bear", Color = Color3.fromRGB(255, 245, 255), Accent = Color3.fromRGB(255, 120, 220) },
		-- Diamond Egg
		{ Name = "Diamond Duck", Egg = "Diamond Egg", Chance = 55, Boost = 2.2, Rarity = "Epic", Shape = "Duck", Color = Color3.fromRGB(150, 240, 255), Accent = Color3.fromRGB(255, 255, 255) },
		{ Name = "Crystal Sink Owl", Egg = "Diamond Egg", Chance = 30, Boost = 2.8, Rarity = "Epic", Shape = "Blob", Color = Color3.fromRGB(110, 210, 255), Accent = Color3.fromRGB(40, 120, 220) },
		{ Name = "Diamond Toilet Golem", Egg = "Diamond Egg", Chance = 13, Boost = 3.8, Rarity = "Legendary", Shape = "Cube", Color = Color3.fromRGB(170, 250, 255), Accent = Color3.fromRGB(60, 200, 240) },
		{ Name = "Supreme Bathroom Lord", Egg = "Diamond Egg", Chance = 2, Boost = 5.5, Rarity = "Legendary", Shape = "Roll", Color = Color3.fromRGB(200, 250, 255), Accent = Color3.fromRGB(255, 215, 60) },
		-- Secret Egg
		{ Name = "Shadow Roll", Egg = "Secret Egg", Chance = 60, Boost = 4, Rarity = "Legendary", Shape = "Roll", Color = Color3.fromRGB(60, 40, 90), Accent = Color3.fromRGB(200, 60, 255) },
		{ Name = "Void Plunger", Egg = "Secret Egg", Chance = 30, Boost = 6, Rarity = "Legendary", Shape = "Bear", Color = Color3.fromRGB(40, 20, 60), Accent = Color3.fromRGB(255, 60, 200) },
		{ Name = "Cosmic Toilet Titan", Egg = "Secret Egg", Chance = 9.5, Boost = 10, Rarity = "Secret", Shape = "Cube", Color = Color3.fromRGB(80, 60, 200), Accent = Color3.fromRGB(255, 255, 255) },
		{ Name = "The Golden Throne", Egg = "Secret Egg", Chance = 0.5, Boost = 25, Rarity = "Secret", Shape = "Roll", Color = Color3.fromRGB(255, 215, 0), Accent = Color3.fromRGB(255, 60, 120) },
		-- ===== World 2: The Mansion =====
		{ Name = "Butler Bunny", Egg = "Mansion Egg", Chance = 55, Boost = 3, Rarity = "Rare", Shape = "Bear", Color = Color3.fromRGB(245, 245, 245), Accent = Color3.fromRGB(30, 30, 35) },
		{ Name = "Velvet Cat", Egg = "Mansion Egg", Chance = 30, Boost = 3.6, Rarity = "Rare", Shape = "Bear", Color = Color3.fromRGB(140, 20, 40), Accent = Color3.fromRGB(255, 200, 60) },
		{ Name = "Golden Faucet", Egg = "Mansion Egg", Chance = 13, Boost = 4.5, Rarity = "Epic", Shape = "Cube", Color = Color3.fromRGB(255, 200, 60), Accent = Color3.fromRGB(255, 255, 255) },
		{ Name = "Marble Throne Pup", Egg = "Mansion Egg", Chance = 2, Boost = 7, Rarity = "Legendary", Shape = "Roll", Color = Color3.fromRGB(235, 230, 225), Accent = Color3.fromRGB(255, 200, 60) },
		{ Name = "Crystal Duck", Egg = "Chandelier Egg", Chance = 55, Boost = 4.5, Rarity = "Epic", Shape = "Duck", Color = Color3.fromRGB(200, 240, 255), Accent = Color3.fromRGB(255, 255, 255) },
		{ Name = "Candle Blob", Egg = "Chandelier Egg", Chance = 30, Boost = 5.5, Rarity = "Epic", Shape = "Blob", Color = Color3.fromRGB(255, 220, 150), Accent = Color3.fromRGB(255, 140, 40) },
		{ Name = "Chandelier Owl", Egg = "Chandelier Egg", Chance = 13, Boost = 7, Rarity = "Legendary", Shape = "Blob", Color = Color3.fromRGB(255, 235, 170), Accent = Color3.fromRGB(180, 230, 255) },
		{ Name = "Bling Bear", Egg = "Chandelier Egg", Chance = 2, Boost = 11, Rarity = "Legendary", Shape = "Bear", Color = Color3.fromRGB(255, 215, 80), Accent = Color3.fromRGB(150, 240, 255) },
		{ Name = "Royal Corgi", Egg = "Royal Egg", Chance = 55, Boost = 7, Rarity = "Legendary", Shape = "Bear", Color = Color3.fromRGB(240, 170, 90), Accent = Color3.fromRGB(255, 255, 255) },
		{ Name = "Crown Roll", Egg = "Royal Egg", Chance = 30, Boost = 9, Rarity = "Legendary", Shape = "Roll", Color = Color3.fromRGB(250, 250, 248), Accent = Color3.fromRGB(255, 200, 40) },
		{ Name = "Duke of Flush", Egg = "Royal Egg", Chance = 13, Boost = 13, Rarity = "Secret", Shape = "Cube", Color = Color3.fromRGB(110, 40, 160), Accent = Color3.fromRGB(255, 210, 60) },
		{ Name = "Emperor Plunger", Egg = "Royal Egg", Chance = 2, Boost = 22, Rarity = "Secret", Shape = "Duck", Color = Color3.fromRGB(150, 20, 30), Accent = Color3.fromRGB(255, 215, 0) },
		-- ===== World 3: The Sewer =====
		{ Name = "Pipe Rat", Egg = "Sewer Egg", Chance = 55, Boost = 10, Rarity = "Rare", Shape = "Bear", Color = Color3.fromRGB(130, 130, 140), Accent = Color3.fromRGB(255, 160, 180) },
		{ Name = "Sludge Blob", Egg = "Sewer Egg", Chance = 30, Boost = 12, Rarity = "Epic", Shape = "Blob", Color = Color3.fromRGB(110, 120, 60), Accent = Color3.fromRGB(160, 200, 60) },
		{ Name = "Grate Gator", Egg = "Sewer Egg", Chance = 13, Boost = 15, Rarity = "Epic", Shape = "Duck", Color = Color3.fromRGB(70, 140, 60), Accent = Color3.fromRGB(200, 230, 120) },
		{ Name = "Manhole Monster", Egg = "Sewer Egg", Chance = 2, Boost = 24, Rarity = "Legendary", Shape = "Cube", Color = Color3.fromRGB(80, 80, 90), Accent = Color3.fromRGB(255, 80, 80) },
		{ Name = "Slime Pup", Egg = "Slime Egg", Chance = 55, Boost = 15, Rarity = "Epic", Shape = "Bear", Color = Color3.fromRGB(120, 230, 80), Accent = Color3.fromRGB(40, 140, 40) },
		{ Name = "Goo Duck", Egg = "Slime Egg", Chance = 30, Boost = 18, Rarity = "Epic", Shape = "Duck", Color = Color3.fromRGB(150, 255, 120), Accent = Color3.fromRGB(60, 180, 60) },
		{ Name = "Drip Cube", Egg = "Slime Egg", Chance = 13, Boost = 24, Rarity = "Legendary", Shape = "Cube", Color = Color3.fromRGB(100, 220, 120), Accent = Color3.fromRGB(220, 255, 200) },
		{ Name = "Slime King", Egg = "Slime Egg", Chance = 2, Boost = 38, Rarity = "Legendary", Shape = "Blob", Color = Color3.fromRGB(90, 255, 90), Accent = Color3.fromRGB(255, 215, 0) },
		{ Name = "Toxic Roll", Egg = "Toxic Egg", Chance = 55, Boost = 24, Rarity = "Legendary", Shape = "Roll", Color = Color3.fromRGB(170, 255, 60), Accent = Color3.fromRGB(40, 60, 20) },
		{ Name = "Radioactive Rat", Egg = "Toxic Egg", Chance = 30, Boost = 30, Rarity = "Legendary", Shape = "Bear", Color = Color3.fromRGB(120, 255, 60), Accent = Color3.fromRGB(255, 240, 60) },
		{ Name = "Biohazard Blob", Egg = "Toxic Egg", Chance = 13, Boost = 45, Rarity = "Secret", Shape = "Blob", Color = Color3.fromRGB(200, 255, 40), Accent = Color3.fromRGB(30, 30, 30) },
		{ Name = "Sewer Kraken", Egg = "Toxic Egg", Chance = 2, Boost = 75, Rarity = "Secret", Shape = "Cube", Color = Color3.fromRGB(110, 60, 160), Accent = Color3.fromRGB(120, 255, 60) },
		-- ===== World 4: Space Bathroom =====
		{ Name = "Astro Duck", Egg = "Rocket Egg", Chance = 55, Boost = 35, Rarity = "Epic", Shape = "Duck", Color = Color3.fromRGB(240, 240, 255), Accent = Color3.fromRGB(255, 120, 40) },
		{ Name = "Moon Roll", Egg = "Rocket Egg", Chance = 30, Boost = 42, Rarity = "Epic", Shape = "Roll", Color = Color3.fromRGB(200, 200, 210), Accent = Color3.fromRGB(120, 120, 140) },
		{ Name = "Comet Pup", Egg = "Rocket Egg", Chance = 13, Boost = 55, Rarity = "Legendary", Shape = "Bear", Color = Color3.fromRGB(120, 200, 255), Accent = Color3.fromRGB(255, 255, 255) },
		{ Name = "UFO Cube", Egg = "Rocket Egg", Chance = 2, Boost = 85, Rarity = "Legendary", Shape = "Cube", Color = Color3.fromRGB(160, 170, 190), Accent = Color3.fromRGB(120, 255, 120) },
		{ Name = "Star Blob", Egg = "Galaxy Egg", Chance = 55, Boost = 55, Rarity = "Legendary", Shape = "Blob", Color = Color3.fromRGB(255, 240, 120), Accent = Color3.fromRGB(255, 255, 255) },
		{ Name = "Nebula Bear", Egg = "Galaxy Egg", Chance = 30, Boost = 68, Rarity = "Legendary", Shape = "Bear", Color = Color3.fromRGB(170, 90, 255), Accent = Color3.fromRGB(255, 120, 220) },
		{ Name = "Galaxy Roll", Egg = "Galaxy Egg", Chance = 13, Boost = 90, Rarity = "Secret", Shape = "Roll", Color = Color3.fromRGB(60, 40, 140), Accent = Color3.fromRGB(120, 220, 255) },
		{ Name = "Saturn Duck", Egg = "Galaxy Egg", Chance = 2, Boost = 140, Rarity = "Secret", Shape = "Duck", Color = Color3.fromRGB(255, 210, 140), Accent = Color3.fromRGB(200, 140, 80) },
		{ Name = "Void Cube", Egg = "Black Hole Egg", Chance = 55, Boost = 90, Rarity = "Legendary", Shape = "Cube", Color = Color3.fromRGB(25, 20, 35), Accent = Color3.fromRGB(170, 80, 255) },
		{ Name = "Quasar Bear", Egg = "Black Hole Egg", Chance = 30, Boost = 115, Rarity = "Secret", Shape = "Bear", Color = Color3.fromRGB(40, 40, 80), Accent = Color3.fromRGB(120, 240, 255) },
		{ Name = "Cosmic Plunger", Egg = "Black Hole Egg", Chance = 13, Boost = 170, Rarity = "Secret", Shape = "Duck", Color = Color3.fromRGB(90, 40, 200), Accent = Color3.fromRGB(255, 80, 220) },
		{ Name = "The Final Flush", Egg = "Black Hole Egg", Chance = 2, Boost = 300, Rarity = "Secret", Shape = "Roll", Color = Color3.fromRGB(10, 10, 15), Accent = Color3.fromRGB(255, 255, 255) },
	},

	-- ===== Boosts (timed, from daily rewards, codes and the shop) =====
	-- While a boost is active: Sheets x2 or Luck x2. Time stacks if you get more.
	Boosts = {
		Sheets = { Name = "2x Sheets", Multiplier = 2, Color = Color3.fromRGB(70, 200, 100) },
		Luck = { Name = "2x Luck", Multiplier = 2, Color = Color3.fromRGB(150, 90, 240) },
	},

	-- ===== Daily rewards: come back every day! Miss a day and the streak starts over. =====
	-- Sheets = that many launches' worth (it grows with your multiplier, so it's always worth it).
	DailyRewards = {
		{ Sheets = 40 },
		{ Eggs = { ["Bathroom Egg"] = 3 } },
		{ Boost = "Sheets", Minutes = 15 },
		{ Eggs = { ["Golden Egg"] = 3 } },
		{ Boost = "Luck", Minutes = 15 },
		{ Eggs = { ["Rainbow Egg"] = 3 } },
		{ Eggs = { ["Diamond Egg"] = 2 }, Sheets = 150 },
	},
	-- (a "launch's worth" of Sheets = SheetsPerLaunch x your Sheets multiplier)
	SheetsPerLaunch = 25,

	-- ===== Achievements (rewards are given right away) =====
	-- Stat = the saved number it counts (Launches, Perfects, Best, Hatched, Rebirths, TotalDistance).
	Achievements = {
		{ Id = "Launch1", Name = "First Roll", Stat = "Launches", Goal = 1, Reward = { Sheets = 5 } },
		{ Id = "Launch50", Name = "Roll Model", Stat = "Launches", Goal = 50, Reward = { Eggs = { ["Golden Egg"] = 1 } } },
		{ Id = "Launch500", Name = "Professional Roller", Stat = "Launches", Goal = 500, Reward = { Eggs = { ["Diamond Egg"] = 2 } } },
		{ Id = "Launch5000", Name = "Roll Legend", Stat = "Launches", Goal = 5000, Reward = { Eggs = { ["Secret Egg"] = 2 } } },
		{ Id = "Perfect1", Name = "Perfect!", Stat = "Perfects", Goal = 1, Reward = { Sheets = 10 } },
		{ Id = "Perfect25", Name = "Sharp Eye", Stat = "Perfects", Goal = 25, Reward = { Boost = "Luck", Minutes = 10 } },
		{ Id = "Perfect250", Name = "Timing Master", Stat = "Perfects", Goal = 250, Reward = { Eggs = { ["Diamond Egg"] = 2 } } },
		{ Id = "Best250", Name = "Going Places", Stat = "Best", Goal = 250, Reward = { Sheets = 20 } },
		{ Id = "Best1000", Name = "Kilometer Club", Stat = "Best", Goal = 1000, Reward = { Boost = "Sheets", Minutes = 15 } },
		{ Id = "Best2000", Name = "Secret Seeker", Stat = "Best", Goal = 2000, Reward = { Eggs = { ["Secret Egg"] = 1 } } },
		{ Id = "Best2600", Name = "Hit The Wall", Stat = "Best", Goal = 2600, Reward = { Eggs = { ["Secret Egg"] = 3 } } },
		{ Id = "Hatch10", Name = "Egg Cracker", Stat = "Hatched", Goal = 10, Reward = { Eggs = { ["Bathroom Egg"] = 3 } } },
		{ Id = "Hatch100", Name = "Pet Collector", Stat = "Hatched", Goal = 100, Reward = { Eggs = { ["Rainbow Egg"] = 3 } } },
		{ Id = "Hatch1000", Name = "Pet Hoarder", Stat = "Hatched", Goal = 1000, Reward = { Boost = "Luck", Minutes = 30 } },
		{ Id = "Rebirth1", Name = "Born Again", Stat = "Rebirths", Goal = 1, Reward = { Boost = "Sheets", Minutes = 15 } },
		{ Id = "Rebirth5", Name = "Reroll", Stat = "Rebirths", Goal = 5, Reward = { Eggs = { ["Diamond Egg"] = 3 } } },
		{ Id = "Rebirth10", Name = "Infinite Paper", Stat = "Rebirths", Goal = 10, Reward = { Eggs = { ["Secret Egg"] = 3 } } },
		{ Id = "World2", Name = "Fancy Flusher", Stat = "MaxWorld", Goal = 2, Reward = { Eggs = { ["Mansion Egg"] = 3 } } },
		{ Id = "World3", Name = "Down The Drain", Stat = "MaxWorld", Goal = 3, Reward = { Eggs = { ["Slime Egg"] = 3 } } },
		{ Id = "World4", Name = "Flushed Into Space", Stat = "MaxWorld", Goal = 4, Reward = { Eggs = { ["Galaxy Egg"] = 3 } } },
		{ Id = "Distance10k", Name = "Marathon", Stat = "TotalDistance", Goal = 10000, Reward = { Sheets = 60 } },
		{ Id = "Distance100k", Name = "Around The World", Stat = "TotalDistance", Goal = 100000, Reward = { Boost = "Sheets", Minutes = 30 } },
	},

	-- ===== Codes (type them in Settings). Change or add your own! Each works once per player. =====
	Codes = {
		RELEASE = { Sheets = 30 },
		FLUSH = { Eggs = { ["Golden Egg"] = 2 } },
		TOILETPAPER = { Boost = "Luck", Minutes = 10 },
	},

	-- ===== Robux: paste your IDs from the Creator Hub (0 = not for sale yet, the shop shows it as "soon") =====
	-- Game passes (bought once, kept forever)
	-- ===== UI pictures (the PNGs in art/ui) =====
	-- Upload them in Studio (View > Asset Manager > Bulk Import), right-click each > Copy Asset ID, and put the
	-- number here. While a number is 0 the game shows an emoji instead.
	UIImages = {
		Pets = 0, Eggs = 0, Upgrades = 0, Paper = 0, Index = 0, Shop = 0, Rewards = 0, Achievements = 0,
		Rebirth = 0, Worlds = 0, Auto = 0, Settings = 0, Launch = 0, Luck = 0, Sheets = 0, Crown = 0, Logo = 0,
	},

	GamePasses = {
		DoubleSheets = { Id = 0, Name = "2x Sheets", About = "Earn double Sheets forever!", Price = 199, Color = Color3.fromRGB(70, 200, 100) },
		PetSlots = { Id = 0, Name = "+2 Pet Slots", About = "Equip 5 pets instead of 3.", Price = 249, Color = Color3.fromRGB(255, 150, 50) },
		Lucky = { Id = 0, Name = "Lucky", About = "x1.5 luck on every hatch, forever.", Price = 299, Color = Color3.fromRGB(150, 90, 240) },
		SmartAuto = { Id = 0, Name = "Smart Auto", About = "AUTO from the start, and auto launches hit GREAT!", Price = 149, Color = Color3.fromRGB(60, 170, 255) },
	},
	-- ===== Auto (AUTO button, top right) =====
	-- Auto Roll: stand on a pad and launch once, then it keeps launching by itself (Good power, or Great with
	-- the Smart Auto pass). You can still press yourself during the meter for a better hit!
	-- Auto Hatch: eggs you win hatch right away (no hatch show).
	-- Both unlock at Rebirths (or right away with the Smart Auto pass).
	Auto = { Rebirths = 1, Grade = "Good", SmartGrade = "Great", Wait = 1.6, Again = 1.8 },
	ExtraPetSlots = 2,
	LuckyPass = 1.5,
	-- Developer products (can buy again and again). Sheets = launches' worth (like daily rewards).
	Products = {
		{ Key = "SheetsSmall", Id = 0, Name = "Pile of Sheets", Sheets = 100, Price = 49, Color = Color3.fromRGB(120, 200, 255) },
		{ Key = "SheetsBig", Id = 0, Name = "Mountain of Sheets", Sheets = 600, Price = 199, Color = Color3.fromRGB(60, 140, 255) },
		{ Key = "SheetsBoost", Id = 0, Name = "2x Sheets (30 min)", Boost = "Sheets", Minutes = 30, Price = 79, Color = Color3.fromRGB(70, 200, 100) },
		{ Key = "LuckBoost", Id = 0, Name = "2x Luck (30 min)", Boost = "Luck", Minutes = 30, Price = 79, Color = Color3.fromRGB(150, 90, 240) },
	},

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
		Wobble = { Id = "rbxasset://sounds/clickfast.wav", Volume = 0.5, Pitch = 0.7 },
		Hatch = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.8, Pitch = 0.9 },
		Rare = { Id = "rbxasset://sounds/victory.wav", Volume = 0.7, Pitch = 1.2 },
		Reward = { Id = "rbxasset://sounds/victory.wav", Volume = 0.6, Pitch = 1.4 },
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

-- Every egg zone in every world, in order
function Config.AllZones()
	local list = {}
	for _, world in Config.Worlds do
		for _, zone in world.Zones do
			table.insert(list, zone)
		end
	end
	return list
end

function Config.Pet(name)
	for _, pet in Config.Pets do
		if pet.Name == name then
			return pet
		end
	end
	return nil
end

function Config.PetsIn(egg)
	local list = {}
	for _, pet in Config.Pets do
		if pet.Egg == egg then
			table.insert(list, pet)
		end
	end
	return list
end

-- One pet's boost (golden pets get GoldBoost times the extra)
function Config.PetBoost(name, gold)
	local pet = Config.Pet(name)
	if not pet then
		return 1
	end
	return gold and 1 + (pet.Boost - 1) * Config.GoldBoost or pet.Boost
end

-- Sheets multiplier from a list of { Name, Gold } (or plain names): 1 + each pet's (boost - 1)
function Config.PetMultiplier(list)
	local total = 1
	for _, item in list do
		if type(item) == "string" then
			total += Config.PetBoost(item, false) - 1
		else
			total += Config.PetBoost(item.Name, item.Gold) - 1
		end
	end
	return total
end

function Config.PaperType(name)
	for i, paper in Config.PaperTypes do
		if paper.Name == name then
			return paper, i
		end
	end
	return Config.PaperTypes[1], 1
end

function Config.RebirthCost(rebirths)
	return math.floor(Config.RebirthBaseCost * Config.RebirthGrowth ^ rebirths)
end

-- Which egg pages of the index are complete (all pets hatched) -> count, all done?
function Config.IndexProgress(index)
	local complete, found, total = 0, 0, #Config.Pets
	for _, zone in Config.AllZones() do
		local all = true
		for _, pet in Config.PetsIn(zone.Egg) do
			if index and index[pet.Name] then
				found += 1
			else
				all = false
			end
		end
		if all then
			complete += 1
		end
	end
	return complete, found == total, found, total
end

-- Has this index found every pet in one world's eggs?
function Config.WorldIndexDone(index, w)
	for _, zone in Config.Worlds[w].Zones do
		for _, pet in Config.PetsIn(zone.Egg) do
			if not (index and index[pet.Name]) then
				return false
			end
		end
	end
	return true
end

-- The egg zone a distance lands in, in a world (index, zone)
function Config.ZoneAt(distance, world)
	local zones = Config.Worlds[world or 1].Zones
	local index = 1
	for i, zone in zones do
		if distance >= zone.From then
			index = i
		end
	end
	return index, zones[index]
end

-- An egg's zone and world
function Config.EggZone(egg)
	for w, world in Config.Worlds do
		for _, zone in world.Zones do
			if zone.Egg == egg then
				return zone, w
			end
		end
	end
	return nil, nil
end

-- Where world w's track sits (X of its middle)
function Config.WorldX(w)
	return (w - 1) * Config.WorldSpacing
end

Config.Worlds[1].Zones = Config.Zones

return Config
