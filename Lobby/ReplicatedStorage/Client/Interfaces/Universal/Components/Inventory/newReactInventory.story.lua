game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local Prompt = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Prompt)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local TowerExpUtil = require(ReplicatedStorage.Shared.Modules.TowerExpUtil)

local useAvailableConsumables = require(ReplicatedStorage.Client.Interfaces.Hooks.useAvailableConsumables)

local useAvailableCosmetics = require(ReplicatedStorage.Client.Interfaces.Hooks.useAvailableCosmetics)
local useLoadoutSlots = require(ReplicatedStorage.Client.Interfaces.Hooks.useLoadoutSlots)

local parentModule = require(script.Parent)

local useAvailableCrates = require(Hooks.useAvailableCrates)
local useAvailableSkins = require(Hooks.useAvailableSkins)
local useTowerPurchaseData = require(Hooks.useTowerPurchaseData)
local useTowersAvailable = require(Hooks.useTowersAvailable)

local useMemo = React.useMemo
local useState = React.useState
local useEffect = React.useEffect
local createElement = React.createElement
local useCallback = React.useCallback

local v = {
	[true] = {
		{
			filterName = Enum2.SkinRarity.ToString(Enum2.SkinRarity.Common),
			active = false
		},
		{
			filterName = Enum2.SkinRarity.ToString(Enum2.SkinRarity.Uncommon),
			active = false
		},
		{
			filterName = Enum2.SkinRarity.ToString(Enum2.SkinRarity.Rare),
			active = false
		},
		{
			filterName = Enum2.SkinRarity.ToString(Enum2.SkinRarity.Legendary),
			active = false
		},
		{
			filterName = Enum2.SkinRarity.ToString(Enum2.SkinRarity.Golden),
			active = false
		},
		{
			filterName = Enum2.SkinRarity.ToString(Enum2.SkinRarity.Ultimate),
			active = false
		},
		{
			filterName = Enum2.SkinRarity.ToString(Enum2.SkinRarity.Exclusive),
			active = false
		},
		{
			filterName = Enum2.SkinRarity.ToString(Enum2.SkinRarity.Event),
			active = false
		}
	},
	[false] = {
		{ filterName = "Owned", active = false },
		{ filterName = "Equipped", active = false },
		{ divider = true },
		{
			filterName = Enum2.TowerCategory.ToString(Enum2.TowerCategory.Starter),
			active = false
		},
		{
			filterName = Enum2.TowerCategory.ToString(Enum2.TowerCategory.Intermediate),
			active = false
		},
		{
			filterName = Enum2.TowerCategory.ToString(Enum2.TowerCategory.Advanced),
			active = false
		},
		{
			filterName = Enum2.TowerCategory.ToString(Enum2.TowerCategory.Hardcore),
			active = false
		},
		{
			filterName = Enum2.TowerCategory.ToString(Enum2.TowerCategory.Evolved),
			active = false
		},
		{
			filterName = Enum2.TowerCategory.ToString(Enum2.TowerCategory.Exclusive),
			active = false
		}
	}
}

local v2 = { Cosmetics = true, Items = true }

local v3 = { [Enum2.TowerCategory.Evolved] = 4.5 }

local function getTowerCategoryLayoutOrder(p)
	return v3[tostring(p)] or tonumber(p) or 0
end

local v4 = { Enum2.CurrencyType.Free, Enum2.CurrencyType.Gems, Enum2.CurrencyType.Coins }

local function getPriceValueForCurrency(price, p)
	if not price then
		return nil
	end

	if price.Type == p then
		return price.Value or 0
	end

	for _, v5 in price do
		if typeof(v5) == "table" and v5.Type == p then
			return v5.Value or 0
		end
	end

	return nil
end

local function getTowerPurchaseSortPrice(p)
	local price = p.Properties and p.Properties.Price

	for _, v5 in v4 do
		local priceValueForCurrency = getPriceValueForCurrency(price, v5)

		if priceValueForCurrency ~= nil then
			return priceValueForCurrency
		end
	end

	return 1e999
end

local v5 = {}
local towerInventory = {
	Scout = { Skin = "Default" },
	["Elf Camp"] = { Skin = "Default" },
	["Spotlight Tech"] = { Skin = "Default" }
}

local towerExp = { Scout = 175, ["Elf Camp"] = 60 }

