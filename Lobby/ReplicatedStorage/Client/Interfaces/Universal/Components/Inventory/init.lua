local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local ArcheTitle = require(script.ArcheTitle)
local Button = require(script.Button)
local CatgoryFrame = require(script.CatgoryFrame)
local Comma = require(ReplicatedStorage.Client.Modules.Comma)

local ConsumablePreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.ConsumablePreview)
local CosmeticPreview = require(script.CosmeticPreview)
local CrateDisplayName = require(ReplicatedStorage.Client.Interfaces.CrateDisplayName)
local CratePreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.CratePreview)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local DescriptionHolder = require(script.DescriptionHolder)
local DisplayPannel = require(script.DisplayPannel)
local DisplayTitle = require(script.DisplayTitle)
local EmptyCrates = require(script.EmptyCrates)
local ExtraButton = require(script.ExtraButton)
local FilterButton = require(script.FilterButton)
local FilterList = require(script.FilterList)
local GridComponent = require(script.GridComponent)
local HotbarFrameHolder = require(script.HotbarFrameHolder)
local HudCurrency = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Hud.HudCurrency)
local IconButton = require(ReplicatedStorage.Client.Interfaces.Components.IconButton)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local InventoryItem = require(script.InventoryItem)
local ItemScrollingFrame = require(script.ItemScrollingFrame)
local Level = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Level)

local CustomSkinRarityComponent = require(script.Parent.CustomSkinRarityComponent)
local Loadouts = require(script.Loadouts)
local NavButton = require(script.NavButton)
local Navigation = require(script.Navigation)

local PVPTowerInventoryHotbar = require(ReplicatedStorage.Client.Interfaces.Game.Components.PVP.PVPTowerInventoryHotbar)
local RarityColors = require(ReplicatedStorage.Shared.Modules.RarityColors)
local RemainingAmount = require(script.RemainingAmount)
local SearchBar = require(script.SearchBar)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local TabButton = require(script.TabButton)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local TowerDisplayName = require(ReplicatedStorage.Shared.Modules.TowerDisplayName)
local TowerPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.TowerPreview)
local TowerStats = require(script.TowerStats)
local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)
local WindowFrame = require(script.WindowFrame)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)
local otherItemsFrame = require(script.otherItemsFrame)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useAspectRatio = require(ReplicatedStorage.Client.Interfaces.Hooks.useAspectRatio)

require(ReplicatedStorage.Client.Interfaces.Hooks.useAvailableCosmetics)
local useGameType = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameType)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)
local usePreferredInput = require(ReplicatedStorage.Client.Interfaces.Hooks.usePreferredInput)

local createElement = React.createElement
local useMemo = React.useMemo
local memo = React.memo

local v = utf8.char(57346)

local v2 = { Towers = true, Crates = false, Cosmetics = false, Items = true }

local v3 = { Crates = UDim2.fromScale(1, 1) }

local v4 = {
	Crates = UDim2.fromScale(0.2493, 0.666667)
}

local v5 = { Crates = UDim2.fromScale(0.135, 0.5) }

local v6 = { Crates = UDim2.fromScale(0.272, 0.5) }

local colors = {
	[Enum2.CurrencyType.Coins] = Color3.fromRGB(80, 255, 86),
	[Enum2.CurrencyType.Robux] = Color3.fromRGB(60, 255, 73),
	[Enum2.CurrencyType.Gems] = Color3.fromRGB(219, 16, 255)
}

local v7 = {
	[Enum2.CrateCategory.Default] = Enum2.SkinRarity.Common,
	[Enum2.CrateCategory.Robux] = Enum2.SkinRarity.Uncommon,
	[Enum2.CrateCategory.Consumables] = Enum2.SkinRarity.Utility
}

local v8 = {
	[Enum2.CrateCategory.Default] = 1,
	[Enum2.CrateCategory.Robux] = 2,
	[Enum2.CrateCategory.Consumables] = 3
}

local function getInventoryCrateCategory(category) -- 1 equivalent call inferred from this helper
	if category == Enum2.CrateCategory.Robux then
		return Enum2.CrateCategory.Robux
	end

	if category == Enum2.CrateCategory.Consumables then
		return Enum2.CrateCategory.Consumables
	end

	return Enum2.CrateCategory.Default
end

local v9 = {
	emotes = 1,
	totems = 3,
	tags = 2,
	flairs = 4,
	stickers = 5
}

local function doesntContain(value, value2): boolean
	return not string.find(value:lower(), value2:lower(), 1, true)
end

local function getTowerDisplayName(p) -- 2 equivalent calls inferred from this helper
	if p then
		return TowerDisplayName.fromAsset(p, nil)
	end

	return ""
end

local function getTowerSkinDisplayName(tower, p) -- 1 equivalent call inferred from this helper
	if not p then
		return ""
	end

	local v10 = tower and Troops(tower)
	local properties = v10 and v10.Properties
	local v11 = properties and properties.SkinData and properties.SkinData[p]

	return v11 and v11.DisplayName or p
end

