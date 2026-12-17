-- Robux purchases: game passes (2x Sheets, +2 Pet Slots, Lucky) and developer products (Sheets packs, boosts).
-- Roblox tells the SERVER when someone pays; the player's game only opens Roblox's own buy window. Things
-- are only given here, once per purchase (purchase IDs are saved). The IDs live in Config.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local PlayerData = require(script.Parent.PlayerData)
local Remotes = require(script.Parent.Remotes)
local Rewards = require(script.Parent.Rewards)

local Purchases = {}

local KEEP_RECEIPTS = 50

local function productById(id)
	for _, product in Config.Products do
		if product.Id ~= 0 and product.Id == id then
			return product
		end
	end
	return nil
end

local function passKeyById(id)
	for key, pass in Config.GamePasses do
		if pass.Id ~= 0 and pass.Id == id then
			return key
		end
	end
	return nil
end

local function givePass(player, key, justBought)
	local data = PlayerData.Get(player)
	if not data then
		return
	end
	data.Passes[key] = true
	PlayerData.Send(player)
	if justBought then
		Remotes.Toast:FireClient(player, "THANK YOU! " .. Config.GamePasses[key].Name .. " is yours forever!")
	end
end

-- On join: ask Roblox which passes they own
function Purchases.CheckPasses(player)
	for key, pass in Config.GamePasses do
		if pass.Id ~= 0 then
			task.spawn(function()
				local ok, owns = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, pass.Id)
				if ok and owns == true and player.Parent then
					givePass(player, key, false)
				end
			end)
		end
	end
end

-- Roblox calls this after someone pays for a product (and again later until we say it's done)
local function processReceipt(info)
	local player = Players:GetPlayerByUserId(info.PlayerId)
	local product = productById(info.ProductId)
	local data = player and PlayerData.Get(player)
	if not product or not data then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local purchaseId = tostring(info.PurchaseId)
	if not table.find(data.Receipts, purchaseId) then
		local text = Rewards.Give(data, product)
		table.insert(data.Receipts, purchaseId)
		while #data.Receipts > KEEP_RECEIPTS do
			table.remove(data.Receipts, 1)
		end
		PlayerData.Send(player)
		Remotes.Toast:FireClient(player, "THANK YOU! " .. text)
	end
	-- only tell Roblox it's done once it's saved (if saving fails, Roblox asks again later and the saved
	-- purchase ID stops it giving twice). Studio without saving: test purchases just count.
	if PlayerData.Save(player) or RunService:IsStudio() then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

function Purchases.Start()
	MarketplaceService.ProcessReceipt = processReceipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		local key = passKeyById(passId)
		if purchased and key then
			givePass(player, key, true)
		end
	end)
end

Purchases.ProcessReceipt = processReceipt -- (for tests)
return Purchases
