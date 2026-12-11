local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Handlers = ReplicatedStorage.Shared.Modules.Asset.Handlers

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local DailyPrice = require(ReplicatedStorage.Shared.Data.SharedData.DailyPrice)
local RarityUtil = require(ReplicatedStorage.Shared.Modules.RarityUtil)
local ShopCostUtils = require(ReplicatedStorage.Shared.Modules.ShopCostUtils)
require(ReplicatedStorage.Shared.Types.ShopTypes)

local NewCrates = require(Handlers.NewCrates)
local NewEmotes = require(Handlers.NewEmotes)
local Stickers = require(Handlers.Stickers)
local NewTags = require(Handlers.NewTags)
local Troops = require(Handlers.Troops)

local v = {
	sticker = {
		[Enum2.StickerRarity.Common] = { currency = Enum2.CurrencyType.Coins, value = 200 },
		[Enum2.StickerRarity.Uncommon] = { currency = Enum2.CurrencyType.Coins, value = 400 },
		[Enum2.StickerRarity.Rare] = { currency = Enum2.CurrencyType.Coins, value = 800 },
		[Enum2.StickerRarity.Legendary] = { currency = Enum2.CurrencyType.Coins, value = 1500 }
	}
}

local ShopItems = {}

local function getSkinCost(name: string, k: string, items)
	local v2 = {}

	for k2, item in items do
		if not (item.Daily and item.Contents and item.Contents[k] and table.find(item.Contents[k], name)) then
			continue
		end

		local dailyPrice = DailyPrice(name, k, k2)

		if dailyPrice then
			table.insert(v2, dailyPrice)
		end
	end

	table.sort(v2, function(a, b): boolean
		if a.Type == b.Type then
			return a.Value < b.Value
		end

		return tonumber(a.Type) < tonumber(b.Type)
	end)

	return v2[1]
end

local function canPurchase(p): boolean -- 6 equivalent calls inferred from this helper
	return p ~= nil and not ShopCostUtils.isFreeCost(p)
end

local function getPrimaryCost(price) -- 1 equivalent call inferred from this helper
	return ShopCostUtils.normalizeCosts(price)[1]
end

local function initialize()
	ShopItems = {}

	local v2 = {}

	for _, moduleScript in Content("Sticker"):GetChildren() do
		if not moduleScript:IsA("ModuleScript") then
			continue
		end

		local name = moduleScript.Name
		local stickers = Stickers(name)

		local eligible = nil
		local cost = nil

		if stickers.Price then
			eligible = stickers.Price.Eligible
			cost = ShopCostUtils.normalizeCost(stickers.Price)
		elseif v.sticker[stickers.Rarity] then
			cost = v.sticker[stickers.Rarity]
		end

		if canPurchase(cost) then -- inferred equivalent call
			table.insert(ShopItems, {
				type = "sticker",
				name = name,
				rarity = RarityUtil.getUniversalRarity("sticker", stickers.Rarity),
				eligible = eligible,
				cost = cost
			})
		end
	end

	for _, moduleScript in Content("Nametag"):GetDescendants() do
		if not moduleScript:IsA("ModuleScript") then
			continue
		end

		local newTags = NewTags(moduleScript.Name)

		if not newTags.Price then
			continue
		end

		local eligible = newTags.Price.Eligible
		local cost = ShopCostUtils.normalizeCost(newTags.Price)

		if canPurchase(cost) then -- inferred equivalent call
			table.insert(ShopItems, {
				type = "nametag",
				name = moduleScript.Name,
				rarity = RarityUtil.getUniversalRarity("skin", newTags.Rarity),
				eligible = eligible,
				cost = cost
			})
		end
	end

	for _, child in Content("Emote"):GetChildren() do
		local newEmotes = NewEmotes(child.Name)

		if not (newEmotes and newEmotes.Price) then
			continue
		end

		local eligible = newEmotes.Price.Eligible
		local cost = ShopCostUtils.normalizeCost(newEmotes.Price)

		if canPurchase(cost) then -- inferred equivalent call
			table.insert(ShopItems, {
				type = "emote",
				name = child.Name,
				rarity = RarityUtil.getUniversalRarity("skin", newEmotes.Rarity),
				eligible = eligible,
				cost = cost
			})
		end
	end

	for _, child in Content("Crate"):GetChildren() do
		local name = child.Name
		local newCrates = NewCrates(name)

		if newCrates.Daily then
			v2[name] = newCrates
		end

		if not newCrates.Price or newCrates.DailyOnly then
			continue
		end

		local primaryCost = getPrimaryCost(newCrates.Price) -- inferred equivalent call

		if not canPurchase(primaryCost) then -- inferred equivalent call
			continue
		end

		local v3 = ShopItems
		local v4 = {
			type = "crate",
			name = name,
			category = newCrates.Category,
			rarity = newCrates.Rarity and RarityUtil.getUniversalRarity("skin", newCrates.Rarity),
			displayName = 0,
			description = 0,
			icon = 0,
			eligible = 0,
			cost = 0
		}
		local displayName

		if newCrates.DisplayName and newCrates.DisplayName ~= "" then
			displayName = newCrates.DisplayName
		end

		v4.displayName = displayName

		v4.description = newCrates.Description
		v4.icon = newCrates.Icon
		local v5

		if type(newCrates.Price[1]) == "table" then
			v5 = newCrates.Price[1]
		else
			v5 = newCrates.Price
		end

		v4.eligible = v5.Eligible
		v4.cost = primaryCost
		table.insert(v3, v4)
	end

	for _, child in Content("Tower"):GetChildren() do
		local troops = Troops(child.Name)

		local price = troops.Properties.Price
		local gamepass = troops.Properties.Gamepass
		local cost

		if price then
			cost = ShopCostUtils.normalizeCost(price)
		end

		if canPurchase(cost) then -- inferred equivalent call
			table.insert(ShopItems, {
				tower = child.Name,
				type = "tower",
				rarity = RarityUtil.getUniversalRarity("tower", troops.Properties.Category),
				gamepassId = gamepass and gamepass.Id or nil,
				eligible = price and price.Eligible,
				cost = cost
			})
		end

		for k, v3 in troops.Properties.SkinData do
			local rarity = v3.Rarity
			local eligible = nil
			local cost2 = nil

			if v3.Price then
				eligible = v3.Price.Eligible
				cost2 = ShopCostUtils.normalizeCost(v3.Price)
			else
				local skinCost = getSkinCost(child.Name, k, v2)

				if skinCost then
					cost2 = ShopCostUtils.normalizeCost(skinCost)
				end
			end

			if canPurchase(cost2) then -- inferred equivalent call
				table.insert(ShopItems, {
					type = "skin",
					tower = child.Name,
					skin = k,
					rarity = RarityUtil.getUniversalRarity("skin", rarity),
					eligible = eligible,
					cost = cost2
				})
			end
		end
	end
end

initialize()

return ShopItems