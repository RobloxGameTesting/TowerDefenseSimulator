local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ShopMarketplace = require(ReplicatedStorage.Client.Interfaces.Lobby.Utility.ShopMarketplace)

local useProductRecommendations = require(ReplicatedStorage.Client.Interfaces.Hooks.useProductRecommendations)

local LocalPlayer = Players.LocalPlayer

local function mergeEntry(p, items) -- 2 equivalent calls inferred from this helper
	local result = type(p) ~= "table" and {} or table.clone(p)

	for k, item in items do
		result[k] = item
	end

	return result
end

local function subscribeToMarketplaceProducts(p, p2, setState)
	local flag = false
	local products = ShopMarketplace.collectProducts(p, p2)

	local function update(p3: string, items) -- 4 equivalent calls inferred from this helper
		if flag then
			return
		end

		setState(function(p4)
			local clone = table.clone(p4)
			clone[p3] = mergeEntry(p4[p3], items) -- inferred equivalent call
			return clone
		end)
	end

	local function loadProduct(p3)
		local formatted = `{p3.kind}:{p3.id}`

		if p3.kind == "subscription" then
			local success, result = pcall(function()
				return MarketplaceService:GetSubscriptionProductInfoAsync(p3.id)
			end)
			local price

			if success and result.DisplayPrice then
				price = ` {result.DisplayPrice} / month`
			end

			local description

			if success then
				description = result.DisplayDescription or result.Description
			end

			update(formatted, { price = price, description = description }) -- inferred equivalent call
		else
			local v

			if p3.kind == "gamepass" then
				v = Enum.InfoType.GamePass
			else
				v = Enum.InfoType.Product
			end

			local v2 = nil
			local v3 = nil

			for i = 1, 3 do
				local success, result = pcall(function()
					return MarketplaceService:GetProductInfoAsync(p3.id, v)
				end)

				if success then
					v2 = result
					break
				end

				if flag or i == 3 then
					v3 = result
					break
				end

				task.wait(i * 0.5)
				v3 = result
			end

			if flag then
				return
			end

			if v2 then
				local forSale

				if p3.kind == "gamepass" then
					forSale = v2.IsForSale == true
				end

				update(formatted, { -- inferred equivalent call
					forSale = forSale,
					price = v2.PriceInRobux,
					description = v2.Description
				})
			else
				warn(`[SHOP]: Failed to load marketplace info for {formatted}`, v3)
			end

			local owned

			if p3.kind == "gamepass" then
				local success, result = pcall(function()
					return MarketplaceService:UserOwnsGamePassAsync(LocalPlayer.UserId, p3.id)
				end)
				owned = success and result == true
			else
				owned = false
			end

			update(formatted, { owned = owned }) -- inferred equivalent call
		end
	end

	for _, product in products do
		task.spawn(loadProduct, product)
	end

	local promptGamePassPurchaseFinishedConnection = MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(p3, p4, p5)
		if p3 == LocalPlayer and p5 then
			update(`gamepass:{p4}`, { owned = true }) -- inferred equivalent call
		end
	end)

	return function()
		flag = true
		promptGamePassPurchaseFinishedConnection:Disconnect()
	end
end

local function useShopMarketplaceData(p, p2, p3, flag: boolean)
	local state, setState = React.useState({})

	local v = React.useMemo(function()
		if not flag then
			return state
		end

		local clone = table.clone(state)
		clone["subscription:EXP-5914385580085215338"] = mergeEntry(state["subscription:EXP-5914385580085215338"], { -- inferred equivalent call
			owned = true
		})
		return clone
	end, { flag, state })

	local offsaleGamepassSignature = ShopMarketplace.getOffsaleGamepassSignature(p, state)
	local candidates = React.useMemo(function()
		local v2 = {}

		for k in offsaleGamepassSignature:gmatch("[^|]+") do
			v2[`gamepass:{k}`] = { forSale = false }
		end

		return ShopMarketplace.collectGamepassCandidates(p, v2)
	end, { p, offsaleGamepassSignature })
	local v2 = useProductRecommendations({
		candidates = candidates,
		enabled = #candidates > 0,
		cacheKey = "shop-gamepasses"
	})

	local v3 = React.useMemo(function()
		return ShopMarketplace.orderGamepassCandidatesByOwnership(v2.orderedCandidates, state, p3)
	end, { v2.orderedCandidates, state, p3 })
	local v4 = React.useMemo(function()
		return ShopMarketplace.applyGamepassRecommendations(p, v3)
	end, { p, v3 })

	React.useEffect(function()
		return subscribeToMarketplaceProducts(p, p2, setState)
	end, { p, p2 })

	return v4, v
end

return useShopMarketplaceData