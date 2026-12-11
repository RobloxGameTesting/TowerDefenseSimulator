local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = ReplicatedStorage.Client
local Modules = Client.Modules
local Shared = ReplicatedStorage.Shared
local modules = Shared.Modules
local Packages = ReplicatedStorage.Packages
local Interfaces = Client.Interfaces
local Components = Interfaces.Components
local Hooks = Interfaces.Hooks

local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)

local Comma = require(Modules.Comma)
local CrateDisplayName = require(Interfaces.CrateDisplayName)
local Enum2 = require(modules.Enum)
local EvolutionLock = require(script.Parent.EvolutionLock)
local Icons = require(Interfaces.LegacyInterface.Icons)
local InventoryContext = require(Interfaces.Contexts.InventoryContext)
local RarityColors = require(modules.RarityColors)
local RarityUtil = require(modules.RarityUtil)
local ShopCostUtils = require(modules.ShopCostUtils)
require(Interfaces.Stores.Lobby.ShopFocusStore)
local Troops = require(modules.Asset.Handlers.Troops)

local useCache = require(Hooks.useCache)
local useCrates = require(Hooks.useCrates)
local useFontScale = require(Hooks.useFontScale)
local useMediaQuery = require(Hooks.useMediaQuery)
local useProductInfoMap = require(Hooks.useProductInfoMap)

local memo = React.memo
local useCallback = React.useCallback
local useEffect = React.useEffect
local createElement = React.createElement

local useGroupAnimation = ReactFlow.useGroupAnimation
local useSequenceAnimation = ReactFlow.useSequenceAnimation
local useAnimation = ReactFlow.useAnimation
local Spring = ReactFlow.Spring

local Button = require(Interfaces.Universal.Components.Inventory.Button)
local IconButton = require(Components.IconButton)
require(script.LevelPreviewNavigation)
local LevelPreviewer = require(script.LevelPreviewer)
local PreviewPolicy = require(script.PreviewPolicy)
local Tab = require(script.Tab)
local TextLabel = require(Components.TextLabel)

local color = Color3.fromRGB(21, 24, 46)
local color2 = Color3.fromRGB(75, 255, 84)

local v = utf8.char(57346)

local v2 = {
	[Enum2.TowerCategory.Starter] = Color3.fromRGB(255, 255, 255),
	[Enum2.TowerCategory.Intermediate] = RarityColors[Enum2.SkinRarity.Uncommon],
	[Enum2.TowerCategory.Advanced] = RarityColors[Enum2.SkinRarity.Rare],
	[Enum2.TowerCategory.Hardcore] = RarityColors[Enum2.SkinRarity.Legendary],
	[Enum2.TowerCategory.Evolved] = Color3.fromRGB(0, 208, 212),
	[Enum2.TowerCategory.Exclusive] = RarityColors[Enum2.SkinRarity.Event],
	[Enum2.TowerCategory.Event] = RarityColors[Enum2.SkinRarity.Event]
}

local function titleCase(value) -- 2 equivalent calls inferred from this helper
	if type(value) == "string" and value ~= "" then
		return value:sub(1, 1):upper() .. value:sub(2)
	end

	return ""
end

local function getCostIcon(displayCost) -- 2 equivalent calls inferred from this helper
	local currencyName = ShopCostUtils.getCurrencyName(displayCost.currency)

	if currencyName == "Robux" then
		return nil
	end

	return Icons[currencyName] or Icons.Coins
end

local function getDisplayCosts(itemData)
	local displayCosts = {}

	for _, v3 in ShopCostUtils.normalizeCosts(itemData) do
		if not (ShopCostUtils.getCurrencyName(v3.currency) ~= nil and (type(v3.value) == "number" or ShopCostUtils.getRobuxProductId(v3) ~= nil)) then
			continue
		end

		table.insert(displayCosts, v3)
	end

	return displayCosts
end

local function getPromptPriceData(displayCosts)
	local promptPriceData = {}

	for _, item in displayCosts do
		table.insert(promptPriceData, {
			Type = item.currency,
			Value = item.value,
			Id = ShopCostUtils.getRobuxProductId(item)
		})
	end

	return promptPriceData
end

local function getPurchasePromptType(kind: string) -- 1 equivalent call inferred from this helper
	if kind == "skin" then
		return "Tower Skin"
	elseif kind == "tower" then
		return "Tower"
	elseif kind == "emote" then
		return "Emote"
	elseif kind == "nametag" then
		return "Tag"
	end

	return titleCase(kind) -- inferred equivalent call
end

