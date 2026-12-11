local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Elements = require(script.Parent.Elements)
local Fusion = require(Shared.UI.Fusion)

local StoreController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.StoreController)
local Hydrate = Fusion.Hydrate
local value = Fusion.Value
local Children = Fusion.Children
local ForValues = Fusion.ForValues
local Computed = Fusion.Computed

local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)

local parent = script.Parent.Parent.Parent
SharedComponents = parent.Components
local ItemController2 = require(parent.Controllers.ItemController)
ItemController = ItemController2
Components = script.Parent

local DailyItem2 = require(Components.DailyItem)
DailyItem = DailyItem2
local Comma2 = require(Shared.UI.Comma)
Comma = Comma2

local function normalizePrices(price)
	if not price then
		return {}
	end

	if price[1] == nil or typeof(price[1]) ~= "table" then
		return { price }
	end

	return price
end

local function getCurrencyName(kind) -- 2 equivalent calls inferred from this helper
	return Enum2.CurrencyType.ToString(kind) or kind
end

local function getRobuxPrice(p) -- 2 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return MarketplaceService:GetProductInfo(p.Id, Enum.InfoType.Product)
	end)

	return if success then result.PriceInRobux else p.Value
end

return function(props)
	local v = {
		Basic = Color3.fromRGB(255, 255, 255),
		Rare = Color3.fromRGB(0, 255, 0),
		Legendary = Color3.fromRGB(255, 0, 0)
	}

	local isMobile = props.IsMobile
	local clone = (isMobile and Elements.MobileDailyCrates or Elements.DailyCrates):Clone()
	local v2, v3

	if isMobile then
		v2 = clone.Content
		v3 = Hydrate(v2.Holder.UIListLayout)({})
	else
		v3 = Hydrate(clone.Holder.UIGridLayout)({})
		v2 = clone
	end

	local visible = props.Visible or value(true)
	local canPurchaseRandomItemsState = StoreController:getCanPurchaseRandomItemsState()

	local v4 = Hydrate(v2.Holder)({
		[Children] = {
			v3,
			ForValues(props.Crates or {}, function(p)
				local crate = ItemController:crate(p)

				local info = crate.info or {}
				local prices = normalizePrices(info.Price)
				local v4 = prices[1] or {}
				local rarity = info.Rarity or "Basic"
				local priceButtons = #prices > 1 and {} or nil

				local function createPriceButton(price, _)
					local currencyName = getCurrencyName(price.Type) -- inferred equivalent call
					local v5 = currencyName == "Robux"
					local computed = Computed(function(): boolean
						return not canPurchaseRandomItemsState:get()
					end)
					local v6

					if v5 then
						v6 = getRobuxPrice(price) -- inferred equivalent call
					else
						v6 = price.Value
					end

					return {
						Size = UDim2.fromScale(#prices > 1 and 0.48 or 0.8, 1),
						Position = UDim2.fromScale(0.5, 0.5),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Currency = Computed(function()
							if computed:get() then
								return "Locked"
							end

							return currencyName
						end),
						Amount = Computed(function()
							if computed:get() then
								return "Locked"
							end

							return (Comma(v6 or 0))
						end),
						PurchaseColor = Computed(function()
							if computed:get() then
								return (Color3.fromRGB(150, 150, 150))
							end

							return crate.PurchaseColor or Color3.fromRGB(10, 220, 80)
						end),
						Clicked = function()
							Sound("Click"):Play()

							if computed:get() then
								return
							end

							if v5 then
								StoreController:promptCratePurchase(crate.name)
							elseif props.OnPurchase then
								props.OnPurchase(p, {
									Name = crate.name,
									DisplayName = crate.name .. " Crate",
									Currency = currencyName,
									Price = price.Value
								})
							end
						end
					}
				end

				for k, price in prices do
					if priceButtons then
						priceButtons[k] = createPriceButton(price, k)
					end
				end

				local currencyName = getCurrencyName(v4.Type) -- inferred equivalent call
				local v5 = currencyName == "Robux"
				local computed = Computed(function(): boolean
					return not canPurchaseRandomItemsState:get()
				end)
				local v6

				if v5 then
					v6 = getRobuxPrice(v4) -- inferred equivalent call
				else
					v6 = v4.Value
				end

				return DailyItem({
					Name = crate.name,
					Currency = Computed(function()
						if computed:get() then
							return "Locked"
						end

						return currencyName
					end),
					Amount = Computed(function()
						if computed:get() then
							return "Locked"
						end

						return (Comma(v6 or 0))
					end),
					PriceButtons = priceButtons,
					Rarity = rarity,
					RarityColor = v[rarity],
					Size = props.IsMobile and UDim2.fromOffset(180, 180) or nil,
					IconSize = crate.IconSize,
					Icon = info.Icon or "",
					PurchaseColor = Computed(function()
						if computed:get() then
							return (Color3.fromRGB(150, 150, 150))
						end

						return crate.PurchaseColor or Color3.fromRGB(10, 220, 80)
					end),
					Preview = Computed(function()
						return { Type = "Crates", Item = crate.name, Preview = crate.info.Preview }
					end),
					Clicked = function()
						Sound("Click"):Play()

						if computed:get() then
							return
						end

						if v5 then
							StoreController:promptCratePurchase(crate.name)
						elseif props.OnPurchase then
							props.OnPurchase(p, {
								Name = crate.name,
								DisplayName = crate.name .. " Crate",
								Currency = currencyName,
								Price = v4.Value
							})
						end
					end
				})
			end, function(instance)
				instance:Destroy()
			end)
		}
	})

	local hydrate = Hydrate(clone)
	local v5 = {
		["Size"] = nil,
		Size = props.Size or props.IsMobile and UDim2.fromOffset(750, 0) or nil,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		Visible = Computed(function()
			return visible:get()
		end)
	}
	local v6

	if isMobile then
		v6 = { Hydrate(v2)({
				[Children] = { v4, props[Children] }
			}) }
	else
		v6 = { v4, props[Children] }
	end

	v5[Children] = v6
	return hydrate(v5)
end