local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages
local Shared = ReplicatedStorage.Shared
local Client = ReplicatedStorage.Client
local Modules = Shared.Modules
local Interfaces = Client.Interfaces
local Hooks = Interfaces.Hooks

require(Modules.CommerceProductInfo)
local Enum2 = require(Modules.Enum)
local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)
local ShopCostUtils = require(Shared.Modules.ShopCostUtils)
local Sift = require(Packages.Sift)

local Comma = require(Client.Modules.Comma)
local EvolutionLock = require(script.Parent.Parent.EvolutionLock)
local Icons = require(Interfaces.LegacyInterface.Icons)
local RarityColors = require(ReplicatedStorage.Shared.Modules.RarityColors)
local ShopFocusStore = require(Interfaces.Stores.Lobby.ShopFocusStore)
local ViewController = require(Interfaces.LegacyInterface.Controllers.ViewController)

local arePaidRandomItemsRestricted = require(Interfaces.Lobby.Utility.arePaidRandomItemsRestricted)
local useSound = require(Hooks.useSound)
require(Hooks.useViewEnabled)
local useGroupAnimation = ReactFlow.useGroupAnimation
local createElement = React.createElement
local useAnimation = ReactFlow.useAnimation
local useBindings = ReactFlow.useBindings
local useBinding = React.useBinding
local useEffect = React.useEffect
local useRef = React.useRef
local Spring = ReactFlow.Spring
local memo = React.memo

local ProductVisuals = script.ProductVisuals
local ShopProduct_Card = require(ProductVisuals.ShopProduct_Card)
local ShopProduct_Currency = require(ProductVisuals.ShopProduct_Currency)
local ShopProduct_FeaturedHero = require(ProductVisuals.ShopProduct_FeaturedHero)
local ShopProduct_FeaturedSquare = require(ProductVisuals.ShopProduct_FeaturedSquare)
local ShopProduct_Gamepass = require(ProductVisuals.ShopProduct_Gamepass)
local ShopProduct_Merch = require(ProductVisuals.ShopProduct_Merch)
local ShopProduct_Square = require(ProductVisuals.ShopProduct_Square)
local ShopProduct_Ticket = require(ProductVisuals.ShopProduct_Ticket)

local v = {
	[Enum2.TowerCategory.Starter] = Color3.fromRGB(255, 255, 255),
	[Enum2.TowerCategory.Intermediate] = RarityColors[Enum2.SkinRarity.Uncommon],
	[Enum2.TowerCategory.Advanced] = RarityColors[Enum2.SkinRarity.Rare],
	[Enum2.TowerCategory.Hardcore] = RarityColors[Enum2.SkinRarity.Legendary],
	[Enum2.TowerCategory.Evolved] = Color3.fromRGB(0, 208, 212),
	[Enum2.TowerCategory.Exclusive] = RarityColors[Enum2.SkinRarity.Event],
	[Enum2.TowerCategory.Event] = RarityColors[Enum2.SkinRarity.Event]
}

local v2 = {
	crate = ShopProduct_Square,
	emote = ShopProduct_Card,
	nametag = ShopProduct_Square,
	skin = ShopProduct_Card,
	sticker = ShopProduct_Square,
	tower = ShopProduct_Card
}

local v3 = {
	FeaturedHero = ShopProduct_FeaturedHero,
	FeaturedSquare = ShopProduct_FeaturedSquare,
	Merch = ShopProduct_Merch
}

local v4 = {
	crate = true,
	emote = true,
	nametag = true,
	skin = true,
	sticker = true,
	tower = true
}

local v5 = { Gems = 1, Coins = 2 }

local function getCostIcon(cost, productId: number?, gamepassId: number?) -- 1 equivalent call inferred from this helper
	if productId or gamepassId and not cost then
		return Icons.Robux
	end

	local v6 = type(cost) == "table" and ShopCostUtils.getCurrencyName(cost.currency)

	if v6 then
		return Icons[v6] or Icons.Coins
	end

	return Icons.Coins
end

local function isRobuxCost(cost, productId: number?, gamepassId: number?) -- 1 equivalent call inferred from this helper
	if type(productId) == "number" or type(gamepassId) == "number" and not cost then
		return true
	end

	return ShopCostUtils.isRobuxCost(cost)
end