local function itemOwned(data, itemData): boolean
	if itemData.type == "tower" then
		return (data.towers or {})[itemData.name] ~= nil
	end

	if itemData.type == "skin" then
		return table.find((data.skins or {})[itemData.name] or {}, itemData.skin) ~= nil
	end

	if itemData.type == "emote" then
		return table.find(data.emotes or {}, itemData.name) ~= nil
	end

	return itemData.type == "nametag" and table.find(data.nametags or {}, itemData.name) ~= nil
end

local function getItemLabel(itemData)
	local v3 = (itemData.type == "tower" or itemData.type == "skin") and Troops(itemData.name)

	if not v3 then
		return itemData.displayName or itemData.skin or itemData.name
	end

	if itemData.type == "skin" and itemData.skin then
		local v4 = v3.Properties.SkinData and v3.Properties.SkinData[itemData.skin]

		if v4 and v4.DisplayName and v4.DisplayName ~= "" then
			return v4.DisplayName
		end
	elseif v3.Properties.DisplayName and v3.Properties.DisplayName ~= "" then
		return v3.Properties.DisplayName
	end

	return itemData.displayName or itemData.skin or itemData.name
end

local function getUniversalRarityTab(rarity)
	if rarity == nil then
		return nil
	end

	return {
		text = Enum2.Rarity.ToString(rarity) or tostring(rarity),
		color = RarityUtil.getRarityColor(rarity)
	}
end

local function getSkinRarityTab(rarity) -- 1 equivalent call inferred from this helper
	if rarity == nil then
		return nil
	end

	return {
		text = Enum2.SkinRarity.ToString(rarity) or tostring(rarity),
		color = RarityColors[rarity] or color
	}
end

local function getDiscoverableCrateNames(options, name: string?, skin: string?)
	local discoverableCrateNames = {}

	if not (name and skin) then
		return discoverableCrateNames
	end

	for k, v3 in options or {} do
		if not (type(k) == "string" and type(v3) == "table" and v3.Price and type(v3.Contents) == "table") then
			continue
		end

		local content = v3.Contents[skin]

		if not (type(content) == "table" and table.find(content, name)) then
			continue
		end

		table.insert(discoverableCrateNames, k)
	end

	table.sort(discoverableCrateNames)

	return discoverableCrateNames
end

local function getMetadataTabs(itemData, p)
	local metadataTabs = {}
	local kind = itemData.type
	local v3

	if kind == "tower" or kind == "skin" then
		v3 = Troops(itemData.name)
	end

	local v4 = v3 and v3.Properties.Category

	if not v4 then
		v4 = if kind == "tower" then itemData.rarity else nil
	end

	if kind == "skin" then
		local v5 = v3 and itemData.skin and v3.Properties.SkinData and v3.Properties.SkinData[itemData.skin]
		local rarity = v5 and v5.Rarity
		local v6

		if rarity == nil then
			v6 = getUniversalRarityTab(itemData.rarity)
		else
			v6 = getSkinRarityTab(rarity) -- inferred equivalent call
		end

		if v6 then
			table.insert(metadataTabs, v6)
		end

		table.insert(metadataTabs, { text = "Skin", color = color })

		for _, v7 in getDiscoverableCrateNames(p, itemData.name, itemData.skin) do
			local v8 = p[v7]
			table.insert(metadataTabs, {
				text = CrateDisplayName.withSuffix(v7, v8),
				color = RarityColors[v8.Rarity] or color
			})
		end
	elseif kind == "tower" then
		table.insert(metadataTabs, { text = "Tower", color = color })
	else
		local universalRarityTab = getUniversalRarityTab(itemData.rarity)

		if universalRarityTab then
			table.insert(metadataTabs, universalRarityTab)
		end

		table.insert(metadataTabs, { text = titleCase(kind), color = color }) -- inferred equivalent call
	end

	if kind == "tower" and v4 then
		table.insert(metadataTabs, {
			text = Enum2.TowerCategory.ToString(v4) or tostring(v4),
			color = v2[v4]
		})
	end

	return metadataTabs
end

