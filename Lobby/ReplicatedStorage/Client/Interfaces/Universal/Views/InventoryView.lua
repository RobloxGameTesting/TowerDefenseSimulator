local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local Prompt = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Prompt)
local React = require(ReplicatedStorage.Shared.UI.React)

local useAvailableConsumables = require(ReplicatedStorage.Client.Interfaces.Hooks.useAvailableConsumables)

local useAvailableCosmetics = require(ReplicatedStorage.Client.Interfaces.Hooks.useAvailableCosmetics)
local useAvailableCrates = require(ReplicatedStorage.Client.Interfaces.Hooks.useAvailableCrates)

local useTowers = require(ReplicatedStorage.Client.Interfaces.Hooks.useTowers)
local useTowersAvailable = require(ReplicatedStorage.Client.Interfaces.Hooks.useTowersAvailable)
local useViewEnabled = require(Hooks.useViewEnabled)

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local Inventory = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Inventory)
local Network = require(ReplicatedStorage.Shared.UI.Network)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local ShopFocusStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.ShopFocusStore)
local ShopNavigation = require(ReplicatedStorage.Client.Interfaces.Lobby.Utility.ShopNavigation)
local Sift = require(ReplicatedStorage.Packages.Sift)
local SpotlightStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SpotlightStore)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local arePaidRandomItemsRestricted = require(ReplicatedStorage.Client.Interfaces.Lobby.Utility.arePaidRandomItemsRestricted)
local useAvailableSkins = require(ReplicatedStorage.Client.Interfaces.Hooks.useAvailableSkins)
local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useConfetti = require(ReplicatedStorage.Client.Interfaces.Hooks.useConfetti)
local useCrateQueue = require(ReplicatedStorage.Client.Interfaces.Hooks.useCrateQueue)
local useLoadoutSlots = require(ReplicatedStorage.Client.Interfaces.Hooks.useLoadoutSlots)
local useProductInfoMap = require(ReplicatedStorage.Client.Interfaces.Hooks.useProductInfoMap)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useTowerPurchaseData = require(ReplicatedStorage.Client.Interfaces.Hooks.useTowerPurchaseData)
local useViewEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEvent)

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Maid = require(ReplicatedStorage.Shared.Modules.GuiLib.Utilities.Maid)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local TowerAvailability = require(ReplicatedStorage.Shared.Modules.TowerAvailability)
local TowerExpUtil = require(ReplicatedStorage.Shared.Modules.TowerExpUtil)
local useFFlag = require(ReplicatedStorage.Client.Interfaces.Hooks.useFFlag)
local createElement = React.createElement

local useMemo = React.useMemo
local useEffect = React.useEffect
local useState = React.useState
local useCallback = React.useCallback
local useRef = React.useRef

local LocalPlayer = Players.LocalPlayer

local channel = Network.Channel("Inventory")
local channel2 = Network.Channel("Shop")
local channel3 = NewNetwork.Channel("Monetization")

local v = utf8.char(57346)

local flag = false

local v2 = {
	{
		Amount = 40,
		Direction = Vector2.new(-0.9, 0),
		Lifetime = 1,
		Force = 20,
		Radius = 5
	}
}

local v3 = {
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
	},
	Items = {
		{
			filterName = Enum2.ConsumableRarity.ToString(Enum2.ConsumableRarity.Common),
			active = false
		},
		{
			filterName = Enum2.ConsumableRarity.ToString(Enum2.ConsumableRarity.Uncommon),
			active = false
		},
		{
			filterName = Enum2.ConsumableRarity.ToString(Enum2.ConsumableRarity.Rare),
			active = false
		},
		{
			filterName = Enum2.ConsumableRarity.ToString(Enum2.ConsumableRarity.Epic),
			active = false
		},
		{
			filterName = Enum2.ConsumableRarity.ToString(Enum2.ConsumableRarity.Legendary),
			active = false
		}
	}
}

local v4 = { Cosmetics = true, Items = true }

local v5 = { [Enum2.TowerCategory.Evolved] = 4.5 }

local function getTowerCategoryLayoutOrder(p)
	return v5[tostring(p)] or tonumber(p) or 0
end

local v6 = { Enum2.CurrencyType.Free, Enum2.CurrencyType.Gems, Enum2.CurrencyType.Coins }

local function getPriceValueForCurrency(price, p)
	if not price then
		return nil
	end

	if price.Type == p then
		return price.Value or 0
	end

	for _, v7 in price do
		if typeof(v7) == "table" and v7.Type == p then
			return v7.Value or 0
		end
	end

	return nil
end

local function getTowerPurchaseSortPrice(p)
	local price = p.Properties and p.Properties.Price

	for _, v7 in v6 do
		local priceValueForCurrency = getPriceValueForCurrency(price, v7)

		if priceValueForCurrency ~= nil then
			return priceValueForCurrency
		end
	end

	return 1e999