local function render()
	local state, setState = useState("Crates")
	local state2, setState2 = useState("Lunar")
	local state3, setState3 = useState("PvE")
	local state4, setState4 = useState("")
	local state5, setState5 = useState("")

	local state6, setState6 = useState(nil)
	local state7, setState7 = useState(nil)
	local towerPurchaseData, loadingTowerPurchaseData = useTowerPurchaseData(state6)

	local state8, setState8 = useState(false)

	local state9, _ = useState({
		"Scout",
		"Assassin",
		"Medic",
		"Sniper",
		"Engineer",
		"Minigunner",
		"Mercenary Base",
		"Elf Camp",
		"Spotlight Tech"
	})
	local pvp = state3 == "PvP"
	local towerInventory2 = towerInventory
	local towerSkins = useAvailableSkins(state8 and state6)
	local v6 = useTowersAvailable(pvp, towerInventory2)

	local v7 = useAvailableCosmetics()
	local state10, setState9 = useState("Fish Spin")
	local state11, setState10 = useState("emotes")

	local v8 = useAvailableCrates(towerInventory2, v5)
	local v9 = useAvailableConsumables(pvp)
	local state12, _ = useState({ "Nuke" })

	local state13, _ = useState({ "Lockdown Shutters" })
	state12 = pvp and state13 or state12
	local state14, setState11 = useState(state12[1] or nil)
	local selectedTowerStats = useMemo(function()
		return state6 and v6[state6] or {}
	end, { state6 })
	local showResearchButton = useMemo(function(): boolean
		local properties = selectedTowerStats.Properties

		return not not properties and properties.EvolvesFrom ~= nil and properties.EvolutionLevel ~= nil
	end, { selectedTowerStats })
	local v10 = useMemo(function()
		local properties = selectedTowerStats.Properties
		local progression = properties and properties.Progression

		if not (state6 and progression) then
			return nil
		end

		local v10 = { TowerExp = towerExp }
		local level = TowerExpUtil.getLevel(v10, state6)
		local exp = TowerExpUtil.getExp(v10, state6)
		local v11 = TowerExpUtil.getTotalExpForLevel(state6, level) or 0
		local maxExp = TowerExpUtil.getExpForLevel(state6, level + 1) or 1
		local exp2 = math.max(exp - v11, 0)

		if progression.MaxLevel and progression.MaxLevel <= level then
			exp2 = maxExp
		end

		return { level = level, exp = exp2, maxExp = maxExp }
	end, { state6, selectedTowerStats })

	local isGolden = useMemo(function()
		return state6 and v6[state6].Skins.Golden ~= nil
	end, { selectedTowerStats })

	local state15, setState12 = useState({})
	local state16, setState13 = useState({ "Scout", "Minigunner", "Mercenary Base", "Medic" })
	state16 = pvp and state15 or state16
	setState13 = pvp and setState12 or setState13
	local numLoadoutsCanCreate = useLoadoutSlots()

	local state17, setState14 = useState(v[state8])
	local v11 = useCallback(function()
		setState14(function(items)
			local result = {}
			local v11 = false

			for _, item in items do
				v11 = item.active and true or v11

				if item.divider then
					table.insert(result, item)
				else
					table.insert(result, { filterName = item.filterName, active = false })
				end
			end

			return if v11 then result else items
		end)
	end, { state17 })

	local v12 = useCallback(function(options, p)
		local filterNameSet = {}
		local flag = false

		for _, v12 in state17 do
			if not v12.active or v12.divider then
				continue
			end

			filterNameSet[v12.filterName] = true
			flag = true
		end

		if p then
			local result = {}

			for k, v12 in options or {} do
				local str = Enum2.SkinRarity.ToString(v12.Rarity)

				v12.layOutOrder = -v12.Rarity

				if k == "Default" then
					v12.layOutOrder = -100
				end

				if flag then
					if filterNameSet[str] then
						result[k] = v12
					end

					if filterNameSet.Owned and v12.Owned and not result[k] then
						result[k] = v12
					end

					if
						filterNameSet.Equipped
						and towerInventory2[state6]
						and towerInventory2[state6].Skin == k
						and not result[k]
					then
						result[k] = v12
					end
				else
					result[k] = v12
				end
			end

			return result
		else
			if not flag then
				return options
			end

			local result = {}

			for k, option in options do
				local towers = {}

				for _, tower in option.towers do
					if filterNameSet[Enum2.TowerCategory.ToString(v6[tower.towerName].Properties.Category)] then
						table.insert(towers, tower)
					end

					if
						filterNameSet.Owned
						and table.find(state9, tower.towerName)
						and not table.find(towers, tower.towerName)
					then
						table.insert(towers, tower)
					end

					if
						not filterNameSet.Equipped
						or not table.find(state16, tower.towerName)
						or table.find(towers, tower.towerName)
					then
						continue
					end

					table.insert(towers, tower)
				end

				result[k] = { layOutOrder = option.layOutOrder, towers = towers }
			end

			return result
		end
	end, { state17, v6, state16, state9, towerSkins })

	local v13 = useCallback(function(options, value, p)
		if value == "" then
			return options
		end

		if p then
			local result = {}

			for k, v13 in options or {} do
				if not string.find(string.lower(k), string.lower(value)) then
					continue
				end

				result[k] = v13
			end

			return result
		else
			local result = {}

			for k, option in options do
				local towers = {}

				for _, tower in option.towers do
					if not string.find(string.lower(tower.towerName), string.lower(value)) then
						continue
					end

					table.insert(towers, tower)
				end

				result[k] = { layOutOrder = option.layOutOrder, towers = towers }
			end

			return result
		end
	end, { v6, towerSkins })

	local v14 = useCallback(function(items, value)
		if value == "" then
			return items
		end

		local result = {}

		for k, item in items do
			if not string.find(string.lower(k), string.lower(value)) then
				continue
			end

			result[k] = item
		end

		return result
	end, { v8 })

	local v15 = useMemo(function()
		local result = {}

		for _, v15 in Enum2.TowerCategory do
			result[tonumber(v15)] = {
				layOutOrder = v3[tostring(v15)] or tonumber(v15) or 0,
				towers = {}
			}
		end

		for k, v15 in v6 do
			for k2, v16 in result do
				if tonumber(v15.Properties.Category) == k2 then
					table.insert(v16.towers, {
						towerName = k,
						price = getTowerPurchaseSortPrice(v15)
					})
				end
			end
		end

		return result
	end, { state17, v6, state16, state9, towerSkins })

	local toggleSelectedInventoryLayoutChange = useCallback(function()
		if state3 == "PvE" then
			setState3("PvP")
		else
			setState3("PvE")
		end
	end, { state3 })

	local towers = useMemo(function()
		return v12(v15)
	end, { v15 })
	towers = useMemo(function()
		return v13(towers, state4)
	end, { towers, state4 })

	towerSkins = useMemo(function()
		return v12(towerSkins, true)
	end, { towerSkins })
	towerSkins = useMemo(function()
		return v13(towerSkins, state4, true)
	end, { towerSkins, state4 })

	local crates = useMemo(function()
		return v14(v8, state4)
	end, { v8, state4 })

	local consumables = useMemo(function()
		if state4 == "" then
			return v9
		end

		local result = {}

		for k, v16 in v9 do
			if not string.find(string.lower(k), string.lower(state4)) then
				continue
			end

			result[k] = v16
		end

		return result
	end, { v9, state4 })

	local cosmetics = useMemo(function()
		if state4 == "" then
			return v7
		end

		local inventory = {}

		for k, v16 in v7.inventory do
			local v17 = {}
			inventory[k] = v17

			for k2, v18 in v16 do
				local title = v18.title or v18.Name

				if not string.find(string.lower(title), string.lower(state4)) then
					continue
				end

				v17[k2] = v18
			end
		end

		return { equipped = v7.equipped, inventory = inventory }
	end, { v7, state4 })

	useEffect(function()
		local v16 = state8

		if v2[state] then
			v16 = v2[state]
		end

		setState14(table.clone(v[v16]))
	end, { state8, state })

	useEffect(function()
		if state8 then
			return
		end

		local v16 = state16[1]
		local v17 = nil

		local flag = false

		if v16 then
			for _, v18 in towers do
				for _, tower in v18.towers do
					v17 = v17 or tower.towerName

					if tower.towerName == v16 then
						flag = true
						break
					end
				end

				if flag then
					break
				end
			end
		end

		if flag then
			setState6(v16)
		else
			setState6(v17)
		end
	end, { state4 })

	local state18, setState15 = useState({})
	local state19, setState16 = useState(false)

	local state20, setState17 = useState(nil)

	local state21, setState18 = useState(nil)
	local ref = React.useRef(nil)

	local element = createElement(parentModule, {
		goldenEquipped = false,
		coins = 69420,
		gems = 100,
		level = 5,
		popUp = useCallback(function(current)
			if current then
				setState18(current)
				ref.current = current
			else
				local current2 = ref.current
				current2.visible = false
				setState18(table.clone(current2))
			end
		end, {}),
		purchasePrompt = useCallback(function(state22)
			local description = `Are you sure you want to purchase "{state22.selectedItem}"?`
			local v16

			if state22 and state22.priceData then
				if state22.priceData[1] == nil or typeof(state22.priceData[1]) ~= "table" then
					v16 = { state22.priceData }
				else
					v16 = state22.priceData
				end

				for _, v17 in v16 do
					if v17.Type == Enum2.CurrencyType.Robux then
						return
					end
				end
			else
				v16 = {}
			end

			if #v16 == 1 and v16[1].Type == Enum2.CurrencyType.Free then
				description = `Are you sure you want to purchase "{state22.selectedItem}" for free?`
			end

			local items = {}

			for _, v17 in v16 do
				table.insert(items, {
					icon = state22.icon or Icons[Enum2.CurrencyType.ToString(v17.Type)],
					value = Comma(v17.Value)
				})
			end

			local current = state22 and {
				icon = Icons.Shop,
				title = "Confirm Purchase?",
				description = description,
				items = items,
				actions = {
					{
						icon = nil,
						color = state22.color,
						text = "Purchase",
						onClick = function()
							warn("wow:3")
							state22.purchaseItem()
						end,
						holdTime = 1.5
					},
					{
						icon = nil,
						color = Color3.fromRGB(32, 32, 32),
						text = "Cancel",
						onClick = function()
							state22.cancelPurchase()
						end
					}
				}
			}

			if state22 then
				setState18(current)
				ref.current = current
			else
				state22 = ref.current
				state22.visible = false
				setState18(table.clone(state22))
			end
		end, {}),
		Visible = true,
		pvp = pvp,
		towersToDisplay = state16,
		numLoadoutsCanCreate = numLoadoutsCanCreate,
		loadoutsVisible = state19,
		loadoutsButtonClicked = useCallback(function()
			setState16(true)
		end, {}),
		loadouts = state18,
		onCloseLoadouts = useCallback(function()
			setState16(false)
		end, {}),
		createLoadout = useCallback(function(name)
			setState15(function(p)
				local clone = table.clone(p)

				table.insert(clone, { Name = name, Towers = state16 })

				return clone
			end)
		end, {}),
		onRenameLoadout = useCallback(function(p, name)
			setState15(function(p2)
				local clone = table.clone(p2)
				clone[p].Name = name
				return clone
			end)
		end, {}),
		onEquipLoadout = useCallback(function(p)
			if pvp then
				setState13(function(_)
					local result = {}

					for i = 1, SharedGameConstants.MAX_PVP_TOWER_SLOTS do
						if not p.Towers[i] then
							break
						end

						result[i] = p.Towers[i]
					end

					return result
				end)
			else
				setState13(table.clone(p.Towers))
			end
		end, { setState13, pvp }),
		crates = crates,
		selectedCrate = state2,
		selectCrate = useCallback(function(p)
			setState17(nil)
			setState2(p)
		end, {}),
		setSelectedPreviewItem = setState17,
		selectedPreviewItem = state20,
		filterList = state17,
		selectedTab = state,
		selectedScrollingFrame = state5,
		setSelectedScrollingFrame = setState5,
		onTabChange = useCallback(function(p)
			setState2(nil)
			setState(p)
		end, {}),
		onClose = useCallback(function()
			print("Closed")
		end, {}),
		isGolden = isGolden,
		selectedTowerStats = selectedTowerStats,
		selectedTower = state6,
		selectedSkin = state7,
		towers = towers,
		towerSkins = towerSkins,
		ownedTowers = state9,
		equipedTowers = state16,
		towerPurchaseData = towerPurchaseData,
		loadingTowerPurchaseData = loadingTowerPurchaseData,
		showResearchButton = showResearchButton,
		showTowerLevel = v10 ~= nil,
		towerLevel = v10 and v10.level,
		towerExp = v10 and v10.exp,
		towerMaxExp = v10 and v10.maxExp,
		skinsVisible = state8,
		cosmetics = cosmetics,
		selectedCosmetic = state10,
		selectedCosmeticType = state11,
		onSelectCosmetic = useCallback(function(p, p2)
			setState9(p)
			setState10(p2)
		end, {}),
		consumables = consumables,
		equipedConsumables = state12,
		selectedConsumable = state14,
		onEquipConsumable = useCallback(function(_) end, {}),
		onClickConsumable = useCallback(function(p)
			setState11(p)
		end, {}),
		onClickSkins = useCallback(function()
			setState7("Default")
			setState8(not state8)
		end, { state8 }),
		onPreviewTowerSkin = function()
			print("Preview tower skin")
		end,
		clickedSkin = useCallback(function(p)
			setState7(p)
		end, {}),
		onClickGolden = useCallback(function()
			print("works in view not the story")
		end, { state6 }),
		towerInventory = towerInventory2,
		clickedTower = useCallback(function(p)
			if state7 ~= "Default" then
				setState7("Default")
			end

			v11()
			setState6(p)
		end, { state7 }),
		filterItemChanged = useCallback(function(p, active)
			setState14(function(items)
				local result = {}

				for _, item in items do
					if item.filterName == p then
						table.insert(result, { filterName = item.filterName, active = active })
					else
						table.insert(result, item)
					end
				end

				return result
			end)
		end, {}),
		searchQueryChanged = useCallback(function(p)
			setState4(p)
		end, {}),
		selectedInventoryLayout = state3,
		toggleSelectedInventoryLayoutChange = toggleSelectedInventoryLayoutChange
	})

	return React.createElement(React.Fragment, nil, {
		element,
		prompt = state21 and createElement(Prompt, state21)
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(render, {}))

	return function()
		root:unmount()
	end
end