local function PreviewInfo(props)
	local itemData = props.itemData
	local itemLabel = getItemLabel(itemData)
	local metadataTabs = getMetadataTabs(itemData, useCrates())
	local v3 = InventoryContext.useInventory()
	local v4 = useCache("TowerExp", {})
	local disabled = itemData.owned == true or itemOwned(v3, itemData)
	local v5 = EvolutionLock.isLocked(itemData, v3, v4) and not disabled
	local levelPreview = PreviewPolicy.hasLevelPreview(itemData, v5)
	local text

	if v5 then
		text = EvolutionLock.getLockedMessage(itemData, itemLabel)
	else
		text = itemData.description or ""
	end

	local v6 = text ~= ""
	local v7 = levelPreview or v6

	local displayCosts = getDisplayCosts(itemData)
	local v8 = nil

	for _, displayCost in displayCosts do
		v8 = ShopCostUtils.getRobuxProductId(displayCost)

		if v8 then
			break
		end
	end

	local _, v9, v10 = useProductInfoMap()
	local v11

	if v8 then
		local v12
		v12, v11 = v9(v8, Enum.InfoType.Product)
	else
		v11 = nil
	end

	local gamepassId = itemData.gamepassId
	local v12

	if gamepassId then
		local v13
		v13, v12 = v9(gamepassId, Enum.InfoType.GamePass)
	else
		v12 = nil
	end

	useEffect(function()
		if v8 and not v11 then
			v10(v8, Enum.InfoType.Product)
		end

		if gamepassId and not v12 then
			v10(gamepassId, Enum.InfoType.GamePass)
		end
	end, { v10, gamepassId, v12, v8, v11 })

	local onClick = useCallback(function()
		if v8 and itemData.purchase then
			itemData.purchase()
		elseif props.purchasePrompt then
			props.purchasePrompt({
				selectedItem = itemData.name,
				displayName = itemLabel,
				type = getPurchasePromptType(itemData.type), -- inferred equivalent call
				priceData = getPromptPriceData(displayCosts),
				color = color2,
				robuxPurchaseType = "Product",
				onPurchase = itemData.purchase,
				canPreview = false
			})
		elseif itemData.purchase then
			itemData.purchase()
		end
	end, { displayCosts, itemData, itemLabel, props.purchasePrompt, v8 })

	local onClick2 = useCallback(function()
		if not gamepassId then
			return
		end

		MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, gamepassId)
	end, { gamepassId })

	local v13, v14 = useGroupAnimation({
		enabled = useSequenceAnimation({
			{
				timestamp = 0,
				containerPosition = Spring({ target = 1, speed = 15, damper = 0.5 }),
				transparencyProgressBG = Spring({ target = 0.25, speed = 15, damper = 1 }),
				scaleProgress = Spring({ target = 1, speed = 12, damper = 0.6 }),
				closePosition = Spring({ target = -0.1, speed = 12, damper = 0.5 })
			},
			{
				timestamp = 0.05,
				transparencyProgressHeader = Spring({ target = 0.75, speed = 15, damper = 1 }),
				headerPosition = Spring({ target = 0, speed = 15, damper = 0.5 }),
				headerScale = Spring({ target = 1, speed = 12, damper = 0.5 })
			},
			{
				timestamp = 0.1,
				headerTextPosition = Spring({ target = 0, speed = 12, damper = 0.5 }),
				transparencyProgressText = Spring({ target = 0, speed = 15, damper = 1 }),
				descriptionPosition = Spring({ target = 0.175, speed = 15, damper = 0.5 }),
				previewPosition = Spring({ target = 0.575, speed = 15, damper = 0.5 }),
				buttonsPosition = Spring({
					target = v7 and 0.925 or 0.735,
					speed = 14,
					damper = 0.4
				})
			},
			{
				timestamp = 0.3,
				tabsPosition = Spring({ target = 0, speed = 14, damper = 0.4 }),
				tabsTransparencyProgress = Spring({ target = 0, speed = 15, damper = 1 })
			}
		}),
		disabled = useAnimation({})
	}, {
		containerPosition = 3,
		transparencyProgressText = 1,
		transparencyProgressBG = 1,
		transparencyProgressHeader = 1,
		tabsTransparencyProgress = 1,
		closePosition = -0.5,
		headerPosition = 0.5,
		buttonsPosition = 1.5,
		headerTextPosition = -0.1,
		descriptionPosition = 1,
		tabsPosition = -0.1,
		previewPosition = 1,
		scaleProgress = 1.1,
		headerScale = 1.2
	})

	useEffect(function()
		v14("enabled")
	end, {})

	local children = {
		UIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0.0125, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		})
	}

	for k, metadataTab in metadataTabs do
		children[`Tab_{k}`] = createElement(Tab, {
			color = metadataTab.color,
			layoutOrder = k,
			text = metadataTab.text,
			transparency = v13.tabsTransparencyProgress
		})
	end

	local function getCostText(displayCost)
		local currencyName = ShopCostUtils.getCurrencyName(displayCost.currency)

		if currencyName == "Free" then
			return "Free"
		end

		if currencyName == "Robux" then
			local v15

			if ShopCostUtils.getRobuxProductId(displayCost) then
				v15 = not (v11 and v11.PriceInRobux) and "..." or Comma(v11.PriceInRobux)
			else
				v15 = type(displayCost.value) ~= "number" and "" or Comma(displayCost.value)
			end

			return `{v} {v15}`
		elseif type(displayCost.value) == "number" then
			return (Comma(displayCost.value))
		else
			return ""
		end
	end

	local children2 = {}

	if not (disabled or v5) then
		for i = 2, #displayCosts do
			local displayCost = displayCosts[i]
			local layoutOrder = i * 3
			local costIcon = getCostIcon(displayCost) -- inferred equivalent call
			children2[`Separator_{i}`] = createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
				LayoutOrder = layoutOrder - 2,
				Text = "+",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				Size = UDim2.fromScale(0, 0.55)
			}, {
				UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
					AspectRatio = 0.6
				}),
				UIStroke = createElement("UIStroke", {
					Color = Color3.fromRGB(0, 0, 0),
					Thickness = 1.5,
					Transparency = 0.5
				})
			})

			if costIcon then
				local formatted = `Icon_{i}`

				if type(costIcon) == "number" then
					costIcon = `rbxassetid://{costIcon}`
				end

				children2[formatted] = createElement("ImageLabel", {
					BackgroundTransparency = 1,
					Image = costIcon,
					LayoutOrder = layoutOrder - 1,
					Size = UDim2.fromScale(0.7, 0.7)
				}, {
					UIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
				})
			end

			children2[`Value_{i}`] = createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
				LayoutOrder = layoutOrder,
				Size = UDim2.fromScale(0, 0.55),
				Text = getCostText(displayCost),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true
			}, {
				UIStroke = createElement("UIStroke", {
					Color = Color3.fromRGB(0, 0, 0),
					Thickness = 1.5,
					Transparency = 0.5
				})
			})
		end
	end

	local displayCost = displayCosts[1]
	local v15

	if v12 and v12.PriceInRobux then
		v15 = `{v} {Comma(v12.PriceInRobux)}`
	else
		v15 = `{v} ...`
	end

	local v16 = not useMediaQuery("large")

	local textSize = useFontScale({ size = 25, scale = 1 })

	local v17 = {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = v16 and UDim2.fromScale(0.5, 1) or UDim2.fromScale(0.5, 0.975),
		BackgroundTransparency = 1,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = v16 and UDim2.fromScale(0.45, 0.45) or UDim2.new(0.3, 100, 0.3, 100)
	}
	local v18 = {
		UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 3 }),
		UIScale = createElement("UIScale", { Scale = v13.scaleProgress }),
		GradientBackground = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = v13.containerPosition:map(function(p: number)
				return UDim2.fromScale(0.5, p / 2)
			end),
			Size = UDim2.fromScale(0.975, 1),
			BackgroundTransparency = v13.transparencyProgressBG:map(function(p: number)
				return p
			end),
			ZIndex = -100,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		}, {
			UIGradient = createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, 0.2),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(0.8, 0.2),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			UIStroke = createElement(
				"UIStroke",
				{ Color = Color3.fromRGB(255, 255, 255), Thickness = 2, Transparency = 0.85 },
				{
					UIGradient = createElement("UIGradient", {
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.5, 0),
							NumberSequenceKeypoint.new(1, 1)
						})
					})
				}
			)
		}),
		ContentFrame = 0
	}

	local v19 = {
		Size = UDim2.fromScale(0.9, 0.975),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = v13.containerPosition:map(function(p: number)
			return UDim2.fromScale(0.5, 0) + UDim2.fromScale(0, p / 2)
		end),
		BackgroundTransparency = 1
	}

	local children3 = {
		UIScale = createElement("UIScale", { Scale = v13.scaleProgress }),
		HeaderFrame = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = v13.headerPosition:map(function(p: number)
				return UDim2.fromScale(0.5, p)
			end),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1
		}, {
			TopBackingFrame = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.fromScale(1.1, 0.325),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = v13.transparencyProgressHeader:map(function(p: number)
					return p
				end),
				BorderSizePixel = 0,
				ZIndex = -1
			}, {
				UIGradient = createElement("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.025, 0),
						NumberSequenceKeypoint.new(1, 1)
					}),
					Rotation = 0
				})
			}),
			ItemLabel = createElement(TextLabel, {
				AnchorPoint = Vector2.new(0, 0),
				Position = v13.headerTextPosition:map(function(p: number)
					return UDim2.fromScale(p, 0.03)
				end),
				Size = UDim2.fromScale(0.4, 0.125),
				BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left,
				Text = itemLabel,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextTransparency = v13.transparencyProgressText:map(function(p: number)
					return p
				end),
				FontFace = Font.fromName("Montserrat", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal),
				StrokeTransparency = v13.transparencyProgressText:map(function(p: number)
					return p
				end),
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				StrokeThickness = 0.075,
				TextScaled = true
			}),
			TabCollection = createElement("Frame", {
				Size = UDim2.fromScale(0.9, 0.1),
				Position = v13.tabsPosition:map(function(p: number)
					return UDim2.fromScale(p, 0.18)
				end),
				AnchorPoint = Vector2.new(0, 0),
				BackgroundTransparency = 1
			}, children)
		}),
		PurchaseButtons = 0,
		DescriptionLabel = 0,
		LevelPreviewer = 0,
		CloseButton = 0
	}

	local v20 = {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = v13.buttonsPosition:map(function(p: number)
			return UDim2.fromScale(0.5, p)
		end),
		Size = UDim2.fromScale(1, v7 and 0.15 or 0.25),
		BackgroundTransparency = 1
	}

	local v21 = {
		UIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0.025, 0)
		}),
		CurrencyButton = 0,
		GamepassButton = 0
	}
	local currencyButton

	if displayCost then
		local v22 = {
			automaticSize = Enum.AutomaticSize.X,
			color = 0,
			disabled = 0,
			dontScale = true,
			icon = 0,
			layoutOrder = 1,
			onClick = 0,
			size = 0,
			text = 0,
			textSize = 20
		}
		local color3

		if disabled or v5 then
			color3 = Color3.fromRGB(108, 108, 108)
		else
			color3 = color2
		end

		v22.color = color3

		v22.disabled = disabled or v5
		local icon

		if not disabled then
			if v5 then
				icon = Icons.Locked
			else
				icon = getCostIcon(displayCost) -- inferred equivalent call
			end
		end

		v22.icon = icon

		v22.onClick = onClick
		v22.size = UDim2.fromScale(0, 1)
		v22.text = disabled and "OWNED" or v5 and "LOCKED" or getCostText(displayCost)
		currencyButton = createElement(Button, v22, children2) or nil
	end

	v21.CurrencyButton = currencyButton
	local gamepassButton

	if gamepassId then
		local v22 = {
			automaticSize = Enum.AutomaticSize.X,
			color = 0,
			disabled = 0,
			dontScale = true,
			layoutOrder = 2,
			onClick = 0,
			size = 0,
			text = 0,
			textSize = 20
		}
		local color3

		if disabled then
			color3 = Color3.fromRGB(108, 108, 108)
		else
			color3 = color2
		end

		v22.color = color3
		v22.disabled = disabled

		v22.onClick = onClick2
		v22.size = UDim2.fromScale(0, 1)
		v22.text = disabled and "OWNED" or v15
		gamepassButton = createElement(Button, v22) or nil
	end

	v21.GamepassButton = gamepassButton
	children3.PurchaseButtons = createElement("Frame", v20, v21)

	children3.DescriptionLabel = createElement(TextLabel, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = v13.descriptionPosition:map(function(p: number)
			return UDim2.fromScale(0.5, p)
		end),
		Size = UDim2.fromScale(0.9, 0.75),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = text,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		TextTransparency = v13.tabsTransparencyProgress:map(function(p: number)
			return p
		end),
		StrokeTransparency = v13.tabsTransparencyProgress:map(function(p: number)
			return p
		end),
		StrokeThickness = 1.5,
		TextScaled = false,
		TextWrapped = true,
		TextSize = textSize,
		Visible = not levelPreview and v6
	})
	local levelPreviewer

	if levelPreview then
		levelPreviewer = createElement(LevelPreviewer, {
			config = props.previewConfig,
			levelName = props.levelName,
			native = {
				Position = v13.previewPosition:map(function(p: number)
					return UDim2.fromScale(0.5, p)
				end)
			},
			onNext = props.onNextLevel,
			onPathSelected = props.onPathSelected,
			onPrevious = props.onPreviousLevel,
			pathOptions = props.pathOptions,
			state = props.previewState
		})
	end

	children3.LevelPreviewer = levelPreviewer

	children3.CloseButton = createElement(IconButton, {
		Position = v13.closePosition:map(function(p: number)
			return UDim2.fromScale(1, p)
		end),
		Size = UDim2.fromScale(0.2, 0.2),
		AspectRatio = 1,
		AnchorPoint = Vector2.new(1, 0),
		Color = Color3.fromRGB(255, 60, 60),
		Clicked = props.onClose or function() end,
		Transparency = 0,
		ZIndex = 10
	})
	v18.ContentFrame = createElement("Frame", v19, children3)
	return createElement("Frame", v17, v18)
end

return memo(PreviewInfo)