local function getFocusItemName(item) -- 1 equivalent call inferred from this helper
	if item then
		return item.tower or item.name or item.stat
	end

	return nil
end

local function canFocusItem(item): boolean -- 1 equivalent call inferred from this helper
	if not item then
		return false
	end

	local kind = item.type
	return kind == "tower" or kind == "skin" or kind == "emote" or kind == "nametag" or kind == "crate"
end

local function isTicketProduct(data) -- 2 equivalent calls inferred from this helper
	local v6 = not data.item

	if v6 then
		if data.subText == nil then
			return false
		end

		return data.subText:lower():find("ticket") ~= nil
	end

	return v6
end

local function usesMainButtonInteraction(props)
	if props.merchProduct then
		return props.merchProduct ~= nil
	end

	local item = props.item
	local kind = item and item.type

	if
		type(kind) == "string" and v4[kind:lower()]
		or not item and (props.productId or props.gamepassId)
		or props.subscriptionId
	then
		return true
	end

	return isTicketProduct(props) -- inferred equivalent call
end

local function usesDirectRobuxPrompt(data): boolean
	return not data.item and (data.gamepassId ~= nil or data.productId ~= nil or data.subscriptionId ~= nil)
end

local function getFocusRarity(data)
	if data and data.type == "tower" and data.category then
		return data.category
	end

	return data and data.rarity or nil
end

local function getRarityColor(kind: string?, rarity) -- 1 equivalent call inferred from this helper
	if kind == "tower" and rarity ~= nil then
		return v[rarity]
	end

	if rarity == nil then
		return nil
	end

	return RarityColors[rarity]
end

local function getCostPriceRow(data)
	if type(data) ~= "table" then
		return nil
	end

	local value = data.value or data.cost

	if type(value) ~= "number" then
		return nil
	end

	local v6 = {
		currency = ShopCostUtils.getCurrencyName(data.currency),
		icon = 0,
		isRobux = false,
		text = 0
	}
	local v7 = type(data) == "table" and ShopCostUtils.getCurrencyName(data.currency)
	local icon

	if v7 then
		icon = Icons[v7] or Icons.Coins
	else
		icon = Icons.Coins
	end

	v6.icon = icon

	v6.text = Comma(value)
	return v6
end

local function getFocusCost(cost) -- 1 equivalent call inferred from this helper
	if type(cost) == "table" then
		return { currency = cost.currency, value = cost.value, id = cost.id }
	end

	return nil
end

local function getPurchasePromptType(props) -- 1 equivalent call inferred from this helper
	local item = props.item
	local kind = item and item.type

	if kind == "skin" then
		return "Tower Skin"
	elseif kind == "tower" then
		return "Tower"
	elseif kind == "emote" then
		return "Emote"
	elseif kind == "nametag" then
		return "Tag"
	elseif kind == "sticker" then
		return "Sticker"
	elseif kind == "crate" then
		return "Crate"
	end

	return props.subText or "Product"
end

local function parseDisplayPrice(value) -- 3 equivalent calls inferred from this helper
	if type(value) == "number" then
		return value
	end

	if type(value) == "string" then
		return (tonumber((value:gsub(",", ""))))
	end

	return nil
end

local function getPurchasePromptPriceData(props)
	local result = {}

	for _, v6 in ShopCostUtils.normalizeCosts({ cost = props.cost, costs = props.costs }) do
		local robuxCost = ShopCostUtils.isRobuxCost(v6)

		local getRobuxProductId = ShopCostUtils.getRobuxProductId
		local v7

		if robuxCost then
			v7 = props.productId
		end

		local robuxProductId, v8 = getRobuxProductId(v6, v7)

		local v9 = v6.value

		if robuxProductId then
			v9 = props.price
			v9 = parseDisplayPrice(v9) -- inferred equivalent call

			if v9 == nil and not v8 then
				v9 = v6.value
			end
		end

		table.insert(result, {
			Type = v6.currency,
			Value = v9,
			Id = robuxProductId or v6.id
		})
	end

	if #result == 0 and type(props.productId) == "number" then
		local v6 = {
			Type = Enum2.CurrencyType.Robux,
			Value = parseDisplayPrice(props.price), -- inferred equivalent call
			Id = props.productId
		}
		table.insert(result, v6)
	end

	if type(props.gamepassId) == "number" then
		local v6 = {
			Type = Enum2.CurrencyType.Robux,
			Value = parseDisplayPrice(props.gamepassPrice), -- inferred equivalent call
			Id = props.gamepassId
		}
		table.insert(result, v6)
	end

	return if #result > 0 then result else nil
