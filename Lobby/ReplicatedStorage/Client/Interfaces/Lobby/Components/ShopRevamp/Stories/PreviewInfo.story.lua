local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local UILabs = require(ReplicatedStorage.Packages.UILabs)

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Content = require(ReplicatedStorage.Shared.Modules.Content)
local CrateContents = require(script.Parent.Parent.CrateContents)
local CrateData = require(ReplicatedStorage.Shared.Modules.CrateData)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local LevelPreviewNavigation = require(script.Parent.Parent.PreviewInfo.LevelPreviewNavigation)
local PreviewInfo = require(script.Parent.Parent.PreviewInfo)
local RestrictedCrateView = require(script.Parent.Parent.Components.RestrictedCrateView)
local TowerPreviewPanel = require(script.Parent.Parent.TowerPreviewPanel)

local createElement = React.createElement
local useEffect = React.useEffect
local useMemo = React.useMemo
local useState = React.useState

local content = Content("Consumables")

local v = {}
local v2 = {
	[0] = "Base Level",
	[1] = "Hat Trick",
	[2] = "Mafia Expansion",
	[3] = "High Roller",
	[4] = { "LV. 10 Bounty Hunter", "Underworld Backup" },
	[5] = { "LV. 50 Flashy Business", "B.P. Operations" },
	[6] = { "LV. 999 BOSS", "Golden Syndicate" }
}
local v3 = { maxLevel = 6, branchLevel = 4, pathCount = 2 }

local v4 = {
	{ path = 1, title = "LV. 10 Bounty Hunter" },
	{ path = 2, title = "Underworld Backup" }
}
local v5 = { maxLevel = 0, branchLevel = nil, pathCount = 0 }

for k, v6 in CrateData do
	if v6.Contents or v6.Consumables then
		table.insert(v, k)
	end
end

table.sort(v)

local v6 = { "Tower / Hacker", "Skin / Minigunner / Blue", "Emote / Transcendence" }

for _, v7 in v do
	table.insert(v6, `Crate / {v7}`)
end

local function getSelectedCrateName(item: string) -- 1 equivalent call inferred from this helper
	if item:sub(1, 8) == "Crate / " then
		return item:sub(9)
	end

	return nil
end

local function createRestrictedCrateItems(p)
	local restrictedCrateItems = {}

	if p.Consumables then
		local items = p.Consumables.Items

		if items then
			for _, item in items do
				local asset = Asset("Consumables", item)
				local rarity = asset and asset.Rarity
				local v7 = rarity and p.Consumables.Rarities[rarity]

				if asset and v7 and v7 > 0 then
					table.insert(restrictedCrateItems, {
						type = "consumable",
						name = item,
						rarity = rarity
					})
				end
			end
		else
			for _, child in content:GetChildren() do
				local asset = Asset("Consumables", child.Name)
				local rarity = asset and asset.Rarity
				local v7 = rarity and p.Consumables.Rarities[rarity]

				if asset and v7 and v7 > 0 then
					table.insert(restrictedCrateItems, {
						type = "consumable",
						name = child.Name,
						rarity = rarity
					})
				end
			end
		end
	else
		for k, v7 in p.Contents or {} do
			for _, tower in v7 do
				local asset = Asset("Troops", tower)
				local v8 = asset and asset.Properties.SkinData[k]

				if v8 then
					table.insert(restrictedCrateItems, {
						type = "skin",
						name = k,
						tower = tower,
						skin = k,
						rarity = v8.Rarity
					})
				end
			end
		end
	end

	table.sort(restrictedCrateItems, function(a, b): boolean
		if a.name == b.name then
			return (a.tower or "") < (b.tower or "")
		end

		return a.name < b.name
	end)

	return restrictedCrateItems
end

local function createCrateItemData(selectedCrateName: string, showDescription: boolean)
	local v7 = CrateData[selectedCrateName]
	assert(v7, `Missing PreviewInfo story crate: {selectedCrateName}`)

	local price = v7.Price
	local description

	if showDescription then
		description = v7.Description
	end

	return {
		type = "crate",
		name = selectedCrateName,
		displayName = selectedCrateName,
		description = description,
		cost = price and { currency = price.Type, value = price.Value, id = price.Id } or nil,
		owned = false,
		purchase = function() end
	}
end

