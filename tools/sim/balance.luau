-- Balance check: a pretend player plays for hours (launching with mixed timing, upgrading, hatching,
-- buying paper, rebirthing) and we print when they reach each milestone. Not a pass/fail test.
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = SIM.req(Shared.Config)
local RollSim = SIM.req(Shared.RollSim)
local Pets = SIM.req(game:GetService("ServerScriptService").Server.Pets)
local rng = Random.new(42)
local HOURS = tonumber(BAL_HOURS) or 8
local d = { Sheets = 0, S = 1, E = 1, R = 0, Papers = { ["Basic White"] = true }, Paper = "Basic White", Pets = {}, Index = {}, Best = 0 }
local t, launches = 0, 0
local seen = {}
local function note(key, text)
	if not seen[key] then
		seen[key] = true
		print(string.format("%6.1f min  launch %5d  %s", t / 60, launches, text))
	end
end
local powers = { 1, 0.88, 0.75, 0.75, 0.6, 0.88, 0.75 }
while t < HOURS * 3600 do
	launches += 1
	-- play in the newest world unlocked
	local w = 1
	for i, world in Config.Worlds do
		if d.R >= world.Rebirths then
			w = i
		end
	end
	local world = Config.Worlds[w]
	note("w" .. w, "WORLD " .. w .. " " .. world.Name)
	local paper = Config.PaperType(d.Paper)
	local top = {}
	for _, p in d.Pets do table.insert(top, p) end
	table.sort(top, function(a, b) return Config.PetBoost(a.Name, false) > Config.PetBoost(b.Name, false) end)
	local equipped = { top[1], top[2], top[3] }
	local petMult = Config.PetMultiplier(equipped)
	local pages = Config.IndexProgress(d.Index)
	local speed = Config.LaunchSpeed * powers[launches % #powers + 1] * Config.UpgradeMultiplier("Strength", d.S) * paper.Speed * (1 + d.R * Config.RebirthPower) / world.Difficulty
	local len = Config.PaperFor(d.E) * paper.Paper / world.Difficulty
	local run = RollSim.Run(RollSim.Options(Config, speed, len))
	t += run.Duration + 7
	local _, zone = Config.ZoneAt(run.Distance, w)
	d.Best = math.max(d.Best, run.Distance)
	note("z" .. zone.Egg, "first " .. zone.Egg .. string.format(" (%.0f studs)", run.Distance))
	local mult = petMult * paper.Sheets * (1 + d.R * Config.RebirthSheets) * (1 + pages * Config.IndexBonus) * world.Sheets
	d.Sheets += math.floor((run.Distance * Config.SheetsPerStud + 3) * mult)
	-- hatch the egg
	t += 4
	local pet = Pets.Roll(zone.Egg, rng, paper.Luck)
	d.Index[pet.Name] = true
	table.insert(d.Pets, { Name = pet.Name })
	if #d.Pets > 40 then
		table.sort(d.Pets, function(a, b) return Config.PetBoost(a.Name, false) > Config.PetBoost(b.Name, false) end)
		while #d.Pets > 30 do table.remove(d.Pets) end
	end
	if pet.Rarity == "Legendary" then note("leg" .. pet.Name, "hatched " .. pet.Name) end
	if pet.Rarity == "Secret" then note("sec" .. pet.Name, "hatched SECRET " .. pet.Name) end
	-- spend
	while true do
		local _, pi = Config.PaperType(d.Paper)
		local nextPaper = Config.PaperTypes[pi + 1]
		local sc, ec = Config.UpgradeCost("Strength", d.S), Config.UpgradeCost("Endurance", d.E)
		local rc = Config.RebirthCost(d.R)
		if nextPaper and not nextPaper.Secret and d.Sheets >= nextPaper.Cost then
			d.Sheets -= nextPaper.Cost
			d.Papers[nextPaper.Name] = true
			d.Paper = nextPaper.Name
			note("p" .. nextPaper.Name, "bought " .. nextPaper.Name .. " paper")
		elseif d.Sheets >= rc and math.min(sc, ec) > rc * 0.05 then
			d.Sheets = 0
			d.R += 1
			d.S, d.E = 1, 1
			note("r" .. d.R, "REBIRTH " .. d.R)
		elseif sc <= ec and d.Sheets >= sc then
			d.Sheets -= sc
			d.S += 1
		elseif ec < sc and d.Sheets >= ec then
			d.Sheets -= ec
			d.E += 1
		else
			break
		end
	end
	if t % 3600 < (run.Duration + 11) then
		print(string.format("  -- hour %d: S%d E%d R%d paper %s best %.0f, x%.1f Sheets", math.floor(t / 3600 + 0.5), d.S, d.E, d.R, d.Paper, d.Best, mult))
	end
end
local pages, all, found, total = Config.IndexProgress(d.Index)
print(string.format("after %d h: %d launches, R%d, paper %s, index %d/%d", HOURS, launches, d.R, d.Paper, found, total))