end

local function hasAlternativePaymentOptions(props): boolean
	if type(props.gamepassId) ~= "number" then
		return false
	end

	local costs = ShopCostUtils.normalizeCosts({ cost = props.cost, costs = props.costs })

	return #costs == 1 and not ShopCostUtils.isRobuxCost(costs[1])
end

local function getProductVisualComponent(props)
	local item = props.item
	local v6

	if item and item.type then
		v6 = tostring(item.type)
	else
		v6 = props.ItemType
	end

	local v7 = v6 and v6:lower()
	local v8 = v3[props.componentType]

	if v8 then
		return v8
	end

	if (props.gamepassId or props.subscriptionId) and not props.item then
		return ShopProduct_Gamepass
	end

	if item or not props.productId then
		return v7 and v2[v7] or ShopProduct_Gamepass
	end

	if isTicketProduct(props) then -- inferred equivalent call
		return ShopProduct_Ticket
	end

	return ShopProduct_Currency
end

local function ShopProduct(props)
	local v6, v7 = useBinding(false)
	local v8, v9 = useBinding(false)
	local v10, v11 = useBinding(false)
	local ref = useRef(nil)
	local v12 = useSound("Click")
	local owned = props.owned == true
	local locked

	if props.locked == true then
		locked = not owned
	else
		locked = false
	end

	local v13 = locked and EvolutionLock.canPurchaseWithGamepass(props.item, props.gamepassId)

	local kind = props.item and props.item.type or props.ItemType
	local v14 = kind == "skin"
		or kind == "emote"
		or kind == "sticker"
		or kind == "nametag"
		or props.componentType == "FeaturedHero"
		or props.componentType == "FeaturedSquare"
	local rarityColor = getRarityColor(kind, props.Rarity) or props.categoryColor or RarityColors[Enum2.Rarity.Common] -- inferred equivalent call
	local price = props.price or ""
	local description = props.description or ""
	local v15

	if props.merchProduct then
		v15 = ""
	else
		v15 = getCostIcon(props.cost, props.productId, props.gamepassId) -- inferred equivalent call
	end

	local v16 = isRobuxCost(props.cost, props.productId, props.gamepassId) -- inferred equivalent call
	local priceRows = {}

	local priceRowsAreAlternatives = not locked and props.item

	if priceRowsAreAlternatives then
		if props.item.type == "tower" and props.item.evolutionLevel == nil then
			priceRowsAreAlternatives = hasAlternativePaymentOptions(props)
		else
			priceRowsAreAlternatives = false
		end
	end

	useEffect(function()
		local current = ref.current

		if not current then
			return
		end

		local current2 = props.scrollingFrameRef and props.scrollingFrameRef.current
			or current:FindFirstAncestorWhichIsA("ScrollingFrame")

		if not current2 then
			v11(true)
			return
		end

		local function isHierarchyVisible()
			local parent = current.Parent

			while parent and parent ~= current2 do
				if parent:IsA("GuiObject") and not parent.Visible then
					return false
				end

				parent = parent.Parent
			end

			return current2.Visible
		end

		local function updateVisibility()
			if not isHierarchyVisible() then
				v11(false)
				return
			end

			local y = current.AbsolutePosition.Y
			local v17 = y + current.AbsoluteSize.Y
			local y2 = current2.AbsolutePosition.Y
			local v18 = y2 + current2.AbsoluteWindowSize.Y
			local currentCamera = workspace.CurrentCamera
			local v19 = not currentCamera and 1e999 or currentCamera.ViewportSize.Y
			local v20 = math.max(y2, 0)
			local v21 = math.min(v18, v19)

			v11(v20 < v17 and y < v21)
		end

		local connections = {
			current2:GetPropertyChangedSignal("CanvasPosition"):Connect(updateVisibility),
			current2:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateVisibility),
			current2:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(updateVisibility),
			current:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateVisibility),
			current:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateVisibility)
		}

		local parent = current.Parent

		while parent and parent ~= current2 do
			if parent:IsA("GuiObject") then
				table.insert(connections, parent:GetPropertyChangedSignal("Visible"):Connect(updateVisibility))
			end

			parent = parent.Parent
		end

		table.insert(connections, current2:GetPropertyChangedSignal("Visible"):Connect(updateVisibility))

		task.defer(updateVisibility)

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, {})

	if props.subscriptionId then
		v15 = Icons.Robux
		v16 = true
	end

	local v17 = props.item

	if v17 then
		if props.item.type == "tower" then
			v17 = type(props.gamepassId) == "number"
		else
			v17 = false
		end
	end

	if locked then
		table.insert(priceRows, { icon = Icons.Locked, isRobux = false, text = "LOCKED" })
	elseif props.item and props.item.type == "tower" and props.item.evolutionLevel ~= nil then
		for _, v18 in props.costs or {} do
			local costPriceRow = getCostPriceRow(v18)

			if costPriceRow then
				table.insert(priceRows, costPriceRow)
			end
		end

		table.sort(priceRows, function(a, b): boolean
			local v18 = v5[a.currency] or 1e999
			local v19 = v5[b.currency] or 1e999

			if v18 == v19 then
				return tostring(a.currency) < tostring(b.currency)
			end

			return v18 < v19
		end)
	elseif v17 then
		local text

		if type(props.gamepassPrice) == "number" then
			text = Comma(props.gamepassPrice)
		else
			text = tostring(props.gamepassPrice or "...")
		end

		for _, v18 in props.costs or {} do
			local costPriceRow = getCostPriceRow(v18)

			if costPriceRow then
				table.insert(priceRows, costPriceRow)
			end
		end

		table.insert(priceRows, { isRobux = true, text = text })
	end

	if #priceRows == 0 then
		table.insert(priceRows, { icon = v15, isRobux = v16, text = price })
	end

	local sequence, v18 = useGroupAnimation({
		onSelected = useAnimation({
			outlineTransparency = Spring({ target = 0, damper = 1, speed = 27.5 }),
			borderTransparency = Spring({ target = 0.75, damper = 1, speed = 27.5 }),
			buttonScale = Spring({ target = 0.95, damper = 1, speed = 40 }),
			iconScale = Spring({ target = 1, damper = 1, speed = 40 })
		}),
		onHovered = useAnimation({
			outlineTransparency = Spring({ target = 0, damper = 1, speed = 27.5 }),
			borderTransparency = Spring({ target = 0.65, damper = 1, speed = 27.5 }),
			buttonScale = Spring({ target = 1.05, damper = 1, speed = 40 }),
			iconScale = Spring({ target = 1.05, damper = 1, speed = 25 })
		}),
		onDefault = useAnimation({
			outlineTransparency = Spring({ target = 1, damper = 1, speed = 27.5 }),
			borderTransparency = Spring({ target = 0, damper = 1, speed = 27.5 }),
			buttonScale = Spring({ target = 1, damper = 1, speed = 40 }),
			iconScale = Spring({ target = 1, damper = 1, speed = 10 })
		}),
		onDisabled = useAnimation({
			outlineTransparency = Spring({ target = 1, damper = 1, speed = 27.5 }),
			borderTransparency = Spring({ target = 0, damper = 1, speed = 27.5 }),
			buttonScale = Spring({ target = 0, damper = 1, speed = 40 }),
			iconScale = Spring({ target = 1, damper = 1, speed = 40 })
		})
	}, { outlineTransparency = 1, borderTransparency = 0, buttonScale = 0, iconScale = 1 })

	useBindings(function(p, p2, p3)
		if p3 then
			if p2 then
				v18("onSelected")
			elseif p then
				v18("onHovered")
			else
				v18("onDefault")
			end
		else
			v18("onDisabled")
			v7(false)
			v9(false)
		end
	end, { v6, v8, v10 }, {})

	local v19 = usesMainButtonInteraction(props)

	local v20 = Sift.Dictionary.join({
		Name = "ShopProduct",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(0.3, 0.3),
		Position = UDim2.fromScale(0, 0),
		AnchorPoint = Vector2.new(0, 0),
		[React.Event.MouseButton1Down] = v19 and function()
			v9(true)
		end or nil,
		[React.Event.MouseButton1Up] = v19 and function()
			v9(false)
		end or nil,
		[React.Event.MouseEnter] = v19 and function()
			v7(true)
		end or nil,
		[React.Event.MouseLeave] = v19 and function()
			v7(false)
			v9(false)
		end or nil
	}, props.native or {}, {
		Name = props.Name,
		LayoutOrder = props.LayoutOrder,
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		ref = ref
	})

	local productVisualComponent = getProductVisualComponent(props)
	local v21

	if v19 then
		v21 = { Active = true, Selectable = true, AutoButtonColor = false }

		v21[React.Event.Activated] = function()
			v12()

			local item = props.item

			if owned or locked and not v13 then
				return
			end

			local previewData = nil
			local canPreview = canFocusItem(item) -- inferred equivalent call

			if canPreview then
				previewData = {
					type = item.type,
					name = 0,
					displayName = 0,
					description = 0,
					skin = 0,
					rarity = 0,
					cost = 0,
					costs = 0,
					gamepassId = 0,
					giftId = 0,
					purchase = 0,
					owned = 0,
					locked = 0,
					lockedMessage = 0,
					evolvesFrom = 0,
					evolutionLevel = 0,
					unlockRequirement = 0
				}
				previewData.name = getFocusItemName(item) or "" -- inferred equivalent call
				previewData.displayName = props.productName
				previewData.description = props.description
				previewData.skin = item.skin
				local rarity

				if item and item.type == "tower" and item.category then
					rarity = item.category
				elseif item then
					rarity = item.rarity or nil
				end

				previewData.rarity = rarity
				previewData.cost = getFocusCost(props.cost) -- inferred equivalent call
				previewData.costs = props.costs
				previewData.gamepassId = props.gamepassId
				previewData.giftId = props.giftId
				previewData.purchase = props.purchase
				previewData.owned = owned
				previewData.locked = locked
				previewData.lockedMessage = props.lockedMessage
				previewData.evolvesFrom = item.evolvesFrom
				previewData.evolutionLevel = item.evolutionLevel
				previewData.unlockRequirement = item.unlockRequirement

				if item.type == "crate" and arePaidRandomItemsRestricted() then
					ShopFocusStore.setShopFocusData(previewData)
					ViewController:setView("ShopFocus")
					return
				end
			end

			if not props.purchase then
				return
			end

			if props.merchProduct then
				props.purchase()
				return
			end

			if props.purchasePrompt then
				local v22 = props

				if v22.item or v22.gamepassId == nil and v22.productId == nil and v22.subscriptionId == nil then
					props.purchasePrompt({
						selectedItem = props.productName or props.Name or "Product",
						displayName = props.productName,
						type = getPurchasePromptType(props), -- inferred equivalent call
						priceData = getPurchasePromptPriceData(props),
						priceDataMode = hasAlternativePaymentOptions(props) and "Options" or "Combined",
						color = Color3.fromRGB(255, 255, 255),
						robuxPurchaseType = (props.gamepassId or props.item and props.item.gamepassId) and "GamePass" or "Product",
						canPreview = canPreview,
						previewData = previewData,
						onPurchase = props.purchase
					})
					return
				end
			end

			props.purchase()
		end
	else
		v21 = { Active = false, Selectable = false }
	end

	local joined = Sift.Dictionary.join(v20, v21)
	local v22 = {
		Visual = createElement(productVisualComponent, {
			product = Sift.Dictionary.join(props, { owned = owned }),
			rarityColor = rarityColor,
			priceText = price,
			priceIcon = v15,
			priceRows = priceRows,
			priceRowsAreAlternatives = priceRowsAreAlternatives,
			currencyIcon = props.currencyIcon,
			isRobuxPrice = v16,
			descriptionText = description,
			sequence = sequence,
			subText = props.subText,
			locked = locked,
			lockedMessage = props.lockedMessage,
			onUnlockRequirementClick = props.onUnlockRequirementClick,
			lockedRobuxPrice = v13 and (props.gamepassPrice or "...") or nil
		}),
		OwnedLabel = 0
	}
	local ownedLabel

	if
		owned
		and productVisualComponent ~= ShopProduct_Gamepass
		and productVisualComponent ~= ShopProduct_Currency
		and not v14
	then
		ownedLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.85, 0.28),
			Text = "OWNED",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			ZIndex = 100
		}, {
			UIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(0, 0, 0),
				Thickness = 0.1,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
			})
		}) or nil
	end

	v22.OwnedLabel = ownedLabel
	return createElement(v19 and "ImageButton" or "Frame", joined, v22)
end

return memo(ShopProduct)