end

local function InventoryViewBody(p)
	local v7 = useSound("Skin")
	local v8 = useSound("GoldenPerks")

	local v9 = useSound("Unequip")
	local v10 = useSound("Equip")

	local v11 = useSound("InventoryOpen")

	local enabled = p.enabled == true
	local function setView(p2: string) -- 14 equivalent calls inferred from this helper
		ViewController:setView(p2)
	end

	local v12 = useCallback(function(value: string?, value2: string?)
		Notification.Create({
			Text = value or "Purchase successful!",
			Color = Color3.fromRGB(0, 255, 50),
			Sound = value2 or "Purchase"
		})
	end, {})

	local state, setState = useState("Towers")
	local state2, setState2 = useState(nil)
	local state3, setState3 = useState("PvE")
	local state4, setState4 = useState("")
	local state5, setState5 = useState("")

	local state6, setState6 = useState(nil)
	local state7, setState7 = useState(nil)
	local towerPurchaseData, loadingTowerPurchaseData = useTowerPurchaseData(state6, enabled)

	local state8, setState8 = useState(false)
	local pvp = state3 == "PvP"
	local towerInventory, v13 = useCache("Inventory.Troops", {}, enabled)
	local towerInventorySkins, _ = useCache("Inventory.Skins", {}, enabled)
	local towerSkins = useAvailableSkins(state8 and state6, enabled)
	local v14 = useCrateQueue()

	useEffect(function()
		setState4("")
	end, { state8 })

	useEffect(function()
		if enabled then
			v11()
		end
	end, { enabled })

	local goldenEquipped = useMemo(function()
		return state6 and towerInventory[state6] and towerInventory[state6].GoldenPerks
	end, { towerInventory, state6 })

	local goldenTowersEquipped = useMemo(function()
		local result = {}

		for k, v15 in towerInventory do
			if v15.GoldenPerks then
				table.insert(result, k)
			end
		end

		return result
	end, { towerInventory })

	local isGolden = useMemo(function(): boolean
		if not (towerInventorySkins and towerInventorySkins[state6]) then
			return false
		end

		for _, v15 in towerInventorySkins[state6] do
			if v15.Name == "Golden" then
				return true
			end
		end

		return false
	end, { towerInventorySkins, state6 })

	local ownedTowers = useMemo(function()
		return Sift.Dictionary.keys(towerInventory)
	end, { towerInventory })

	local v15 = useTowersAvailable(pvp, towerInventory, enabled)
	local v16 = useTowers()

	local v17 = useAvailableCosmetics(enabled)

	local state9, setState9 = useState("Garry's Dance")
	local state10, setState10 = useState("emotes")

	local v18 = useAvailableCrates(towerInventory, towerInventorySkins, enabled)
	local v19 = useAvailableConsumables(pvp, enabled)

	local equipedConsumables, v20 = useCache("Equipped.Consumables", {}, enabled)

	local v21, v22 = useCache("Equipped.PVPConsumables", {}, enabled)
	equipedConsumables = pvp and v21 or equipedConsumables
	v20 = pvp and v22 or v20
	local state11, setState11 = useState(equipedConsumables[1] or nil)

	local owned = useCache("Values.SpinTickets", 0, enabled)
	local owned2 = useCache("Values.TimescaleTickets", 0, enabled)
	local owned3 = useCache("Values.ReviveTickets", 0, enabled)
	local state12, setState12 = useState(nil)
	local v23, v24, v25 = useProductInfoMap()
	local state13, setState13 = useState(nil)

	useEffect(function()
		local v26 = false
		task.spawn(function()
			local v27 = arePaidRandomItemsRestricted()

			if not v26 then
				setState13(v27)
			end
		end)

		return function()
			v26 = true
		end
	end, {})

	local tickets = useMemo(function()
		local canPurchase = state13 == false
		local v26

		if state13 == true then
			v26 = owned > 0
		else
			v26 = false
		end

		local v27 = {
			["Time Scale"] = {
				canPurchase = true,
				icon = Icons.Timescale,
				owned = owned2,
				productId = 1826104510
			},
			Revive = {
				canPurchase = true,
				icon = Icons.ReviveTickets,
				owned = owned3,
				productId = 1823882486
			}
		}

		if canPurchase or v26 then
			v27.Spin = {
				canPurchase = canPurchase,
				icon = Icons.Spin,
				owned = owned,
				productId = 1872969586
			}
		end

		for _, v28 in v27 do
			if v28.canPurchase == false then
				continue
			end

			local v29, v30 = v24(v28.productId, Enum.InfoType.Product)

			if not v30 then
				v25(v28.productId, Enum.InfoType.Product)
			end

			local price

			if v30 then
				price = v30.PriceInRobux
			end

			v28.price = price
			v28.loading = v29 and not v30
		end

		return v27
	end, { owned, owned2, owned3, v23, state13 })

	local selectedTowerStats = useMemo(function()
		return state6 and v15[state6] or {}
	end, { state6, v15 })
	useEffect(function()
		if state6 and not v15[state6] then
			setState6(nil)
			setState8(false)
		end
	end, { state6, v15 })
	local towerExp = useCache("TowerExp", {}, enabled)
	local showResearchButton = useMemo(function(): boolean
		if workspace.Type.Value ~= "Lobby" then
			return false
		end

		local properties = selectedTowerStats.Properties

		if properties then
			return properties.UpgradeUnlockTree ~= nil
		end

		return false
	end, { selectedTowerStats })
	local v26 = useMemo(function()
		return state6 and TowerExpUtil.getBuyAllLevelsProductId(state6) or nil
	end, { state6, selectedTowerStats })
	local v27 = useFFlag(TowerAvailability.FLAG_KEY, {}, { enabled = enabled })
	local v28 = useMemo(function()
		local properties = selectedTowerStats.Properties
		local progression = properties and properties.Progression

		if not (state6 and progression and TowerExpUtil.isProgressionReleased(state6, v27)) then
			return nil
		end

		local maxLevel = progression.MaxLevel
		local v28 = { TowerExp = towerExp }
		local level = TowerExpUtil.getLevel(v28, state6)
		local exp = TowerExpUtil.getExp(v28, state6)
		local v29 = TowerExpUtil.getTotalExpForLevel(state6, level) or 0
		local maxExp = TowerExpUtil.getExpForLevel(state6, level + 1) or 1
		local exp2 = math.max(exp - v29, 0)

		if maxLevel and maxLevel <= level then
			exp2 = maxExp
		end

		return { level = level, exp = exp2, maxExp = maxExp, maxLevel = maxLevel }
	end, { state6, selectedTowerStats, towerExp, v27 })
	local showBuyAllTowerLevelsButton = useMemo(function(): boolean
		if workspace.Type.Value ~= "Lobby" or showResearchButton or not v28 then
			return false
		end

		local maxLevel = v28.maxLevel

		if not maxLevel then
			return false
		end

		return type(v26) == "number"
			and not (v26 <= 0)
			and v28.level < maxLevel
			and table.find(ownedTowers, state6) ~= nil
	end, { state6, v28, ownedTowers, showResearchButton, v26 })

	local buyAllTowerLevelsButtonText = useMemo(function()
		local v29 = v26

		if type(v29) ~= "number" or v29 <= 0 then
			return "BUY ALL LEVELS"
		end

		local _, v30 = v24(v29, Enum.InfoType.Product)

		if v30 then
			return `BUY ALL LEVELS {v} {Comma(v30.PriceInRobux)}`
		end

		v25(v29, Enum.InfoType.Product)
		return "BUY ALL LEVELS"
	end, { v23, v26 })

	local v29, v30 = useCache("Equipped.PVPTroops", {}, enabled)
	local v31, v32 = useCache("Equipped.Troops", {}, enabled)

	local coins = useCache("Values.Coins", 0, enabled)
	local gems = useCache("Values.Gems", 0, enabled)
	local level = useCache("Values.Level", 0, enabled)

	local v56 = useMemo(function()
		return Sift.Array.filter(pvp and v29 or v31, function(p2): boolean
			return v15[p2] ~= nil
		end)
	end, { pvp, v29, v31, v15 })
	v32 = pvp and v30 or v32
	local numLoadoutsCanCreate = useLoadoutSlots()

	local state14, setState14 = useState(v3[state8])
	local v58 = useCallback(function()
		setState14(function(items)
			local result = {}
			local v59 = false

			for _, item in items do
				v59 = item.active and true or v59

				if item.divider then
					table.insert(result, item)
				else
					table.insert(result, { filterName = item.filterName, active = false })
				end
			end

			return if v59 then result else items
		end)
	end, { state14 })

	local v59 = useCallback(function(options, p2)
		local filterNameSet = {}
		local flag2 = false

		for _, v60 in state14 do
			if not v60.active or v60.divider then
				continue
			end

			filterNameSet[v60.filterName] = true
			flag2 = true
		end

		if p2 then
			local result = {}

			for k, v60 in options or {} do
				local str = Enum2.SkinRarity.ToString(v60.Rarity)

				v60.layOutOrder = -v60.Rarity

				if k == "Default" then
					v60.layOutOrder = -100
				end

				if flag2 then
					if filterNameSet[str] then
						result[k] = v60
					end

					if filterNameSet.Owned and v60.Owned and not result[k] then
						result[k] = v60
					end

					if
						filterNameSet.Equipped
						and towerInventory[state6]
						and towerInventory[state6].Skin == k
						and not result[k]
					then
						result[k] = v60
					end
				else
					result[k] = v60
				end
			end

			return result
		else
			if not flag2 then
				return options
			end

			local result = {}

			for k, option in options do
				local towers = {}

				for _, tower in option.towers do
					if filterNameSet[Enum2.TowerCategory.ToString(v15[tower.towerName].Properties.Category)] then
						table.insert(towers, tower)
					end

					if
						filterNameSet.Owned
						and table.find(ownedTowers, tower.towerName)
						and not table.find(towers, tower.towerName)
					then
						table.insert(towers, tower)
					end

					if
						not filterNameSet.Equipped
						or not table.find(v56, tower.towerName)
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
	end, { state14, v15, v56, ownedTowers, towerSkins })

	local v60 = useCallback(function(options, value, p2)
		if value == "" then
			return options
		end

		if p2 then
			local result = {}

			for k, v61 in options or {} do
				local displayName = v61.DisplayName or k

				if not string.find(string.lower(displayName), string.lower(value), 1, true) then
					continue
				end

				result[k] = v61
			end

			return result
		else
			local result = {}

			for k, option in options do
				local towers = {}

				for _, tower in option.towers do
					if not string.find(string.lower(tower.towerName), string.lower(value), 1, true) then
						continue
					end

					table.insert(towers, tower)
				end

				result[k] = { layOutOrder = option.layOutOrder, towers = towers }
			end

			return result
		end
	end, { v15, towerSkins })

	local v61 = useCallback(function(items, value)
		if value == "" then
			return items
		end

		local result = {}

		for k, item in items do
			if not string.find(string.lower(k), string.lower(value), 1, true) then
				continue
			end

			result[k] = item
		end

		return result
	end, { v18 })

	local v62 = useMemo(function()
		local result = {}

		for _, v63 in Enum2.TowerCategory do
			result[tonumber(v63)] = {
				layOutOrder = v5[tostring(v63)] or tonumber(v63) or 0,
				towers = {}
			}
		end

		for k, v63 in v15 do
			for k2, v64 in result do
				if tonumber(v63.Properties.Category) == k2 then
					table.insert(v64.towers, {
						towerName = k,
						price = getTowerPurchaseSortPrice(v63)
					})
				end
			end
		end

		return result
	end, { state14, v15, v56, ownedTowers, towerSkins })

	local toggleSelectedInventoryLayoutChange = useCallback(function()
		if state3 == "PvE" then
			setState3("PvP")
		else
			setState3("PvE")
		end
	end, { state3 })

	local towers = useMemo(function()
		return v59(v62)
	end, { v62 })
	towers = useMemo(function()
		return v60(towers, state4)
	end, { towers, state4 })

	towerSkins = useMemo(function()
		return v59(towerSkins, true)
	end, { towerSkins })
	towerSkins = useMemo(function()
		return v60(towerSkins, state4, true)
	end, { towerSkins, state4 })

	local crates = useMemo(function()
		return v61(v18, state4)
	end, { v18, state4 })

	useEffect(function()
		if state2 and not v18[state2] then
			setState2(nil)
		end
	end, { v18, state2 })

	local consumables = useMemo(function()
		local filterNameSet = {}
		local flag2 = false

		for _, v67 in state14 do
			if not v67.active or v67.divider then
				continue
			end

			filterNameSet[v67.filterName] = true
			flag2 = true
		end

		local result = {}

		for k, v67 in v19 do
			if not (state4 == "" or string.find(string.lower(k), string.lower(state4), 1, true)) then
				continue
			end

			if flag2 then
				local v68 = filterNameSet.Owned and v67.Owned and true or false

				local v69 = filterNameSet.Equipped and table.find(equipedConsumables, k) and true or v68

				local v70 = v67.Rarity and filterNameSet[Enum2.ConsumableRarity.ToString(v67.Rarity)] and true or v69

				if v67.Category and filterNameSet[Enum2.TowerCategory.ToString(v67.Category)] or v70 then
					result[k] = v67
				end
			else
				result[k] = v67
			end
		end

		return result
	end, { v19, state4, state14, equipedConsumables })

	local cosmetics = useMemo(function()
		if state4 == "" then
			return v17
		end

		local inventory = {}

		for k, v69 in v17.inventory do
			local v70 = {}
			inventory[k] = v70

			for k2, v71 in v69 do
				local title = v71.title or v71.Name

				if not string.find(string.lower(title), string.lower(state4), 1, true) then
					continue
				end

				v70[k2] = v71
			end
		end

		return { equipped = v17.equipped, inventory = inventory }
	end, { v17, state4 })

	useEffect(function()
		local v68 = state8

		if v4[state] then
			v68 = v4[state]
		end

		if v3[state] then
			setState14(table.clone(v3[state]))
		else
			setState14(table.clone(v3[v68]))
		end
	end, { state8, state })

	useEffect(function()
		if state8 then
			return
		end

		local v68 = v56[1]
		local v69 = nil

		local flag2 = false

		if v68 then
			for _, v71 in towers do
				for _, tower in v71.towers do
					v69 = v69 or tower.towerName

					if tower.towerName == v68 then
						flag2 = true
						break
					end
				end

				if flag2 then
					break
				end
			end
		end

		if flag2 then
			setState6(v68)
		else
			setState6(v69)
		end
	end, { state4 })

	useViewEvent("Inventory", "Select", function(p2, p3)
		if p2 == "Towers" and v15[p3] then
			setState7("Default")
			setState8(false)
			setState2(nil)
			setState7(nil)
			setState("Towers")
			setState6(p3)
			setState5(p3)
		end
	end, { v15 })

	local v68 = useCache("Equipped.Loadouts", {}, enabled)
	local loadouts = useMemo(function()
		return Sift.Array.map(v68, function(p2)
			local clone = table.clone(p2)
			clone.Towers = Sift.Array.filter(p2.Towers, function(p3): boolean
				if type(p3) == "table" then
					p3 = p3.name
				end

				return v15[p3] ~= nil
			end)

			return clone
		end)
	end, { v68, v15 })
	local state15, setState15 = useState(false)
	local state16, setState16 = useState(nil)

	local state17, setState17 = useState(nil)
	local v70 = useRef(nil)
	local v71, v72 = useConfetti(v2)

	local ref = useRef(nil)

	useEffect(function()
		if v71.current and ref.current then
			v71.current.Parent = ref.current
		end
	end, { v71, ref })

	useEffect(function()
		local v74 = Maid.new()

		v74:Mark(MarketplaceService.PromptProductPurchaseFinished:Connect(function(_, _, p2)
			if p2 then
				v72()
				v12()
			end
		end))

		v74:Mark(MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(_, _, p2)
			if p2 then
				v72()
				v12()
			end
		end))

		return function()
			v74:Destroy()
		end
	end, {})

	local function handleRestrictedCrateOpening(data)
		if not data.Status or data.Type ~= "Crate" or not data.Item then
			return
		end

		local item = data.Item
		local v74, v75 = channel:InvokeServer("Open", "Crate", item)

		if v75 then
			Notification.Error(v75)
			setView("Inventory") -- inferred equivalent call
		else
			if v74.resultType == "skins" then
				for _, result in v74.results do
					v14(v74.resultType, { Name = item, Troop = result.tower, Skin = result.skin })
				end
			elseif v74.resultType == "consumables" then
				v14(v74.resultType, { Name = item, Items = v74.results })
			end

			setView("Shop") -- inferred equivalent call
		end

		flag = false
	end

	local v74 = useCallback(function(p2: string)
		handleRestrictedCrateOpening({ Status = true, Type = "Crate", Item = p2 })
	end, { v14 })

	useViewEvent("Inventory", "OpenRestrictedCrate", v74, { v74 })

	useEffect(function()
		return channel3:onEvent("PurchaseConfirmation", function(data)
			if arePaidRandomItemsRestricted() and data.Status and data.Type == "Crate" and data.Item then
				handleRestrictedCrateOpening(data)
			end
		end)
	end, { v74 })

	local v75 = {}
	v75.level = level
	v75.gems = gems
	v75.coins = coins
	v75.goldenTowersEquipped = goldenTowersEquipped
	v75.cantAfford = useCallback(function()
		for _, v76 in towerPurchaseData do
			if not (v76.Eligible and tonumber(v76.Type) ~= Enum2.CurrencyType.Robux) then
				continue
			end

			local v77 = channel3:invokeServer("GetClosestProductCurrency", v76.Type, v76.Value)

			if v77 then
				MarketplaceService:PromptProductPurchase(LocalPlayer, v77.Id)
			end
		end
	end, { towerPurchaseData })

	v75.promptGift = useCallback(function(p2)
		ViewController:setView(`GiftProduct:{p2}`)
	end)

	v75.openCrate = useCallback(function(name)
		if flag then
			return
		end

		flag = true
		setView("Loading") -- inferred equivalent call
		warn("crate", name)
		local v76, v77 = channel:InvokeServer("Open", "Crate", name)

		if v77 then
			Notification.Error(v77)
		elseif v76.resultType == "skins" then
			for _, result in v76.results do
				v14(v76.resultType, { Name = name, Troop = result.tower, Skin = result.skin })
			end
		elseif v76.resultType == "consumables" then
			v14(v76.resultType, { Name = name, Items = v76.results })
		end

		setView("Inventory") -- inferred equivalent call
		flag = false
	end, {})

	v75.popUp = useCallback(function(current)
		if current then
			setState17(current)
			v70.current = current
		else
			local current2 = v70.current

			if current2 then
				current2.visible = false
				setState17(table.clone(current2))
			end
		end
	end, {})

	v75.purchasePrompt = useCallback(function(state18)
		local v76 = state18.selectedItem

		if state18.type == "Tower" or state18.type == "Evolution" then
			local v77 = v16[state18.selectedItem]

			v76 = v77 and v77.Properties and v77.Properties.DisplayName or state18.selectedItem
		end

		local description = `Are you sure you want to purchase "{v76}"?`
		local v78

		if state18 and state18.priceData then
			if state18.priceData[1] == nil or typeof(state18.priceData[1]) ~= "table" then
				v78 = { state18.priceData }
			else
				v78 = state18.priceData
			end

			for _, v79 in v78 do
				if v79.Type == Enum2.CurrencyType.Robux then
					if state18.type == "Tower Skin" then
						MarketplaceService:PromptProductPurchase(LocalPlayer, v79.Id)
					else
						MarketplaceService:PromptGamePassPurchase(LocalPlayer, v79.Id)
					end

					return
				end
			end
		else
			v78 = {}
		end

		if #v78 == 1 and v78[1].Type == Enum2.CurrencyType.Free then
			description = `Are you sure you want to purchase "{v76}" for free?`
		end

		local v79 = {
			[Enum2.CurrencyType.Coins] = "PurchaseCoins",
			[Enum2.CurrencyType.Gems] = "PurchaseGems"
		}
		local v80

		if #v78 == 1 then
			v80 = v79[v78[1].Type]
		else
			v80 = nil
		end

		local items = {}

		for _, v82 in v78 do
			table.insert(items, {
				icon = state18.icon or Icons[Enum2.CurrencyType.ToString(v82.Type)],
				value = Comma(v82.Value)
			})
		end

		local current = state18

		if current then
			current = {
				icon = Icons.Shop,
				title = "Confirm Purchase?",
				description = description,
				items = items,
				actions = 0
			}

			current.actions = {
				[`{state18.selectedItem} {state18.type}`] = {
					icon = nil,
					color = state18.color,
					text = "Purchase",
					onClick = function()
						setView("Loading") -- inferred equivalent call
						local v84, v85

						if state18.type == "Evolution" then
							local v86 = nil

							for k, v88 in v16 do
								if v88.Properties.EvolvedTo == state18.selectedItem then
									v86 = k
									break
								end
							end

							if v86 then
								v84, v85 = channel2:InvokeServer("EvolveTower", v86)
							else
								v84 = false
								v85 = "Could not find base tower"
							end
						else
							v84, v85 = channel2:InvokeServer("Purchase", state18.type, state18.selectedItem)
						end

						if not v84 then
							Notification.Error(v85 or `Failed to purchase {v76}.`)
						end

						setView("Inventory") -- inferred equivalent call

						if v84 then
							v12(`Purchased {v76}!`, v80)

							v72()
						end

						SpotlightStore.fire(v84 and "PromptPurchase" or "CancelPurchase")

						state18.cancelPurchase()
					end,
					layoutOrder = 1
				},
				[`cancelPrompt {state18.selectedItem} {state18.type}`] = {
					icon = nil,
					color = Color3.fromRGB(32, 32, 32),
					text = "Cancel",
					onClick = function()
						SpotlightStore.fire("CancelPurchase")
						state18.cancelPurchase()
					end,
					layoutOrder = 2
				}
			}
		end

		if state18 then
			setState17(current)
			v70.current = current
		else
			state18 = v70.current
			state18.visible = false
			setState17(table.clone(state18))
		end
	end, { state6 })
	v75.pvp = pvp
	v75.towerInventorySkins = towerInventorySkins
	v75.towersToDisplay = v56
	v75.numLoadoutsCanCreate = numLoadoutsCanCreate
	v75.loadoutsVisible = state15
	v75.loadoutsButtonClicked = useCallback(function()
		setState15(true)
	end, {})
	v75.loadouts = loadouts
	v75.onCloseLoadouts = useCallback(function()
		setState15(false)
	end, {})
	v75.createLoadout = useCallback(function(p2)
		setView("Loading") -- inferred equivalent call
		local v76, v77 = channel:InvokeServer("Loadout", "Create", p2, pvp)
		setView("Inventory") -- inferred equivalent call

		if v76 == false and v77 then
			Notification.Error(v77)
		end
	end, { pvp })
	v75.onRenameLoadout = useCallback(function(p2, p3)
		setView("Loading") -- inferred equivalent call
		local v76, v77 = channel:InvokeServer("Loadout", "Rename", p2, p3)
		setView("Inventory") -- inferred equivalent call

		if v76 == false and v77 then
			Notification.Error(v77)
		end
	end, { pvp })

	v75.onOverrideLoadout = useCallback(function(p2)
		setView("Loading") -- inferred equivalent call
		local v76, v77 = channel:InvokeServer("Loadout", "Update", p2, pvp)
		setView("Inventory") -- inferred equivalent call

		if v76 == false and v77 then
			Notification.Error(v77)
		end
	end, { pvp })

	v75.onEquipLoadout = useCallback(function(_, p2)
		channel:FireServer("Loadout", "Override", p2, pvp)
	end, { v32, pvp })
	v75.cosmetics = cosmetics
	v75.selectedCosmetic = state9
	v75.selectedCosmeticType = state10
	v75.onSelectCosmetic = useCallback(function(p2, p3)
		setState9(p2)
		setState10(p3)
	end, {})
	v75.onEquipCosmetic = useCallback(function(p2, value, p3)
		local v76 = value:gsub("s$", "")

		if p3 and v76 == "totem" then
			p2 = "Default"
			p3 = false
		end

		if v76 == "emote" or v76 == "sticker" then
			ViewController:getEmitter("EquipEmote"):Emit("Equip", p2, v76 == "sticker")
		else
			channel:FireServer(p3 and "Unequip" or "Equip", v76, p2)
		end
	end, {})
	v75.consumables = consumables
	v75.equipedConsumables = equipedConsumables
	v75.selectedConsumable = state11
	v75.onEquipConsumable = useCallback(function(p2)
		local MAX_CONSUMABLE_SLOTS = SharedGameConstants.MAX_CONSUMABLE_SLOTS
		local clone = table.clone(equipedConsumables)

		local index = table.find(equipedConsumables, p2)

		if index then
			table.remove(clone, index)
			v20(clone)
			channel:FireServer("Unequip", "Consumable", p2)
		else
			while MAX_CONSUMABLE_SLOTS <= #clone do
				table.remove(clone, 1)
			end

			table.insert(clone, p2)
			v20(clone)

			channel:FireServer("Equip", "Consumable", p2)
		end
	end, { equipedConsumables, v20 })
	v75.onClickConsumable = useCallback(function(p2)
		setState11(p2)
		setState12(nil)
	end, {})
	v75.tickets = tickets
	v75.selectedTicket = state12
	v75.showSpinTicketOdds = state13 == true
	v75.hideHotbar = state12 ~= nil
	v75.onClickTicket = useCallback(function(p2)
		setState12(p2)
		setState11(nil)
	end, {})
	v75.onPurchaseTicket = useCallback(function(p2)
		local v76 = tickets[p2]

		if v76 and v76.productId then
			if p2 == "Spin" and arePaidRandomItemsRestricted() then
				Notification.Error("Spin tickets are unavailable for your account.")
			else
				channel3:fireServer("PromptPurchase", v76.productId)
			end
		end
	end, { tickets })
	v75.onShowSpinTicketOdds = useCallback(function()
		ViewController:getEmitter("SpinWheelChances"):Emit("Open", "Inventory")
		ViewController:setView("SpinWheelChances")
	end, {})
	v75.crates = crates
	v75.goToCrateShop = useCallback(function()
		ViewController:getEmitter("Shop"):Emit("Select", "Crates")
		ViewController:setView("Shop")
	end, {})
	v75.selectedCrate = state2
	v75.showCrateOdds = true
	v75.selectCrate = useCallback(function(p2)
		setState16(nil)
		setState2(p2)
	end, {})
	function v75.onClickSpecialMode()
		if level < 25 then
			Notification.Error("You must be level 25 or higher to access Special Modes.")
		else
			ViewController:getEmitter("MatchmakingPrompt"):Emit("Show", "Special Modes", nil, "Difficulty")
		end
	end

	v75.setSelectedPreviewItem = setState16
	v75.selectedPreviewItem = state16
	v75.Visible = enabled
	v75.filterList = state14
	v75.selectedTab = state
	v75.selectedScrollingFrame = state5
	v75.setSelectedScrollingFrame = setState5

	function v75.onTabChange(p2)
		setState2(nil)
		setState12(nil)
		setState(p2)
	end
	function v75.onClose()
		setView("Hotbar") -- inferred equivalent call
		setState8(false)
		setState4("")
		setState2(nil)
		setState7(nil)
		setState("Towers")
	end

	v75.isGolden = isGolden
	v75.selectedTowerStats = selectedTowerStats
	local selectedTower

	if v15[state6] then
		selectedTower = state6
	end

	v75.selectedTower = selectedTower
	v75.selectedSkin = state7
	v75.towers = towers
	v75.towerSkins = towerSkins
	v75.ownedTowers = ownedTowers
	v75.equipedTowers = v56
	v75.towerPurchaseData = towerPurchaseData
	v75.loadingTowerPurchaseData = loadingTowerPurchaseData
	v75.showResearchButton = showResearchButton
	v75.showBuyAllTowerLevelsButton = showBuyAllTowerLevelsButton
	v75.buyAllTowerLevelsButtonText = buyAllTowerLevelsButtonText
	v75.onClickResearch = useCallback(function()
		if state6 and showResearchButton then
			local SkillTreeController = require(ReplicatedStorage.Client.Controllers.Lobby.SkillTreeController)
			SkillTreeController.openResearch(state6)
		end
	end, { state6, showResearchButton })
	v75.onClickBuyAllTowerLevels = useCallback(function()
		if not (state6 and showBuyAllTowerLevelsButton) then
			return
		end

		local v77, v78 = channel2:InvokeServer("PromptBuyAllTowerLevels", state6)

		if not v77 then
			Notification.Error(v78 or "Failed to prompt tower level purchase.")
		end
	end, { state6, showBuyAllTowerLevelsButton })
	v75.showTowerLevel = v28 ~= nil
	v75.towerLevel = v28 and v28.level
	v75.towerExp = v28 and v28.exp
	v75.towerMaxExp = v28 and v28.maxExp
	v75.skinsVisible = state8
	function v75.toggleEquipTowerSkin()
		if not (state6 and state7) then
			return
		end

		local v77 = towerInventory[state6]

		if not v77 then
			return
		end

		local skin = state7

		if v77.Skin == state7 then
			v9()
			skin = "Default"
		else
			v7()
		end

		local clone = table.clone(towerInventory)
		local clone2 = table.clone(v77)
		clone2.Skin = skin
		clone[state6] = clone2

		v13(clone)

		channel:FireServer("Equip", "Skin", state6, skin)
	end
	function v75.toggleEquipTower()
		if not state6 then
			return
		end

		local clone = table.clone(v56)
		local index = table.find(v56, state6)

		if index then
			v9()
			table.remove(clone, index)
		else
			v10()
			table.insert(clone, state6)
		end

		v32(clone)
		channel:FireServer(index and "Unequip" or "Equip", pvp and "PVPTower" or "Tower", state6)
	end
	function v75.onClickSkins()
		setState7("Default")
		setState8(not state8)
	end
	function v75.onPreviewTowerSkin()
		if not (state6 and state7) then
			return
		end

		local v77 = towerSkins[state7]
		ShopFocusStore.setShopFocusData({
			type = "skin",
			name = state6,
			skin = state7,
			displayName = v77 and v77.DisplayName or state7,
			rarity = v77 and v77.Rarity,
			owned = v77 and v77.Owned,
			returnView = "Inventory"
		})
		setView("ShopFocus") -- inferred equivalent call
	end
	function v75.clickedSkin(p2)
		setState7(p2)
	end

	v75.getMoreCurrency = useCallback(function(p2: string)
		local currencySection = ShopNavigation.getCurrencySection(p2)

		if not currencySection then
			return
		end

		ViewController:getEmitter("Shop"):Emit("Select", currencySection)
		ViewController:setView("Shop")
	end, {})

	v75.goldenEquipped = goldenEquipped

	v75.onClickGolden = useCallback(function()
		if not state6 then
			return
		end

		local clone = table.clone(towerInventory)
		clone[state6] = table.clone(towerInventory[state6])

		clone[state6].GoldenPerks = not clone[state6].GoldenPerks

		v13(clone)

		if goldenEquipped then
			v9()
		else
			v8()
		end

		channel:FireServer(goldenEquipped and "Unequip" or "Equip", "Golden", state6)
	end, { state6, goldenEquipped, towerInventory })
	v75.towerInventory = towerInventory
	function v75.clickedTower(p2)
		setState7("Default")
		v58()
		setState6(p2)
	end
	function v75.filterItemChanged(p2, active)
		setState14(function(items)
			local result = {}

			for _, item in items do
				if item.filterName == p2 then
					table.insert(result, { filterName = item.filterName, active = active })
				else
					table.insert(result, item)
				end
			end

			return result
		end)
	end
	function v75.searchQueryChanged(p2)
		setState4(p2)
	end
	v75.selectedInventoryLayout = state3
	v75.toggleSelectedInventoryLayoutChange = toggleSelectedInventoryLayoutChange
	local element = createElement(Inventory, v75)

	local screen = p.screen

	screen.IgnoreGuiInset = true
	screen.ClipToDeviceSafeArea = false

	return React.createElement(React.Fragment, nil, {
		frameConfetti = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ref = ref
		}),
		element,
		prompt = state17 and enabled and createElement(Prompt, state17)
	})
end

return function(options)
	local enabled = useViewEnabled("Inventory")

	return createElement(InventoryViewBody, Sift.Dictionary.join(options or {}, {
		enabled = enabled
	}))
end