local function Story(p)
	local item = p.controls.Item
	local selectedCrateName = getSelectedCrateName(item) -- inferred equivalent call
	local v7 = item == "Tower / Hacker"
	local v8 = item == "Skin / Minigunner / Blue"
	local v9 = v7 or v8
	local state, setState = useState(LevelPreviewNavigation.createInitialState)
	local zoomInScalar, v10 = React.useBinding(p.controls.ZoomInScalar)

	useEffect(function()
		setState(LevelPreviewNavigation.createInitialState())
	end, { item })

	useEffect(function()
		v10(p.controls.ZoomInScalar)
	end, { p.controls.ZoomInScalar, v10 })

	local crate = useMemo(function()
		if not (selectedCrateName and p.controls.RestrictedRandomItems) then
			return nil
		end

		local v11 = CrateData[selectedCrateName]

		if v11 then
			return {
				name = selectedCrateName,
				items = createRestrictedCrateItems(v11)
			}
		end

		return nil
	end, { p.controls.RestrictedRandomItems, selectedCrateName })
	local itemData

	if selectedCrateName then
		itemData = createCrateItemData(selectedCrateName, p.controls.ShowDescription)
	elseif item == "Emote / Transcendence" then
		itemData = {
			type = "emote",
			name = "Transcendence",
			displayName = "Transcendence",
			description = p.controls.ShowDescription and "Rise above the battlefield with this looping emote." or nil,
			rarity = Enum2.Rarity.Exclusive,
			cost = { currency = Enum2.CurrencyType.Gems, value = 500 },
			owned = false,
			purchase = function() end
		}
	elseif v8 then
		itemData = {
			type = "skin",
			name = "Minigunner",
			skin = "Blue",
			displayName = "Blue",
			cost = { currency = Enum2.CurrencyType.Gems, value = 2500 },
			owned = false,
			purchase = function() end
		}
	else
		itemData = {
			type = "tower",
			name = "Hacker",
			displayName = "Hacker",
			description = p.controls.ShowDescription and "Unlock the tower instantly with this gamepass." or nil,
			gamepassId = p.controls.GamepassAvailable and 1252103819 or nil,
			rarity = Enum2.Rarity.Exclusive,
			cost = { currency = Enum2.CurrencyType.Coins, value = 15000 },
			costs = p.controls.CombinedPrice and {
				{ currency = Enum2.CurrencyType.Coins, value = 15000 },
				{ currency = Enum2.CurrencyType.Gems, value = 5500 }
			} or nil,
			locked = p.controls.Locked,
			lockedMessage = "REACH LEVEL 50 TO UNLOCK TOWER!",
			owned = false,
			purchase = function() end
		}
	end

	local v11 = v2[state.level]

	if type(v11) == "table" then
		v11 = v11[state.path or state.lastPath or 1]
	end

	local v12 = { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }

	local v13 = {
		itemData = itemData,
		levelName = v11 or "Base Level",
		onClose = function() end,
		onNextLevel = function()
			setState(LevelPreviewNavigation.next(state, v3))
		end,
		onPathSelected = function(p2)
			setState(LevelPreviewNavigation.selectPath(state, v3, p2))
		end,
		onPreviousLevel = function()
			setState(LevelPreviewNavigation.previous(state, v3))
		end,
		pathOptions = not v9 and {} or v4,
		previewConfig = 0,
		previewState = 0,
		purchasePrompt = 0
	}
	local previewConfig = if v9 then v3 else v5
	v13.previewConfig = previewConfig
	v13.previewState = state
	function v13.purchasePrompt() end

	local v14 = {
		PreviewInfo = createElement(PreviewInfo, v13),
		TowerPreviewPanel = 0,
		CrateContents = 0,
		RestrictedCrateView = 0
	}
	local towerPreviewPanel

	if v9 then
		towerPreviewPanel = createElement(TowerPreviewPanel, {
			level = state.level,
			path = state.path or state.lastPath,
			skinName = v8 and "Blue" or nil,
			towerName = v8 and "Minigunner" or "Hacker",
			zoomInScalar = zoomInScalar
		})
	end

	v14.TowerPreviewPanel = towerPreviewPanel
	local crateContents

	if selectedCrateName then
		crateContents = createElement(CrateContents, { crateName = selectedCrateName })
	end

	v14.CrateContents = crateContents
	local restrictedCrateView

	if crate then
		restrictedCrateView = createElement(RestrictedCrateView, { crate = crate })
	end

	v14.RestrictedCrateView = restrictedCrateView
	return createElement("Frame", v12, v14)
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		Item = UILabs.Choose(v6),
		RestrictedRandomItems = UILabs.Boolean(false),
		CombinedPrice = UILabs.Boolean(true),
		GamepassAvailable = UILabs.Boolean(true),
		Locked = UILabs.Boolean(false),
		ShowDescription = UILabs.Boolean(true),
		ZoomInScalar = UILabs.Slider(1, 0, 1, 0.05)
	},
	story = Story
}