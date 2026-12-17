-- Global leaderboards (OrderedDataStores, shared by every server) shown on 4 boards in the spawn plaza:
-- Best Distance, Rebirths, Pets Hatched and Perfect Launches. Scores are saved in batches every minute and
-- the boards refresh every minute. (The Tab player list shows this server's Best / Rebirths / Sheets.)
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local Leaderboards = {}

local ROWS = 10
-- Stat = the saved number; Scale = saved as whole numbers (distance x10 keeps one decimal)
Leaderboards.Kinds = {
	{ Key = "Best", Title = "BEST DISTANCE", Stat = "Best", Scale = 10, Unit = " studs", Color = Color3.fromRGB(60, 140, 255) },
	{ Key = "Rebirths", Title = "MOST REBIRTHS", Stat = "Rebirths", Scale = 1, Unit = "", Color = Color3.fromRGB(240, 80, 80) },
	{ Key = "Hatched", Title = "PETS HATCHED", Stat = "Hatched", Scale = 1, Unit = "", Color = Color3.fromRGB(70, 200, 100) },
	{ Key = "Perfects", Title = "PERFECT LAUNCHES", Stat = "Perfects", Scale = 1, Unit = "", Color = Color3.fromRGB(255, 190, 40) },
}

local stores = {}
for _, kind in Leaderboards.Kinds do
	pcall(function()
		stores[kind.Key] = DataStoreService:GetOrderedDataStore("TPEgg_" .. kind.Key .. "_v1")
	end)
end

local written = {} -- [userId] = { [kind] = last saved score }
local names = {}
local boards = {} -- [kind key] = { rows = { TextLabel } }

local function nameOf(userId)
	if names[userId] then
		return names[userId]
	end
	local player = Players:GetPlayerByUserId(userId)
	if player then
		names[userId] = player.DisplayName
		return names[userId]
	end
	local ok, name = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	names[userId] = ok and name or ("Player " .. userId)
	return names[userId]
end

local function format(kind, value)
	local n = value / kind.Scale
	if kind.Scale > 1 then
		return string.format("%.1f", n) .. kind.Unit
	end
	if n >= 1e6 then
		return string.format("%.1fM", n / 1e6)
	elseif n >= 1e3 then
		return string.format("%.1fK", n / 1e3)
	end
	return tostring(math.floor(n)) .. kind.Unit
end

-- Saves this player's scores (only the ones that went up since last time)
function Leaderboards.Save(player, data)
	if not data then
		return
	end
	local mine = written[player.UserId] or {}
	written[player.UserId] = mine
	for _, kind in Leaderboards.Kinds do
		local score = math.floor((tonumber(data[kind.Stat]) or 0) * kind.Scale)
		local store = stores[kind.Key]
		if store and score > 0 and score ~= mine[kind.Key] then
			local ok = pcall(function()
				store:SetAsync(tostring(player.UserId), score)
			end)
			if ok then
				mine[kind.Key] = score
			end
		end
	end
end

-- Builds the text on a board part (Front face)
function Leaderboards.AddBoard(kindKey, part)
	local kind = nil
	for _, k in Leaderboards.Kinds do
		if k.Key == kindKey then
			kind = k
		end
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Board"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	gui.LightInfluence = 0
	gui.Parent = part
	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(35, 30, 55)
	bg.Parent = gui
	local title = Instance.new("TextLabel")
	title.Size = UDim2.fromScale(1, 0.14)
	title.BackgroundColor3 = kind.Color
	title.Font = Enum.Font.FredokaOne
	title.TextScaled = true
	title.TextColor3 = Color3.new(1, 1, 1)
	title.Text = kind.Title
	title.Parent = bg
	local rows = {}
	for i = 1, ROWS do
		local row = Instance.new("TextLabel")
		row.Name = "Row" .. i
		row.Position = UDim2.fromScale(0.04, 0.15 + (i - 1) * 0.085)
		row.Size = UDim2.fromScale(0.92, 0.08)
		row.BackgroundTransparency = 1
		row.Font = Enum.Font.FredokaOne
		row.TextScaled = true
		row.TextXAlignment = Enum.TextXAlignment.Left
		row.TextColor3 = i == 1 and Color3.fromRGB(255, 215, 60) or i == 2 and Color3.fromRGB(220, 225, 235) or i == 3 and Color3.fromRGB(230, 160, 100) or Color3.new(1, 1, 1)
		row.Text = i == 1 and "Loading..." or ""
		row.Parent = bg
		rows[i] = row
	end
	boards[kindKey] = { rows = rows, kind = kind }
end

function Leaderboards.Refresh()
	for key, board in boards do
		local store = stores[key]
		local list = nil
		if store then
			local ok, pages = pcall(function()
				return store:GetSortedAsync(false, ROWS)
			end)
			if ok and pages then
				list = pages:GetCurrentPage()
			end
		end
		for i, row in board.rows do
			local entry = list and list[i]
			if entry then
				row.Text = i .. ". " .. nameOf(tonumber(entry.key) or 0) .. "  -  " .. format(board.kind, entry.value)
			else
				row.Text = (i == 1 and not list) and "(boards work in the published game)" or ""
			end
		end
	end
end

function Leaderboards.Start(getData)
	task.spawn(function()
		while true do
			for _, player in Players:GetPlayers() do
				Leaderboards.Save(player, getData(player))
			end
			Leaderboards.Refresh()
			task.wait(60)
		end
	end)
end

-- Call when a player leaves (before their data is released)
function Leaderboards.Leave(player, data)
	Leaderboards.Save(player, data)
	written[player.UserId] = nil
end

return Leaderboards