local function Inventory(props)
	local state, setState = React.useState(false)
	local v10, setDescriptionSize = React.useBinding(Vector2.new(0, 0))
	local v11 = usePreferredInput()
	local scale = useAspectRatio()
	local v12 = v11 == Enum.PreferredInput.Touch

	local v13 = useGameType() == "Game"

	local v14 = v12 and not useMediaQuery("medium")
	local state2, setState2 = React.useState(nil)

	local color = Color3.new(1, 1, 1)

	local children = {}

	local v15 = useMemo(function()
		local clones = {}

		for k, tower in props.towers do
			local clone = tbl.clone(tower)

			tbl.sort(clone.towers, function(p, p2): boolean
				if p.price == p2.price then
					return p.towerName < p2.towerName
				end

				return p.price < p2.price
			end)

			clones[k] = clone
		end

		return clones
	end, { props.towers })

	local v16 = useMemo(function()
		local v16 = {}

		for k, towerData in v15 do
			tbl.insert(v16, { catg = k, towerData = towerData })
		end

		tbl.sort(v16, function(p, p2): boolean
			local layOutOrder = p.towerData.layOutOrder or 0
			local layOutOrder2 = p2.towerData.layOutOrder or 0

			if layOutOrder == layOutOrder2 then
				return tostring(p.catg) < tostring(p2.catg)
			end

			return layOutOrder < layOutOrder2
		end)

		return v16
	end, { v15 })

	local displayName = props.selectedTowerStats
		and next(props.selectedTowerStats)
		and props.selectedTowerStats.Properties
		and props.selectedTowerStats.Properties.DisplayName
		or props.selectedTower
	children.catg = createElement(CatgoryFrame, {
		layOutOrder = -100,
		title = `{displayName} Skins`
	})

	local towerSkins = props.towerSkins or {}
	local towerSkins2 = {}
	local v17 = true
	local children2 = {}
	local count = 0
	local children3 = {}

	local children4 = {}
	local stats = {}
	local v18 = ""
	local children5 = {}

	for k, towerSkin in towerSkins do
		for _, filter in props.filterList do
			if filter.active then
				v17 = false
			end

			if filter.active and Enum2.SkinRarity.ToString(towerSkin.Rarity) == filter.filterName then
				towerSkins2[k] = towerSkin
			end
		end
	end

	local children6 = {}
	towerSkins2 = v17 and towerSkins or towerSkins2

	for k, v19 in towerSkins2 do
		local equipped = v19.Equipped or false
		local owned = v19.Owned or false

		if props.selectedSkin == k then
			if not v13 and props.onPreviewTowerSkin then
				children2.PREVIEW = createElement(Button, {
					textSize = 22,
					text = "PREVIEW",
					color = Color3.fromRGB(255, 158, 32),
					icon = nil,
					onClick = props.onPreviewTowerSkin,
					layoutOrder = -99
				})
			end

			if v19.Price and not v13 then
				local giftId = v19.Price.GiftId

				if giftId then
					children2[giftId] = createElement(Button, {
						textSize = 22,
						text = "GIFT",
						icon = Icons.Gift,
						color = Color3.fromRGB(255, 158, 32),
						onClick = function()
							props.promptGift(giftId)
						end,
						layoutOrder = 0
					})
				end

				if not owned then
					children2[v19.Price.Id] = createElement(Button, {
						textSize = 22,
						text = `{v} {v19.Price.Value}`,
						color = Color3.fromRGB(80, 255, 86),
						onClick = function()
							props.purchasePrompt({
								selectedItem = props.selectedSkin,
								type = "Tower Skin",
								priceData = v19.Price,
								icon = Icons[Enum2.CurrencyType.ToString(v19.Price.Type)],
								color = colors[v19.Price.Type] or Color3.fromRGB(80, 255, 86),
								purchaseItem = function() end,
								cancelPurchase = function()
									props.popUp(nil)
								end
							})
						end,
						layoutOrder = -100
					})
				end
			elseif v19.Price and v13 then
				children2.LOCKED = createElement(Button, {
					textSize = 22,
					text = "LOCKED",
					color = Color3.fromRGB(108, 108, 108),
					icon = Icons.Locked,
					onClick = function() end,
					layoutOrder = -100
				})
			end

			if owned then
				if k == "Default" and equipped then
					children2.LOCKED_DEFAULT = createElement(Button, {
						textSize = 22,
						text = "LOCKED",
						icon = Icons.Locked,
						color = Color3.fromRGB(158, 158, 158)
					})
				else
					children2.OWNED = createElement(Button, {
						textSize = 22,
						text = equipped and "UNEQUIP" or "EQUIP",
						color = equipped and Color3.fromRGB(158, 158, 158) or Color3.fromRGB(80, 255, 86),
						onClick = function()
							props.toggleEquipTowerSkin()
						end,
						layoutOrder = -100
					})
				end
			elseif not v19.Price then
				if v19.Crate and not v13 then
					children2.GO_TO_CRATE = createElement(Button, {
						textSize = 22,
						text = "CRATE",
						color = Color3.fromRGB(0, 221, 255),
						icon = Icons.Crates,
						onClick = function()
							props.onTabChange("Crates")
							props.selectCrate(v19.Crate)
						end,
						layoutOrder = -100
					})
				else
					children2.LOCKED = createElement(Button, {
						textSize = 22,
						text = "LOCKED",
						color = Color3.fromRGB(108, 108, 108),
						icon = Icons.Locked,
						onClick = function() end,
						layoutOrder = -100
					})
				end
			end
		end

		local displayName2 = v19.DisplayName or k

		children6[displayName2] = createElement(InventoryItem, {
			layOutOrder = v19.layOutOrder,
			towerName = props.selectedTower,
			skin = k,
			forcedText = displayName2,
			owned = owned,
			equiped = equipped,
			selected = props.selectedSkin == k,
			disableSpotlight = true,
			onClick = function()
				props.clickedSkin(k)
			end,
			greenColor = equipped
		})
	end

	children.skinGrid = createElement(GridComponent, {
		layoutOrder = 1,
		scaleMult = v14 and 1.2 or 1,
		forceBottomPadding = true,
		bottomPaddingAdd = 130
	}, children6)

	for _, v19 in v16 do
		local catg = v19.catg
		local towerData = v19.towerData

		if not next(towerData.towers) then
			continue
		end

		count += 1

		children3[catg] = createElement(CatgoryFrame, {
			layOutOrder = count,
			title = Enum2.TowerCategory.ToString(catg),
			catg = catg
		})

		local children7 = {}

		for _, tower in towerData.towers do
			count += 1

			local owned = props.ownedTowers and tbl.find(props.ownedTowers, tower.towerName)
			local skin = props.towerInventory[tower.towerName] and props.towerInventory[tower.towerName].Skin
				or "Default"

			local towerName = tower.towerName
			local v20 = {
				layOutOrder = count,
				towerName = tower.towerName,
				forcedText = getTowerDisplayName(tower.towerName), -- inferred equivalent call
				skin = skin,
				owned = owned,
				equiped = props.equipedTowers and tbl.find(props.equipedTowers, tower.towerName),
				selected = props.selectedTower == tower.towerName,
				onClick = 0
			}
			local v21 = tower

			function v20.onClick()
				props.clickedTower(v21.towerName)
			end

			children7[towerName] = createElement(InventoryItem, v20)
		end

		children3[catg .. "scrolling"] = createElement(GridComponent, {
			layoutOrder = count,
			scaleMult = v14 and 1.5 or 1
		}, children7)
	end

	local title = ""
	local description = ""

	local v19 = props.ownedTowers and next(props.ownedTowers) and tbl.find(props.ownedTowers, props.selectedTower)
	local v20 = props.equipedTowers and next(props.equipedTowers) and tbl.find(props.equipedTowers, props.selectedTower)
	local showResearchButton = props.showResearchButton == true
	local showBuyAllTowerLevelsButton = props.showBuyAllTowerLevelsButton == true
	local v21 = showResearchButton or showBuyAllTowerLevelsButton

	local padding = v21 and { left = UDim.new(0, 18), right = UDim.new(0, 18) } or nil
	local textSize = v21 and 18 or 22

	if props.equipedTowers and props.selectedTab == "Towers" then
		for i = 1, props.pvp and SharedGameConstants.MAX_PVP_TOWER_SLOTS or SharedGameConstants.MAX_TOWER_SLOTS do
			local equipedTower = props.equipedTowers[i]

			children5["tower" .. i] = createElement(PVPTowerInventoryHotbar, {
				LayoutOrder = i,
				Size = UDim2.fromScale(1, 1),
				Container = false,
				name = equipedTower,
				towerInventory = props.towerInventory,
				showPrice = false,
				picked = props.selectedTower == equipedTower,
				clicked = function()
					props.clickedTower(equipedTower)
					props.setSelectedScrollingFrame(equipedTower)
				end,
				dontSpotlight = true,
				isTower = true,
				level = props.level,
				levelLock = SharedGameConstants.TOWER_SLOT_LEVELS[i],
				isGolden = props.goldenTowersEquipped and tbl.find(props.goldenTowersEquipped, equipedTower) ~= nil
			})
		end
	end

	if v19 then
		children4.RESEARCH = showResearchButton and createElement(Button, {
			textSize = 18,
			text = "RESEARCH",
			color = Color3.fromRGB(255, 174, 33),
			icon = nil,
			layoutOrder = 0,
			padding = padding,
			onClick = props.onClickResearch
		})

		children4.BUY_ALL_LEVELS = not showResearchButton and showBuyAllTowerLevelsButton and createElement(Button, {
			textSize = 16,
			text = props.buyAllTowerLevelsButtonText or "BUY ALL LEVELS",
			color = Color3.fromRGB(80, 255, 86),
			icon = nil,
			layoutOrder = 0,
			padding = padding,
			onClick = props.onClickBuyAllTowerLevels
		})

		children4.OWNED = createElement(Button, {
			textSize = textSize,
			text = v20 and "UNEQUIP" or "EQUIP",
			color = v20 and Color3.fromRGB(158, 158, 158) or Color3.fromRGB(80, 255, 86),
			spotLight = not v20 and "DisplayAction" or nil,
			icon = nil,
			layoutOrder = -2,
			padding = padding,
			onClick = function()
				props.toggleEquipTower()
			end
		})

		children4.SKINS = createElement(Button, {
			textSize = textSize,
			text = "SKINS",
			color = Color3.fromRGB(15, 223, 255),
			icon = nil,
			layoutOrder = -1,
			padding = padding,
			onClick = function()
				props.onClickSkins()
			end
		})
	end

	if props.loadingTowerPurchaseData and not v19 then
		children4.LOADING = createElement(Button, {
			textSize = 22,
			text = "",
			loading = true,
			color = Color3.fromRGB(108, 108, 108),
			icon = Icons.Loading,
			layoutOrder = -1
		})
	end

	local v22 = false

	local v23 = props.selectedTowerStats
		and next(props.selectedTowerStats)
		and props.selectedTowerStats.Properties
		and props.selectedTowerStats.Properties.EvolutionLevel ~= nil

	if not v19 then
		if
			props.towerPurchaseData
			and next(props.towerPurchaseData)
			and not (props.loadingTowerPurchaseData or v13)
		then
			if v23 then
				local priceData = {}
				local flag = true
				local flag2 = true

				for _, v24 in props.towerPurchaseData do
					local v25

					if v24.Value == nil then
						v25 = false
					else
						v25 = v24.Type == Enum2.CurrencyType.Coins or v24.Type == Enum2.CurrencyType.Gems
					end

					if not v25 then
						continue
					end

					tbl.insert(priceData, v24)

					if not v24.Eligible then
						flag = false
					end

					local v26

					if v24.Type == Enum2.CurrencyType.Gems then
						v26 = props.gems
					else
						v26 = props.coins
					end

					if v26 < v24.Value then
						flag2 = false
					end
				end

				if flag then
					local v24 = priceData[1]

					local icon2 = v24 and Icons[Enum2.CurrencyType.ToString(v24.Type)]

					local children7 = {}

					for i = 2, #priceData do
						local v25 = priceData[i]
						local icon = Icons[Enum2.CurrencyType.ToString(v25.Type)]
						local layoutOrder = i * 3

						children7[`separator_{i}`] = createElement("TextLabel", {
							AutomaticSize = Enum.AutomaticSize.X,
							BackgroundTransparency = 1,
							FontFace = Font.new(
								"rbxasset://fonts/families/GothamSSm.json",
								Enum.FontWeight.Bold,
								Enum.FontStyle.Normal
							),
							LayoutOrder = layoutOrder - 2,
							Text = "+",
							TextColor3 = Color3.new(1, 1, 1),
							TextSize = 22
						}, {
							uIStroke = createElement("UIStroke", {
								LineJoinMode = Enum.LineJoinMode.Bevel,
								Thickness = 2,
								Transparency = 0.5
							})
						})

						local formatted = `icon_{i}`
						local v26 = {
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundTransparency = 1,
							Image = 0,
							LayoutOrder = 0,
							Size = 0
						}

						if typeof(icon) == "number" then
							icon = `rbxassetid://{icon}`
						end

						v26.Image = icon

						v26.LayoutOrder = layoutOrder - 1
						v26.Size = UDim2.fromScale(0.8, 0.8)
						children7[formatted] = createElement("ImageLabel", v26, {
							uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
						})

						children7[`value_{i}`] = createElement("TextLabel", {
							AutomaticSize = Enum.AutomaticSize.X,
							BackgroundTransparency = 1,
							FontFace = Font.new(
								"rbxasset://fonts/families/GothamSSm.json",
								Enum.FontWeight.Bold,
								Enum.FontStyle.Normal
							),
							LayoutOrder = layoutOrder,
							Text = Comma(v25.Value),
							TextColor3 = Color3.new(1, 1, 1),
							TextSize = 22
						}, {
							uIStroke = createElement("UIStroke", {
								LineJoinMode = Enum.LineJoinMode.Bevel,
								Thickness = 2,
								Transparency = 0.5
							})
						})
					end

					local color2

					if flag2 then
						color2 = Color3.fromRGB(80, 255, 86)
					else
						color2 = Color3.fromRGB(108, 108, 108)
					end

					children4.EVOLVE = createElement(Button, {
						textSize = 22,
						text = not v24 and "EVOLVE" or Comma(v24.Value),
						color = color2,
						icon = icon2,
						layoutOrder = 1,
						padding = { left = UDim.new(0, 34), right = UDim.new(0, 34) },
						onClick = function()
							if flag2 then
								props.purchasePrompt({
									selectedItem = props.selectedTower,
									type = "Evolution",
									priceData = priceData,
									icon = nil,
									color = color2,
									purchaseItem = function() end,
									cancelPurchase = function()
										props.popUp(nil)
									end
								})
							else
								props.cantAfford()
							end
						end
					}, children7)
				else
					local evolvesFrom = props.selectedTowerStats.Properties.EvolvesFrom or "base tower"
					local displayName2 = props.selectedTowerStats.Properties.DisplayName or props.selectedTower

					v18 = `Reach {evolvesFrom} Level {props.selectedTowerStats.Properties.EvolutionLevel} to unlock {displayName2}.`
					color = Color3.fromRGB(36, 36, 36)

					children4.LOCKED = createElement(Button, {
						textSize = 22,
						text = "LOCKED",
						color = Color3.fromRGB(108, 108, 108),
						icon = Icons.Locked,
						layoutOrder = 1
					})
				end
			else
				for k, priceData in props.towerPurchaseData do
					local v24 = true

					if priceData.Type == Enum2.CurrencyType.Gems then
						v24 = props.gems >= priceData.Value
					elseif priceData.Type == Enum2.CurrencyType.Coins then
						v24 = props.coins >= priceData.Value
					end

					local color2 = Color3.fromRGB(108, 108, 108)
					local icon = Icons[Enum2.CurrencyType.ToString(priceData.Type)]
					local text = not priceData.Eligible and "LOCKED" or Comma(priceData.Value)

					if priceData.Eligible then
						color2 = colors[priceData.Type] or color2
					else
						icon = Icons.Locked
					end

					if not priceData.Eligible and props.selectedTowerStats and props.selectedTowerStats.Properties then
						v18 = props.selectedTowerStats.Properties.Price.PreviewText
						color = Color3.fromRGB(36, 36, 36)

						local mapLocked = props.selectedTowerStats.Properties.Price.MapLocked

						if mapLocked then
							v18 = `{string.format(
								"Beat <font color=\"rgb(255,174,33)\">%q</font> to buy this tower.",
								mapLocked
							)}`
							v22 = true
						end
					end

					if priceData.Type == Enum2.CurrencyType.Robux then
						text = `{v} {text}`
						icon = nil
					end

					children4[k] = createElement(Button, {
						textSize = 22,
						text = text,
						color = color2,
						spotLight = color2 == Color3.fromRGB(80, 255, 86) and "DisplayAction" or nil,
						onClick = function()
							if v24 and text ~= "LOCKED" then
								props.purchasePrompt({
									selectedItem = props.selectedTower,
									type = "Tower",
									priceData = priceData,
									icon = icon,
									color = color2,
									purchaseItem = function() end,
									cancelPurchase = function()
										props.popUp(nil)
									end
								})
							else
								props.cantAfford()
							end
						end,
						icon = icon,
						layoutOrder = k
					})
				end
			end
		elseif not props.loadingTowerPurchaseData then
			children4[1] = createElement(Button, {
				textSize = 22,
				text = "UNAVAILABLE",
				color = Color3.fromRGB(108, 108, 108),
				icon = Icons.Locked,
				layoutOrder = 1
			})
		end
	end

	if next(props.selectedTowerStats) then
		title = Enum2.TowerRole.ToString(props.selectedTowerStats.Properties.Role)
		description = props.selectedTowerStats.Properties.Description

		local defaults = props.selectedTowerStats.Stats.Default.Defaults

		if props.goldenEquipped then
			defaults = props.selectedTowerStats.Stats.Golden.Defaults
		end

		for k, default in defaults do
			local v24 = k == "Price" and "Cash" or k

			if not Icons[v24] then
				continue
			end

			local v25 = {
				Cash = 1,
				Limit = 2,
				Damage = 3,
				Cooldown = 4,
				Range = 5,
				SpawnTime = 6
			}

			if default ~= 0 then
				stats[v25[v24]] = {
					title = tostring(default),
					image = Icons[v24],
					sizeMult = v24 == "Cash" and 1.2 or 1
				}
			end
		end
	end

	local crate = props.crates[props.selectedCrate]

	local buttons = useMemo(function()
		local v24 = {}

		if crate and crate.Owned and crate.Owned > 0 then
			v24.OPEN = createElement(Button, {
				textSize = 22,
				text = "OPEN",
				color = Color3.fromRGB(0, 217, 255),
				icon = Icons.Crates,
				onClick = function()
					props.openCrate(props.selectedCrate)
				end,
				layoutOrder = -10
			})
		end

		return v24
	end, { crate, props.openCrate, props.selectedCrate })

	local children10 = useMemo(function()
		local v24 = {}
		local layoutOrder = 0
		local children7 = {}

		for k, crate2 in props.crates do
			local inventoryCrateCategory = getInventoryCrateCategory(crate2.Category) -- inferred equivalent call

			if not v24[inventoryCrateCategory] then
				v24[inventoryCrateCategory] = {}
			end

			v24[inventoryCrateCategory][k] = crate2
		end

		local v25 = {}

		for k in v24 do
			tbl.insert(v25, k)
		end

		tbl.sort(v25, function(p, p2): boolean
			return (v8[p] or Math.huge) < (v8[p2] or Math.huge)
		end)

		for _, v26 in v25 do
			local v27 = v24[v26]
			local forcedRarity = v7[v26] or "1"

			local layOutOrder = layoutOrder + 1
			children7[tostring(v26)] = createElement(CatgoryFrame, {
				layOutOrder = layOutOrder,
				title = Enum2.CrateCategory.ToString(v26),
				color = RarityColors[forcedRarity]
			})

			local v28 = {}
			local children8 = {}

			for k in v27 do
				tbl.insert(v28, k)
			end

			tbl.sort(v28, function(p, p2): boolean
				return p < p2
			end)

			for _, previewName in v28 do
				local v29 = v27[previewName]
				local text = CrateDisplayName.text(previewName, v29)

				layOutOrder += 1
				local v30 = previewName
				children8[previewName] = createElement(InventoryItem, {
					type = "crate",
					forcedText = text,
					previewName = previewName,
					forcedRarity = forcedRarity,
					layOutOrder = layOutOrder,
					owned = v29.Owned and v29.Owned > 0,
					ownedAmount = v29.Owned,
					equiped = false,
					selected = false,
					onClick = function()
						props.selectCrate(v30)
					end,
					noAspect = true
				})
			end

			layoutOrder = layOutOrder + 1
			children7[tostring(v26) .. "items"] = createElement(GridComponent, {
				layoutOrder = layoutOrder,
				CellPadding = function(p)
					return UDim2.fromOffset(30 * p, 30 * p)
				end,
				CellSize = function(p)
					return UDim2.fromOffset(190 * p, 220 * p)
				end,
				scaleMult = v14 and 1.2 or 1
			}, children8)
		end

		return children7
	end, { props.crates })

	local children11 = useMemo(function()
		local v24 = {}

		if
			props.selectedTab ~= "Crates"
			or props.selectedCrate == nil
			or props.crates == nil
			or not props.crates[props.selectedCrate]
		then
			return v24
		end

		local children7 = {}

		local crate2 = props.crates[props.selectedCrate]

		if crate2.Type == "consumables" then
			local v25 = {}

			for _, item in crate2.Contents.Items do
				if not crate2.Weights then
					continue
				end

				for _, entry in crate2.Weights.entries do
					if entry.value.name == item then
						local rarity = entry.value.rarity
						tbl.insert(v25, {
							name = item,
							rarity = rarity,
							weightAmount = entry.weight / crate2.Weights.maxWeight or 0,
							weight = entry.weight
						})
						break
					end
				end
			end

			tbl.sort(v25, function(p, p2): boolean
				return p.weightAmount < p2.weightAmount
			end)

			local displayPercentages = Math.getDisplayPercentages(v25, function(p)
				return p.weight
			end)

			for k, v26 in v25 do
				local name = v26.name
				local v27 = {
					type = "consumable",
					layOutOrder = k,
					forcedText = v26.name,
					forcedRarity = v26.rarity,
					owned = true,
					equiped = false,
					selected = false,
					onClick = function() end,
					greenColor = false,
					noAspect = true,
					cantAnimate = true,
					weightAmount = 0
				}
				local weightAmount

				if props.showCrateOdds then
					weightAmount = displayPercentages[k]
				end

				v27.weightAmount = weightAmount
				children7[name] = createElement(InventoryItem, v27)
			end
		end

		if crate2.Type == "skins" then
			local v25 = {}

			for k, content in crate2.Contents do
				for _, tower in content do
					local weight = 0
					local canUse = false

					local v26 = Troops(tower).Properties.SkinData[k]

					if crate2.Weights then
						for _, entry in crate2.Weights.entries do
							if entry.value.tower == tower and entry.value.skin == k then
								weight = entry.weight
								canUse = true
								break
							end
						end
					end

					local v27 = not crate2.Weights and 1 or crate2.Weights.maxWeight

					local owns = false

					if props.towerInventorySkins then
						for _, towerInventorySkin in props.towerInventorySkins do
							for _, v28 in towerInventorySkin do
								if v28 == tower then
									owns = true
								end
							end
						end
					end

					local weightAmount = not (v27 > 0) and 0 or weight / v27

					tbl.insert(v25, {
						tower = tower,
						skin = k,
						weightAmount = weightAmount,
						weight = weight,
						canUse = canUse,
						rarity = v26 and v26.Rarity,
						owns = owns
					})
				end
			end

			tbl.sort(v25, function(p, p2): boolean
				local rarity = p.rarity and p.rarity or 0
				local rarity2 = p2.rarity and p2.rarity or 0

				if p.weightAmount ~= p2.weightAmount then
					return p.weightAmount > p2.weightAmount
				end

				return rarity ~= rarity2 and tonumber(rarity) > tonumber(rarity2)
			end)

			local displayPercentages = Math.getDisplayPercentages(v25, function(p)
				return p.weight
			end)

			for k, v26 in v25 do
				local towerDisplayName = getTowerDisplayName(v26.tower) -- inferred equivalent call

				local header = crate2.SkinDisplayNames and crate2.SkinDisplayNames[v26.skin]

				if not header then
					local tower = v26.tower
					header = v26.skin
					header = getTowerSkinDisplayName(tower, header) -- inferred equivalent call
				end

				local v27 = v26.skin .. v26.tower
				local v28 = {
					layOutOrder = k,
					towerName = v26.tower,
					skin = v26.skin,
					forcedText = 0,
					owned = 0,
					equiped = false,
					disableSpotlight = true,
					selected = 0,
					onClick = 0,
					greenColor = 0,
					noAspect = true,
					cantAnimate = true,
					onEnter = 0,
					onLeave = 0,
					weightAmount = 0
				}
				local forcedText

				if crate2.SkinDisplayNames then
					forcedText = header
				end

				v28.forcedText = forcedText
				v28.owned = v26.canUse or v26.owns

				v28.selected = props.selectedPreviewItem == `{v26.skin},{v26.tower}`
				function v28.onClick() end
				v28.greenColor = props.owns or false

				function v28.onEnter()
					setState2({ Name = v26.tower, Header = header, Subject = towerDisplayName })
				end

				function v28.onLeave()
					setState2(nil)
				end

				local weightAmount

				if props.showCrateOdds then
					weightAmount = displayPercentages[k]
				end

				v28.weightAmount = weightAmount
				children7[v27] = createElement(InventoryItem, v28)
			end
		end

		v24.crateItems = createElement(GridComponent, {
			layoutOrder = 1,
			CellPadding = function(p)
				return UDim2.fromOffset(40 * p, 40 * p)
			end,
			CellSize = function(p)
				return UDim2.fromOffset(475 / 3 * p, 550 / 3 * p)
			end,
			bottomPadding = true,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			scaleMult = v14 and 1.2 or 1
		}, children7)

		return v24
	end, {
		props.crates,
		props.selectedTab,
		props.selectedCrate,
		props.selectedPreviewItem,
		props.showCrateOdds,
		props.towerInventorySkins
	})

	local v24 = useMemo(function()
		local children7 = {}

		if props.selectedTab ~= "Items" then
			return {}
		end

		for i = 1, SharedGameConstants.MAX_CONSUMABLE_SLOTS do
			local equipedConsumable = props.equipedConsumables[i]

			children7["consumable" .. i] = createElement(PVPTowerInventoryHotbar, {
				LayoutOrder = i,
				Size = UDim2.fromScale(1, 1),
				Container = false,
				name = equipedConsumable,
				showPrice = false,
				picked = equipedConsumable and props.selectedConsumable == equipedConsumable,
				clicked = function()
					props.onClickConsumable(equipedConsumable)
				end,
				isTower = false,
				showConsumables = true,
				dontSpotlight = true
			})
		end

		return children7
	end, { props.equipedConsumables, props.selectedTab, props.selectedConsumable })

	local v25 = useMemo(function()
		if not props.selectedConsumable then
			return nil
		end

		if props.consumables[props.selectedConsumable] then
			return props.consumables[props.selectedConsumable]
		end
	end, { props.selectedConsumable, props.consumables, props.equipedConsumables })

	local buttons2 = useMemo(function()
		local v26 = {}

		if v25 then
			local v27 = props.equipedConsumables and tbl.find(props.equipedConsumables, props.selectedConsumable)

			v26.toggle = createElement(Button, {
				textSize = 22,
				text = v27 and "UNEQUIP" or "EQUIP",
				color = v27 and Color3.fromRGB(158, 158, 158) or Color3.fromRGB(80, 255, 86),
				icon = nil,
				layoutOrder = -1,
				onClick = function()
					props.onEquipConsumable(props.selectedConsumable)
				end
			})
		end

		return v26
	end, { props.selectedConsumable, v25, props.equipedConsumables })

	local v26 = useMemo(function()
		local pvp = props.pvp
		local v26 = {}
		local children7 = {}

		for k, consumable in props.consumables do
			if not v26[consumable.Rarity] then
				v26[consumable.Rarity] = {}
			end

			local v27 = props.equipedConsumables and tbl.find(props.equipedConsumables, k)

			local rarity = tonumber(consumable.Rarity)

			v26[consumable.Rarity][k] = createElement(InventoryItem, {
				type = "consumable",
				forcedText = k,
				forcedRarity = consumable.Rarity,
				owned = pvp and true or consumable.owned > 0,
				ownedAmount = not pvp and (consumable.owned or 0) or nil,
				equiped = v27,
				selected = props.selectedConsumable == k,
				onClick = function()
					props.onClickConsumable(k)
				end,
				greenColor = v27
			})

			if not children7[consumable.Rarity] then
				children7[consumable.Rarity] = createElement(CatgoryFrame, {
					layOutOrder = rarity * 2 - 1,
					title = `{Enum2.ConsumableRarity.ToString(consumable.Rarity)}`
				})
			end
		end

		for k, v27 in v26 do
			children7[k .. "grid"] = createElement(GridComponent, {
				layoutOrder = tonumber(k) * 2,
				scaleMult = v14 and 1.2 or 1
			}, v27)
		end

		return children7
	end, { props.consumables, props.selectedConsumable, props.equipedConsumables, props.pvp })

	local v27 = useMemo(function()
		local children7 = {}
		local children8 = {}

		for k, ticket in props.tickets do
			children7[k] = createElement(InventoryItem, {
				type = "ticket",
				forcedText = k,
				forcedIcon = ticket.icon,
				forcedRarity = Enum2.SkinRarity.Utility,
				owned = ticket.owned > 0,
				ownedAmount = ticket.owned,
				equiped = false,
				selected = props.selectedTicket == k,
				onClick = function()
					props.onClickTicket(k)
				end
			})
		end

		if next(children7) then
			children8.ticketsHeader = createElement(CatgoryFrame, {
				layOutOrder = -1,
				title = "Tickets"
			})

			children8.ticketsGrid = createElement(GridComponent, {
				layoutOrder = 0,
				scaleMult = v14 and 1.2 or 1
			}, children7)
		end

		return children8
	end, { props.tickets, props.selectedTicket })

	local v28 = useMemo(function()
		if props.selectedTicket then
			return props.tickets[props.selectedTicket]
		end

		return nil
	end, { props.selectedTicket, props.tickets })

	local buttons3 = useMemo(function()
		local children7 = {}
		local selectedTicket = props.selectedTicket

		if not (v28 and selectedTicket) then
			return children7
		end

		local text

		if v28.price then
			text = `{v} {Comma(v28.price)}`
		else
			text = v28.loading and "Loading..." or `{v} ...`
		end

		if v28.canPurchase ~= false then
			children7.purchase = createElement(Button, {
				textSize = 22,
				text = text,
				color = Color3.fromRGB(80, 255, 86),
				icon = nil,
				layoutOrder = -1,
				onClick = function()
					props.onPurchaseTicket(selectedTicket)
				end
			})
		end

		if selectedTicket == "Spin" and props.showSpinTicketOdds then
			children7.odds = createElement(Button, {
				textSize = 20,
				text = "Show Odds",
				color = Color3.fromRGB(0, 217, 255),
				icon = nil,
				layoutOrder = 0,
				onClick = props.onShowSpinTicketOdds
			})
		end

		return children7
	end, { props.selectedTicket, v28, props.showSpinTicketOdds, props.onShowSpinTicketOdds })

	local children12 = useMemo(function()
		local result = {}

		for k, v29 in v26 do
			result[k] = v29
		end

		for k, v29 in v27 do
			result[k] = v29
		end

		return result
	end, { v26, v27 })

	local children13 = useMemo(function()
		local v29 = {}
		local layoutOrder = 0
		local result = {}

		for k, v30 in props.cosmetics.inventory do
			tbl.insert(v29, { cat = k, data = v30 })
		end

		tbl.sort(v29, function(p, p2): boolean
			return v9[p.cat] < v9[p2.cat]
		end)

		for _, v30 in v29 do
			local cat = v30.cat
			local data = v30.data

			local layOutOrder = layoutOrder + 1

			local v31 = {}
			local children7 = {}

			for k, v32 in data do
				tbl.insert(v31, { key = k, data = v32 })
			end

			local v32 = cat .. "_catg"
			result[v32] = #v31 > 0 and createElement(CatgoryFrame, {
				layOutOrder = layOutOrder,
				title = cat:sub(1, 1):upper() .. cat:sub(2)
			})

			tbl.sort(v31, function(p, p2): boolean
				local rarity = p.data.Rarity or p.data.rarity
				local rarity2 = p2.data.Rarity or p2.data.rarity

				if rarity and rarity2 then
					return rarity2 < rarity
				end

				return false
			end)

			for k, v50 in v31 do
				local data2 = v50.data
				local key = v50.key
				local name = data2.Name or data2.title or key
				local v51 = false

				if props.cosmetics.equipped[cat] then
					local v52 = props.cosmetics.equipped[cat] == key or false

					v51 = type(props.cosmetics.equipped[cat]) == "table"
						and tbl.find(props.cosmetics.equipped[cat], key)
						and true
						or v52
				end

				children7[key] = createElement(InventoryItem, {
					type = cat,
					cosmeticType = cat,
					forcedText = name,
					previewName = key,
					forcedRarity = cat == "tags" and "1" or data2.Rarity or "1",
					owned = true,
					equiped = v51,
					layOutOrder = k,
					selected = props.selectedCosmetic == key and props.selectedCosmeticType == cat,
					onClick = function()
						props.onSelectCosmetic(key, cat)
					end,
					greenColor = v51,
					noAspect = true
				})
			end

			layoutOrder = layOutOrder + 1

			local v50 = cat .. "_grid"
			local v51

			if #v31 > 0 then
				v51 = createElement(GridComponent, {
					layoutOrder = layoutOrder,
					CellSize = function(p)
						return UDim2.fromOffset(150 * p, 190 * p)
					end,
					CellPadding = function(p)
						return UDim2.fromOffset(15 * p, 30 * p)
					end,
					scaleMult = v14 and 1.3 or 1
				}, children7)
			else
				v51 = false
			end

			result[v50] = v51
		end

		return result
	end, { props.cosmetics, props.selectedCosmetic, props.selectedCosmeticType })

	local v29 = useMemo(function()
		if not props.selectedCosmetic then
			return nil
		end

		local v29 = props.cosmetics.inventory[props.selectedCosmeticType][props.selectedCosmetic]

		if not v29 then
			for k, v30 in props.cosmetics.inventory[props.selectedCosmeticType] do
				if
					k == props.selectedCosmetic
					or v30.Name == props.selectedCosmetic
					or v30.title == props.selectedCosmetic
				then
					return v30
				end
			end
		end

		return v29
	end, { props.selectedCosmetic, props.cosmetics, props.selectedCosmeticType })

	local buttons4 = useMemo(function()
		local children7 = {}

		if not v29 then
			return children7
		end

		local selectedCosmetic = props.selectedCosmetic or v29.Name or v29.title
		local selectedCosmeticType = props.selectedCosmeticType

		local v30 = false

		if props.cosmetics.equipped[selectedCosmeticType] then
			local v31 = props.cosmetics.equipped[selectedCosmeticType] == selectedCosmetic or v30

			v30 = type(props.cosmetics.equipped[selectedCosmeticType]) == "table"
				and tbl.find(props.cosmetics.equipped[selectedCosmeticType], selectedCosmetic)
				and true
				or v31
		end

		if selectedCosmeticType == "stickers" or selectedCosmeticType == "emotes" then
			v30 = false
		end

		if tbl.find({ "totems", "tags" }, selectedCosmeticType) and selectedCosmetic == "Default" and v30 then
			children7.LOCKED_DEFAULT = createElement(Button, {
				textSize = 22,
				text = "LOCKED",
				icon = Icons.Locked,
				color = Color3.fromRGB(158, 158, 158)
			})
		else
			children7.toggle = createElement(Button, {
				textSize = 22,
				text = v30 and "UNEQUIP" or "EQUIP",
				color = v30 and Color3.fromRGB(158, 158, 158) or Color3.fromRGB(80, 255, 86),
				icon = nil,
				layoutOrder = -1,
				onClick = function()
					props.onEquipCosmetic(selectedCosmetic, selectedCosmeticType, v30)
				end
			})
		end

		return children7
	end, { v29, props.cosmetics, props.selectedCosmeticType })

	local goldenEquipped = props.goldenEquipped
	local v30

	if v19 then
		if props.showTowerLevel == true then
			v30 = not props.skinsVisible
		else
			v30 = false
		end
	else
		v30 = v19
	end

	local fragment = React.Fragment
	local v31 = {
		tooltip = state2 and props.Visible and createElement(Tooltip, {
			Name = state2.Name,
			Header = state2.Header,
			Subject = state2.Subject
		}),
		loadouts = props.loadoutsVisible and props.Visible and createElement(Loadouts, {
			loadouts = props.loadouts,
			towerInventory = props.equipedTowers,
			onEquipLoadout = props.onEquipLoadout,
			onRenameLoadout = props.onRenameLoadout,
			onOverrideLoadout = props.onOverrideLoadout,
			onClose = function()
				props.onCloseLoadouts()
			end,
			towersToDisplay = props.towersToDisplay,
			numLoadoutsCanCreate = props.numLoadoutsCanCreate,
			createLoadout = function(p)
				props.createLoadout(p)
			end,
			level = props.level
		}),
		currencyHolder = props.Visible and createElement("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
			Position = v14 and UDim2.new(1, -5, 0, 5) or UDim2.new(1, -100, 0, 30),
			Size = v14 and UDim2.fromScale(0.2, 0.15) or UDim2.fromScale(0.1, 0.1),
			Visible = not v13
		}, {
			uIListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				Padding = UDim.new(0.08, 0)
			}),
			coinsLabel = createElement(HudCurrency, {
				currency = props.coins,
				Size = UDim2.fromScale(0, 0.8),
				AutomaticSize = Enum.AutomaticSize.X,
				AnchorPoint = Vector2.new(0.5, 0.5),
				icon = Icons.Coins,
				name = "Coins",
				LayoutOrder = 0,
				getExtra = true,
				onExtraClick = function()
					props.getMoreCurrency("Coins")
				end
			}),
			gemsLabel = createElement(HudCurrency, {
				currency = props.gems,
				Size = UDim2.fromScale(0, 0.8),
				AutomaticSize = Enum.AutomaticSize.X,
				AnchorPoint = Vector2.new(0.5, 0.5),
				icon = Icons.Gems,
				name = "Gems",
				LayoutOrder = 1,
				getExtra = true,
				onExtraClick = function()
					props.getMoreCurrency("Gems")
				end,
				textColor = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 201, 246)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 100, 234))
				}),
				textStrokeColor = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(107, 36, 94)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(102, 38, 99))
				})
			})
		}),
		Navigation = createElement(Navigation, {
			position = v14 and UDim2.fromScale(0.04, 0.5) or UDim2.fromScale(0.5, 0.08),
			anchorPoint = Vector2.new(0.5, 0.5),
			flipped = v14 and true or false,
			Visible = props.Visible,
			size = v14 and UDim2.fromScale(1, 0.3) or nil,
			paddingX = v14 and 18,
			scaleMult = v14 and 1.2 or 1
		}, {
			TowersButton = createElement(NavButton, {
				icon = Icons.TowersInventory,
				title = "Towers",
				layoutOrder = 1,
				enabled = props.selectedTab == "Towers",
				onClick = props.onTabChange,
				buttonSize = v14 and 1.1 or 1
			}),
			CrateButton = not v13 and createElement(NavButton, {
				icon = Icons.Crates,
				title = "Crates",
				layoutOrder = 1,
				enabled = props.selectedTab == "Crates",
				onClick = props.onTabChange,
				buttonSize = v14 and 1.1 or 1
			}),
			CosmeticsButton = createElement(NavButton, {
				icon = Icons.Stickers,
				title = "Cosmetics",
				layoutOrder = 2,
				enabled = props.selectedTab == "Cosmetics",
				onClick = props.onTabChange,
				buttonSize = v14 and 1.1 or 1
			}),
			ConsumablesButton = createElement(NavButton, {
				icon = Icons.ConsumablesInventory,
				title = "Items",
				layoutOrder = 2,
				enabled = props.selectedTab == "Items",
				onClick = props.onTabChange,
				buttonSize = v14 and 1.1 or 1
			}),
			CloseButton = createElement(
				IconButton,
				{
					Color = Color3.fromRGB(255, 45, 70),
					LayoutOrder = 3,
					Clicked = props.onClose,
					Size = UDim2.fromScale(0.135, 0.135)
				},
				{
					aspectRatio = createElement("UIAspectRatioConstraint", {
						AspectRatio = 1,
						AspectType = Enum.AspectType.ScaleWithParentSize
					})
				}
			)
		}),
		filterInventory = createElement(FilterList, {
			enabled = state and props.Visible,
			list = props.filterList,
			clickedOutside = function()
				setState(false)
			end,
			filterItemChanged = function(p, p2)
				props.filterItemChanged(p, p2)
			end
		}),
		Holder = 0
	}

	local v32 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(v14 and 0.55 or 0.5, v14 and 0.55 or 0.536671),
		Size = UDim2.fromScale(0.512, v14 and 0.95 or 0.75),
		Visible = props.Visible
	}
	local children7 = {
		uiScale = createElement("UIScale", { Scale = scale }),
		returnSkinsButton = 0,
		aspectRatio = 0,
		hotbar = 0,
		Buttons = 0,
		SkinsDisplay = 0,
		TowersDisplay = 0,
		selectedCosmeticsFrame = 0,
		selectedConsumableFrame = 0,
		selectedTicketFrame = 0,
		selectedCrateFrame = 0,
		selectedCrateItemsScrollingFrame = 0,
		windowFrame = 0
	}

	local returnSkinsButton = props.skinsVisible

	if returnSkinsButton then
		if props.selectedTab == "Towers" then
			returnSkinsButton = createElement(Button, {
				textSize = 30,
				position = UDim2.fromScale(0.28, 0.93),
				anchorPoint = Vector2.new(0.5, 0.5),
				size = UDim2.fromScale(0, 0.08),
				text = "Return",
				color = Color3.fromRGB(169, 169, 169),
				onClick = function()
					props.onClickSkins()
				end
			})
		else
			returnSkinsButton = false
		end
	end

	children7.returnSkinsButton = returnSkinsButton

	children7.aspectRatio = createElement("UIAspectRatioConstraint", {
		AspectRatio = 1.75,
		AspectType = Enum2.AspectType.ScaleWithParentSize,
		DominantAxis = Enum2.DominantAxis.Height
	})

	children7.hotbar = v2[props.selectedTab] and not props.hideHotbar and createElement(HotbarFrameHolder, {
		position = v10:map(function(p)
			return UDim2.new(0.78, 0, 0.68, p.Y)
		end),
		anchorPoint = Vector2.new(0.5, 0.5),
		size = UDim2.fromScale(1, v14 and 0.13 or 0.1)
	}, {
		hotbarItems = createElement(
			React.Fragment,
			nil,
			props.selectedTab == "Towers" and children5 or props.selectedTab == "Items" and v24 or {}
		)
	})

	local v52 = {
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(1, 1.03),
		Size = UDim2.fromScale(0.4, 0.4),
		ZIndex = 999,
		Visible = props.selectedTower ~= nil and props.selectedTab == "Towers"
	}

	local skinButton = not v19

	if skinButton then
		local v56 = {
			text = "Skins",
			onClick = function()
				props.onClickSkins()
			end,
			color = 0,
			selected = 0,
			imageTransparency = 0,
			icon = "rbxassetid://140385753065544",
			iconSize = 0
		}
		local color2

		if props.skinsVisible then
			color2 = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(4, 42, 48)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(4, 27, 49))
			})
		else
			color2 = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(15, 223, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(23, 143, 255))
			})
		end

		v56.color = color2

		v56.selected = props.skinsVisible

		v56.iconSize = UDim2.fromScale(0.3, 1)
		skinButton = createElement(ExtraButton, v56)
	end

	children7.Buttons = createElement("Frame", v52, {
		skinButton = skinButton,
		goldenButton = props.isGolden and not props.skinsVisible and createElement(ExtraButton, {
			text = "Golden",
			onClick = function()
				props.onClickGolden()
			end,
			color = goldenEquipped and ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 183, 28)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 230, 42))
			}) or ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(59, 59, 59)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
			}),
			position = v19 and UDim2.fromScale(0.117901, -0.35) or UDim2.fromScale(0.35, -0.2),
			icon = Icons.GoldenPerks,
			imageColor = goldenEquipped and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(80, 80, 80)
		}, {
			glowEffect = goldenEquipped and createElement(CustomSkinRarityComponent, {
				Rarity = Enum2.SkinRarity.GoldenButton
			})
		}),
		towerLevel = v30 and createElement(Level, {
			anchorPoint = Vector2.new(0.5, 0.5),
			position = UDim2.fromScale(0.45, -0.2),
			size = UDim2.fromScale(1, 0.22),
			level = props.towerLevel or 0,
			exp = props.towerExp or 0,
			maxExp = props.towerMaxExp or 1
		})
	})

	children7.SkinsDisplay = createElement(DisplayPannel, {
		Visible = props.skinsVisible and props.selectedTab == "Towers"
	}, {
		towerTitle = createElement(DisplayTitle, {
			title = props.towerSkins[props.selectedSkin] and props.towerSkins[props.selectedSkin].DisplayName or props.selectedSkin or ""
		}),
		ArcheTitle = createElement(ArcheTitle, {
			title = props.towerSkins[props.selectedSkin] and Enum2.SkinRarity.ToString(props.towerSkins[props.selectedSkin].Rarity) or "",
			color = RarityColors[props.towerSkins[props.selectedSkin] and props.towerSkins[props.selectedSkin].Rarity or "1"]
		}),
		descriptionHolder = props.skinsVisible and createElement(
			DescriptionHolder,
			{ description = "", buttons = children2, setDescriptionSize = setDescriptionSize },
			{}
		),
		towerViewport = props.selectedTower and createElement(TowerPreview, {
			controllable = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.4),
			Size = UDim2.fromScale(1, 1),
			animate = true,
			tower = props.selectedTower,
			skin = props.selectedSkin,
			icon = false,
			shadow = false,
			worldModel = true,
			ZIndex = -10,
			inventory = true
		})
	})

	local v56 = {
		Visible = props.selectedTower ~= nil and props.skinsVisible == false and props.selectedTab == "Towers"
	}

	local children8 = {
		specialModeButton = v22 and createElement(Button, {
			text = "Play",
			onClick = function()
				props.onClickSpecialMode()
			end,
			zIndex = 99999999,
			anchorPoint = Vector2.new(0.5, 0.5),
			position = UDim2.fromScale(0.5, 0.4),
			color = props.level >= 25 and Color3.fromRGB(255, 153, 20) or Color3.fromRGB(100, 100, 100),
			imageTransparency = 0,
			icon = Icons.Maps,
			textSize = 28,
			glow = true,
			size = UDim2.fromScale(0.2, 0.08)
		}),
		towerStats = v18 == "" and createElement(TowerStats, { stats = stats }),
		towerTitle = createElement(DisplayTitle, {
			title = props.selectedTowerStats and next(props.selectedTowerStats) and props.selectedTowerStats.Properties and props.selectedTowerStats.Properties.DisplayName or props.selectedTower or ""
		}),
		ArcheTitle = createElement(ArcheTitle, { title = title }),
		towerViewport = props.selectedTower and createElement(TowerPreview, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.4),
			Size = UDim2.fromScale(1, 1),
			animate = true,
			tower = props.selectedTower,
			skin = props.towerInventory[props.selectedTower] and props.towerInventory[props.selectedTower].Skin or "Default",
			icon = false,
			shadow = false,
			worldModel = true,
			ZIndex = -10,
			inventory = true,
			ImageColor3 = color
		}),
		gradientPreview = v18 ~= "" and createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxassetid://99387764037728",
			ImageColor3 = Color3.new(),
			Position = UDim2.fromScale(0.5, 0.34),
			Size = UDim2.fromScale(1, 0.7),
			SliceCenter = Rect.new(0, 0, 128, 128),
			ZIndex = 123121
		}),
		PreviewText = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			),
			Position = v22 and UDim2.fromScale(0.5, 0.24) or UDim2.fromScale(0.5, 0.34),
			Size = UDim2.fromScale(0.8, 0.2),
			Text = (not v18 or v18 == "" or v18:lower() == "label" or not v18) and "" or v18,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true,
			RichText = true,
			ZIndex = 123123
		}, {
			uIStroke = React.createElement("UIStroke", { Thickness = 3, Transparency = 0.1 })
		}),
		descriptionHolder = 0
	}

	local descriptionHolder = props.selectedTower

	if descriptionHolder then
		if props.skinsVisible == false and props.selectedTab == "Towers" then
			descriptionHolder = createElement(
				DescriptionHolder,
				{
					description = description,
					buttons = children4,
					setDescriptionSize = setDescriptionSize
				},
				{}
			)
		else
			descriptionHolder = false
		end
	end

	children8.descriptionHolder = descriptionHolder
	children7.TowersDisplay = createElement(DisplayPannel, v56, children8)

	local v61 = {
		Visible = props.selectedCosmetic ~= nil and props.selectedTab == "Cosmetics"
	}

	local v63 = {
		Title = createElement(DisplayTitle, {
			title = v29 and (v29.Name or v29.title) or props.selectedCosmetic or ""
		}),
		ArcheTitle = createElement(ArcheTitle, {
			title = v29 and Enum2.SkinRarity.ToString(v29.Rarity) or "",
			color = RarityColors[v29 and v29.Rarity or "1"]
		}),
		itemViewport = props.selectedCosmetic and createElement(CosmeticPreview, {
			name = props.selectedCosmetic,
			type = props.selectedCosmeticType,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(0.7, 0.7),
			icon = true
		}),
		descriptionHolder = 0
	}

	local descriptionHolder2 = props.selectedCosmetic

	if descriptionHolder2 then
		if props.selectedTab == "Cosmetics" then
			descriptionHolder2 = createElement(DescriptionHolder, {
				description = v29 and (v29.Description or v29.description or "") or "",
				buttons = buttons4,
				setDescriptionSize = setDescriptionSize
			}, {})
		else
			descriptionHolder2 = false
		end
	end

	v63.descriptionHolder = descriptionHolder2
	children7.selectedCosmeticsFrame = createElement(DisplayPannel, v61, v63)

	local v65 = {
		Visible = props.selectedConsumable ~= nil and props.selectedTicket == nil and props.selectedTab == "Items"
	}

	local v67 = {
		Title = createElement(DisplayTitle, {
			title = props.selectedConsumable or ""
		}),
		ArcheTitle = createElement(ArcheTitle, {
			title = v25 and Enum2.ConsumableRarity.ToString(v25.Rarity) or "",
			color = RarityColors[v25 and v25.Rarity or "1"]
		}),
		RemainingAmount = not props.pvp and createElement(RemainingAmount, {
			amount = v25 and v25.owned or 0,
			position = UDim2.fromScale(0.1, 0.125)
		}),
		itemViewport = props.selectedConsumable and createElement(ConsumablePreview, {
			name = props.selectedConsumable,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(0.7, 0.7),
			icon = true
		}),
		descriptionHolder = 0
	}

	local descriptionHolder3 = props.selectedConsumable

	if descriptionHolder3 then
		if props.selectedTab == "Items" then
			descriptionHolder3 = createElement(DescriptionHolder, {
				description = v25 and v25.Description,
				buttons = buttons2,
				setDescriptionSize = setDescriptionSize
			}, {})
		else
			descriptionHolder3 = false
		end
	end

	v67.descriptionHolder = descriptionHolder3
	children7.selectedConsumableFrame = createElement(DisplayPannel, v65, v67)

	local v69 = {
		Visible = props.selectedTicket ~= nil and props.selectedTab == "Items"
	}
	local v71 = {
		Title = createElement(DisplayTitle, {
			title = props.selectedTicket or ""
		}),
		ArcheTitle = createElement(ArcheTitle, {
			title = "Ticket",
			color = RarityColors[Enum2.SkinRarity.Utility]
		}),
		RemainingAmount = createElement(RemainingAmount, {
			amount = v28 and v28.owned or 0,
			position = UDim2.fromScale(0.1, 0.125)
		}),
		itemViewport = v28 and createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.35),
			Size = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = v28.icon,
			ScaleType = Enum.ScaleType.Fit
		}),
		descriptionHolder = 0
	}

	local descriptionHolder4 = props.selectedTicket

	if descriptionHolder4 then
		if props.selectedTab == "Items" then
			descriptionHolder4 = createElement(DescriptionHolder, {
				description = v28 and v28.canPurchase == false and "View spin wheel odds" or "Purchase x3 Tickets",
				buttons = buttons3,
				setDescriptionSize = setDescriptionSize
			}, {})
		else
			descriptionHolder4 = false
		end
	end

	v71.descriptionHolder = descriptionHolder4
	children7.selectedTicketFrame = createElement(DisplayPannel, v69, v71)

	children7.selectedCrateFrame = createElement(DisplayPannel, {
		Visible = props.selectedCrate ~= nil and props.selectedTab == "Crates"
	}, {
		Title = createElement(DisplayTitle, {
			title = props.selectedCrate and CrateDisplayName.withSuffix(props.selectedCrate, crate) or ""
		}),
		RemainingAmount = createElement(RemainingAmount, {
			amount = crate and crate.Owned or 0,
			position = UDim2.fromScale(0.1, 0.09)
		}),
		itemViewport = props.selectedCrate and not props.selectedPreviewItem and createElement(CratePreview, {
			name = props.selectedCrate,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(0.8, 0.8),
			icon = false
		}),
		itemPreview = props.selectedPreviewItem and props.selectedCrate and createElement(TowerPreview, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.4),
			Size = UDim2.fromScale(1, 1),
			animate = true,
			tower = props.selectedPreviewItem:split(",")[2],
			skin = props.selectedPreviewItem:split(",")[1],
			icon = false,
			shadow = false,
			worldModel = true,
			ZIndex = -10,
			inventory = true,
			controllable = true
		}),
		descriptionHolder = props.selectedCrate and crate and createElement(
			DescriptionHolder,
			{
				description = crate.Description,
				buttons = buttons,
				setDescriptionSize = setDescriptionSize
			},
			{}
		)
	})

	children7.selectedCrateItemsScrollingFrame = createElement(otherItemsFrame, {
		Visible = props.selectedCrate ~= nil and props.selectedTab == "Crates",
		onReturn = function()
			if props.selectedSkin ~= "Default" and props.selectedSkin then
				props.selectCrate(nil)
				props.onTabChange("Towers")
			end

			props.selectCrate(nil)
		end
	}, {
		scrollingFrame = createElement(ItemScrollingFrame, { children = children11 })
	})

	local v77 = {
		size = v3[props.selectedTab],
		Visible = props.selectedCrate == nil
	}

	local children9 = {
		towersInventoryFrame = createElement(ItemScrollingFrame, {
			Visible = props.selectedTab == "Towers" and not props.skinsVisible,
			children = children3,
			selected = props.selectedScrollingFrame
		}),
		towersSkinsFrame = createElement(ItemScrollingFrame, {
			Visible = props.selectedTab == "Towers" and props.skinsVisible,
			children = children
		}),
		cratesFrame = createElement(ItemScrollingFrame, {
			Visible = props.selectedTab == "Crates" and not props.selectedCrate and next(props.crates) ~= nil,
			children = children10
		}),
		emptyCrates = 0,
		consumablesFrame = 0,
		cosmeticsFrame = 0
	}
	local emptyCrates

	if props.selectedTab == "Crates" and not props.selectedCrate and next(props.crates) == nil then
		emptyCrates = createElement(EmptyCrates, { onGoToShop = props.goToCrateShop })
	end

	children9.emptyCrates = emptyCrates

	children9.consumablesFrame = createElement(ItemScrollingFrame, {
		Visible = props.selectedTab == "Items",
		children = children12
	})

	children9.cosmeticsFrame = createElement(ItemScrollingFrame, {
		Visible = props.selectedTab == "Cosmetics",
		children = children13
	})
	local filter

	if props.selectedTab == "Crates" then
		filter = false
	else
		filter = createElement(FilterButton, {
			onClick = function()
				setState(not state)
			end,
			position = v6[props.selectedTab]
		})
	end

	local loadouts

	if props.selectedTab == "Towers" then
		loadouts = not (props.skinsVisible or props.pvp)

		if loadouts then
			loadouts = createElement("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundColor3 = Color3.fromRGB(250, 172, 15),
				FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
				Position = UDim2.fromScale(0.98, 0.5),
				Size = UDim2.fromScale(0.23691, 0.667),
				Text = "",
				TextColor3 = Color3.new(),
				TextScaled = true,
				[React.Event.Activated] = function()
					props.loadoutsButtonClicked()
				end
			}, {
				imageLabel = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					Image = "rbxassetid://116281318083906",
					ImageColor3 = Color3.new(),
					ImageTransparency = 0.52,
					Position = UDim2.new(0, 8, 0.5, 0),
					Rotation = 90,
					Size = UDim2.fromScale(0.181865, 0.75)
				}, {
					uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
				}),
				textLabel = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum2.FontWeight.ExtraBold,
						Enum2.FontStyle.Normal
					),
					LayoutOrder = 2,
					Position = UDim2.fromScale(0.246101, 0.5),
					Size = UDim2.fromScale(0.603377, 0.6),
					Text = "Loadouts",
					TextColor3 = Color3.new(),
					TextScaled = true,
					TextTransparency = 0.52,
					TextXAlignment = Enum2.TextXAlignment.Left
				}),
				uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.2, 0) }),
				uIStroke = createElement(
					"UIStroke",
					{
						ApplyStrokeMode = Enum2.ApplyStrokeMode.Border,
						Color = Color3.new(1, 1, 1),
						Thickness = 2
					},
					{
						uIGradient = createElement("UIGradient", {
							Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 206, 28)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 131, 42))
							}),
							Rotation = 90
						})
					}
				),
				uIListLayout = createElement("UIListLayout", {
					FillDirection = Enum2.FillDirection.Horizontal,
					HorizontalAlignment = Enum2.HorizontalAlignment.Center,
					Padding = UDim.new(0.03, 0),
					SortOrder = Enum2.SortOrder.LayoutOrder,
					VerticalAlignment = Enum2.VerticalAlignment.Center
				})
			})
		end
	else
		loadouts = false
	end

	local v78 = {
		otherChildren = children9,
		filter = filter,
		Loadouts = loadouts,
		searchBar = createElement(SearchBar, {
			onSearch = function(p)
				props.searchQueryChanged(p)
			end,
			size = v4[props.selectedTab] or UDim2.fromScale(0.444372, 0.666667),
			position = v5[props.selectedTab]
		}),
		PVPSwithButton = 0
	}
	local pvpSwithButton

	if props.selectedTab == "Towers" or props.selectedTab == "Items" then
		pvpSwithButton = not props.skinsVisible and createElement(TabButton, {
			text = props.selectedInventoryLayout,
			icon = props.selectedInventoryLayout == "PvE" and 89647050840867 or 74856832184629,
			YSize = 50,
			onClick = function()
				props.toggleSelectedInventoryLayoutChange()
			end
		})
	else
		pvpSwithButton = false
	end

	v78.PVPSwithButton = pvpSwithButton
	children7.windowFrame = createElement(WindowFrame, v77, v78)
	v31.Holder = createElement("Frame", v32, children7)
	return createElement(fragment, nil, v31)
end

return memo(Inventory)