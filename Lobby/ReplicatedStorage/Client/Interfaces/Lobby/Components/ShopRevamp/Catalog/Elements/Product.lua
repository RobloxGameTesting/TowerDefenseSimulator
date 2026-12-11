local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local React = require(ReplicatedStorage.Shared.UI.React)
local ShopCostUtils = require(ReplicatedStorage.Shared.Modules.ShopCostUtils)
local ShopMarketplace = require(ReplicatedStorage.Client.Interfaces.Lobby.Utility.ShopMarketplace)
local ShopProduct = require(script.Parent.Parent.Parent.Components.ShopProduct)

local Constants = require(script.Parent.Parent.Constants)
local EvolutionLock = require(script.Parent.Parent.Parent.EvolutionLock)
local FeaturedMerch = require(script.Parent.Parent.FeaturedMerch)
local Items = require(script.Parent.Parent.Items)
local LayoutUtils = require(script.Parent.Parent.LayoutUtils)
require(script.Parent.Parent.Types)

local createElement = React.createElement

local function formatNumber(value) -- 4 equivalent calls inferred from this helper
	if type(value) == "string" or type(value) == "number" then
		return Comma(value)
	end

	warn("[SHOP_REVAMP]: formatNumber received invalid type: ", (type(value)))
	return ""
end

local function formatPrice(value)
	if not value then
		return ""
	end

	if type(value) == "number" then
		return formatNumber(value)
	end

	local costValue = ShopCostUtils.getCostValue(value)

	if type(costValue) ~= "number" then
		return ""
	end

	if type(costValue) == "string" or type(costValue) == "number" then
		return (Comma(costValue))
	end

	warn("[SHOP_REVAMP]: formatNumber received invalid type: ", (type(costValue)))
	return ""
end

