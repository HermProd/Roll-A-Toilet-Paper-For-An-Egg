-- Free stuff: daily rewards (7-day streak), achievements, codes and timed boosts.
-- A reward is a table like { Sheets = 40 } (that many launches' worth), { Eggs = { ["Golden Egg"] = 3 } }
-- or { Boost = "Sheets", Minutes = 15 }. Everything is given here on the server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local PlayerData = require(script.Parent.PlayerData)
local Remotes = require(script.Parent.Remotes)

local Rewards = {}

-- 1234567 -> "1.23M"
function Rewards.Short(n)
	local suffixes = { "", "K", "M", "B", "T", "Qd", "Qn", "Sx" }
	local i = 1
	while n >= 1000 and i < #suffixes do
		n /= 1000
		i += 1
	end
	if i == 1 then
		return tostring(math.floor(n))
	end
	local text = string.format(n >= 100 and "%.0f" or n >= 10 and "%.1f" or "%.2f", n)
	if text:find("%.") then
		text = text:gsub("0+$", ""):gsub("%.$", "")
	end
	return text .. suffixes[i]
end

local function today()
	return os.time() // 86400 -- (UTC days, resets at 00:00 UTC)
end

-- How many Sheets "N launches' worth" is for this player right now
function Rewards.SheetsFor(data, launches)
	return math.floor(launches * Config.SheetsPerLaunch * PlayerData.Stats(data).Sheets)
end

function Rewards.AddBoost(data, kind, minutes)
	if not Config.Boosts[kind] then
		return
	end
	-- more time stacks on top of what's left
	data.Boosts[kind] = math.max(data.Boosts[kind] or 0, os.time()) + math.floor(minutes * 60)
end

-- Gives a reward and returns a short description ("+1.2K Sheets, 3 Golden Eggs")
function Rewards.Give(data, reward)
	local parts = {}
	if reward.Sheets then
		local amount = Rewards.SheetsFor(data, reward.Sheets)
		data.Sheets += amount
		table.insert(parts, "+" .. Rewards.Short(amount) .. " Sheets")
	end
	for egg, count in reward.Eggs or {} do
		data.Eggs[egg] = (data.Eggs[egg] or 0) + count
		table.insert(parts, count .. " " .. egg .. (count > 1 and "s" or ""))
	end
	if reward.Boost then
		Rewards.AddBoost(data, reward.Boost, reward.Minutes or 15)
		table.insert(parts, Config.Boosts[reward.Boost].Name .. " for " .. (reward.Minutes or 15) .. " min")
	end
	return table.concat(parts, ", ")
end

-- A readable version of a reward without giving it (for the menus)
function Rewards.Describe(reward)
	local parts = {}
	if reward.Sheets then
		table.insert(parts, reward.Sheets .. " launches of Sheets")
	end
	for egg, count in reward.Eggs or {} do
		table.insert(parts, count .. " " .. egg .. (count > 1 and "s" or ""))
	end
	if reward.Boost then
		table.insert(parts, Config.Boosts[reward.Boost].Name .. " " .. (reward.Minutes or 15) .. " min")
	end
	return table.concat(parts, " + ")
end

-- ===== Daily =====
function Rewards.DailyReady(data)
	return data.Daily.Day < today()
end
PlayerData.DailyReady = Rewards.DailyReady

-- Which day of the streak the next claim is (1..7)
function Rewards.NextDailyIndex(data)
	local streak = data.Daily.Streak
	if data.Daily.Day < today() - 1 then
		streak = 0 -- missed a day: start over
	end
	return streak % #Config.DailyRewards + 1, streak
end

function Rewards.ClaimDaily(player)
	local data = PlayerData.Get(player)
	if not data then
		return { Ok = false }
	end
	if not Rewards.DailyReady(data) then
		return { Ok = false, Error = "Come back tomorrow for your next reward!" }
	end
	local index, streak = Rewards.NextDailyIndex(data)
	data.Daily.Day = today()
	data.Daily.Streak = streak + 1
	local text = Rewards.Give(data, Config.DailyRewards[index])
	PlayerData.Send(player)
	return { Ok = true, Day = index, Text = text }
end

-- ===== Achievements =====
function Rewards.CheckAchievements(player)
	local data = PlayerData.Get(player)
	if not data then
		return
	end
	local got = false
	for _, a in Config.Achievements do
		if not data.Achievements[a.Id] and (tonumber(data[a.Stat]) or 0) >= a.Goal then
			data.Achievements[a.Id] = true
			local text = Rewards.Give(data, a.Reward)
			Remotes.Toast:FireClient(player, "ACHIEVEMENT: " .. a.Name .. "!  " .. text)
			got = true
		end
	end
	if got then
		PlayerData.Send(player)
	end
end

-- ===== Codes =====
function Rewards.Redeem(player, code)
	local data = PlayerData.Get(player)
	if not data or type(code) ~= "string" or #code > 40 then
		return { Ok = false, Error = "That code doesn't work." }
	end
	code = string.upper((code:gsub("%s", "")))
	local reward = Config.Codes[code]
	if not reward then
		return { Ok = false, Error = "That code doesn't work." }
	end
	if data.Codes[code] then
		return { Ok = false, Error = "You already used that code." }
	end
	data.Codes[code] = true
	local text = Rewards.Give(data, reward)
	PlayerData.Send(player)
	return { Ok = true, Text = text }
end

-- Let players' screens know when a boost runs out (so the multiplier updates)
task.spawn(function()
	while true do
		task.wait(5)
		for _, player in Players:GetPlayers() do
			local data = PlayerData.Get(player)
			if data then
				for kind, ends in data.Boosts do
					if ends > 0 and ends <= os.time() then
						data.Boosts[kind] = nil
						PlayerData.Send(player)
						Remotes.Toast:FireClient(player, Config.Boosts[kind].Name .. " ran out.")
					end
				end
			end
		end
	end
end)

return Rewards