local function Product(p, state, layoutOrder: number, p2: number, shopProductSize, props, udim: UDim2?, position: UDim2?)
	local props2 = p.component.props or {}

	if props2.merch == true then
		local product = FeaturedMerch.findProduct(props.merch, props2.merchProductId)

		if product then
			return createElement(ShopProduct, {
				Name = p.id,
				Size = udim or UDim2.fromScale(1 / p2, 1),
				Position = position,
				LayoutOrder = layoutOrder,
				componentType = "FeaturedHero",
				merchProduct = product,
				icon = product.icon,
				iconSize = props2.iconSize,
				iconPosition = props2.iconPosition,
				background = props2.background,
				backgroundColor = props2.backgroundColor,
				glowColor = props2.glowColor,
				new = props2.new,
				productName = product.name,
				description = product.description,
				subText = product.productType,
				price = product.price,
				purchase = function()
					props.merch.onPrompt(product.id)
				end,
				productFlairText = props2.productFlairText,
				productFlairSize = props2.productFlairSize,
				productFlairPosition = props2.productFlairPosition,
				scrollingFrameRef = props.scrollingFrameRef
			})
		end

		return nil
	else
		local key = Items.resolveKey(props.items, p)
		local v = LayoutUtils.getTowerCategory(state)
		local crateCategory = Items.getCrateCategory(state)

		if v and state and state.category ~= v then
			state = table.clone(state)
			state.category = v
		end

		local cost = state and state.cost or props2.cost
		local subscriptionId = ShopMarketplace.resolveSubscriptionId(props2)
		local productGamepassId = ShopMarketplace.resolveProductGamepassId(props2, state)

		local productKey = ShopMarketplace.getProductKey(props2, state, cost)
		local v2

		if productKey then
			v2 = props.marketplaceData[productKey] or nil
		end

		local v3

		if productGamepassId then
			v3 = props.marketplaceData[`gamepass:{productGamepassId}`] or nil
		end

		local v4 = v2 and v2.price
		local owned = props2.owned == true
			or (Items.entryOwned(props.inventory, state, p, props.entitlements) or v2 and v2.owned == true)
		local v5

		if state then
			if state.locked == true then
				v5 = EvolutionLock.isLocked(state, props.inventory, props.towerExp) and not owned
			else
				v5 = false
			end
		else
			v5 = state
		end

		local v6

		if v5 then
			v6 = EvolutionLock.getLockedMessage(state, Items.getName(state, p.component))
		end

		local unlockRequirement

		if v5 and type(state.unlockRequirement) == "string" then
			unlockRequirement = state.unlockRequirement
		else
			unlockRequirement = nil
		end

		local fn = unlockRequirement and props.onUnlockRequirementClick and function()
			props.onUnlockRequirementClick(unlockRequirement)
		end or nil
		local productName

		if type(props2.rewardStat) == "string" then
			if type(props2.rewardAmount) == "number" then
				productName = formatNumber(props2.rewardAmount) -- inferred equivalent call
			else
				productName = "N/A"
			end
		else
			productName = Items.getName(state, p.component)
		end

		local v7 = props.showSpinTicketPreview and props2.productId == 1872969586

		if type(v4) == "number" then
			v4 = formatNumber(v4) -- inferred equivalent call
		elseif type(v4) ~= "string" then
			if productKey then
				v4 = "..."
			elseif cost then
				if type(cost) == "number" then
					v4 = formatNumber(cost) -- inferred equivalent call
				else
					local costValue = ShopCostUtils.getCostValue(cost)

					if type(costValue) == "number" then
						v4 = formatNumber(costValue) -- inferred equivalent call
					else
						v4 = ""
					end
				end
			else
				v4 = ""
			end
		end

		local v8 = {}
		v8.Name = p.id
		v8.Size = udim or UDim2.fromScale(1 / p2, 1)
		v8.Position = position
		v8.LayoutOrder = layoutOrder
		v8.ItemType = state and state.type

		if not state or state.type ~= "tower" then
			v = if state then state.rarity else nil
		end

		v8.Rarity = v

		v8.categoryColor = crateCategory and Constants.CRATE_CATEGORY_COLORS[crateCategory] or nil
		v8.icon = props2.icon or state and state.icon
		v8.currencyIcon = props2.currencyIcon
		v8.iconSize = props2.iconSize
		v8.iconPosition = props2.iconPosition
		v8.iconAnchorPoint = props2.iconAnchorPoint
		v8.aspectRatio = props2.aspectRatio
		v8.background = props2.background
		v8.backgroundColor = props2.backgroundColor
		v8.glowColor = props2.glowColor
		v8.new = props2.new
		local giftId

		if not v7 then
			giftId = props2.giftId or state and state.giftId
		end

		v8.giftId = giftId

		v8.item = state
		v8.cost = cost
		v8.costs = state and state.costs
		v8.locked = v7 or v5
		v8.lockedMessage = v7 and "Unavailable for your account" or v6

		v8.unlockRequirement = unlockRequirement
		v8.onUnlockRequirementClick = fn
		v8.owned = owned
		v8.price = v7 and "Unavailable" or v4
		v8.gamepassPrice = v3 and v3.price
		v8.productId = props2.productId
		v8.gamepassId = productGamepassId
		v8.subscriptionId = subscriptionId
		local purchase

		if not v7 then
			purchase = props.createPurchaseHandler(
				state,
				key,
				cost,
				props2.productId,
				productGamepassId,
				subscriptionId
			)
		end

		v8.purchase = purchase

		v8.productName = productName
		v8.description = v2 and v2.description or props2.description or state and state.description
		v8.shopProductSize = shopProductSize
		local subText

		if state then
			subText = Items.getSubText(state)
		else
			subText = props2.subText
		end

		v8.subText = subText
		v8.productFlairText = props2.productFlairText
		v8.productFlairSize = props2.productFlairSize
		v8.productFlairPosition = props2.productFlairPosition
		v8.componentType = p.component.type
		v8.purchasePrompt = props.purchasePrompt
		v8.showSpinTicketPreview = props.showSpinTicketPreview and productName == "Spin Tickets"
		v8.onSpinTicketPreview = props.onSpinTicketPreview
		v8.scrollingFrameRef = props.scrollingFrameRef
		return createElement(ShopProduct, v8)
	end
end

return Product