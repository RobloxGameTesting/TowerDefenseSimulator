local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AbilitiesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AbilitiesStore)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
local NewUpgrade = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade)

local UpgradeViewSelector = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradeViewSelector)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local usePlayerReplicator = require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayerReplicator)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)
local useReplicatorBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatorBinding)
local useView = require(ReplicatedStorage.Client.Interfaces.Hooks.useView)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local memo = React.memo
local useState = React.useState

local v = memo(function(_)
	local v = useCharmSelector(UpgradesStore.getState, UpgradeViewSelector.select, nil, UpgradeViewSelector.isEqual)

	local v2 = useReplicatedState(GameState.State, "GameOver")
	local v3 = useReplicatedState(GameState.State, "AllowedUpgradeTower")
	local unsellable = useReplicatedState(GameState.State, "Unsellable")
	local inflation = useReplicatedState(GameState.State, "GlobalModifiersEnabled", {}).Inflation

	local v4, v5 = useView(true)
	local v6 = useViewEnabled("Upgrades")
	local v7 = useViewEnabled("Hotbar")

	local playerCash = useReplicatorBinding(usePlayerReplicator(), "Cash", 0)
	local state, setState = useState(0)
	local state2, setState2 = useState(false)
	local state3, setState3 = useState({})
	local _, setState4 = useState({})
	local state4, setState5 = useState(false)

	local state5, setState6 = useState(0)
	local state6, setState7 = useState(0)
	local state7, setState8 = useState(false)

	local gameMode = useGameStateValue("GameMode", "", false)

	local v8 = not (v3 and v.tower) or v3 == v.tower

	local v9 = not v2

	if v9 then
		if v.enabled == true then
			v9 = not (v.disabled == true) and v8
		else
			v9 = false
		end
	end

	local v10 = useRef(v.model)
	v10.current = v.model

	local onTarget = useCallback(function(p)
		UpgradesStore.Target:Fire(v10.current, p)
	end, {})

	local onAbility = useCallback(function(p: string)
		AbilitiesStore.UseAbility:Fire(v10.current, p)
	end, {})

	local onUpgrade = useCallback(function(p: number, p2: number?)
		UpgradesStore.Upgrade:Fire(v10.current, p, p2)
	end, {})

	local onOption = useCallback(function(p: string, p2: string, p3)
		UpgradesStore.UpdateOption:Fire(v10.current, p, p2, p3)
	end, {})

	local onSell = useCallback(function()
		UpgradesStore.Sell:Fire(v10.current)
	end, {})

	useEffect(function()
		local v11 = Maid.new()

		if v.model and v.model:FindFirstChild("TowerReplicator") then
			local v12 = TagReplicator.getTrackedReplicator(v.model.TowerReplicator)

			if not v12 then
				v12 = TagReplicator.getReplicatorEntityFromFolder(v.model.TowerReplicator)
				v11:Mark(v12)
			end

			local statusEffects = v.model.TowerReplicator:FindFirstChild("StatusEffects")

			local v13 = statusEffects and TagReplicator.getReplicatorEntityFromFolder(statusEffects)

			if v13 then
				v11:Mark(v13)

				local function updateStatusEffects() -- 2 equivalent calls inferred from this helper
					local clone = tbl.clone(v13:GetAllStates())
					setState3(clone)
					setState5(clone.FullRefund ~= nil)
					setState2(clone.Hologram ~= nil)
				end

				updateStatusEffects() -- inferred equivalent call
				v11:Mark(v13.Changed:Connect(function()
					updateStatusEffects() -- inferred equivalent call
				end))
			end

			if v12 then
				setState(v12:Get("UID"))
				setState4(v12:Get("DisabledAbilities") or {})

				setState6(tbl.count(v12:Get("TowersSelected") or {}))
				setState7(v12:Get("TowersCanSelect") or 0)

				setState8(v12:Get("TowersSelected") or false)

				v11:Mark(v12:GetStateChangedSignal("TowersSelected"):Connect(function(options)
					setState6(tbl.count(options or {}))
					setState8(options or false)
				end))

				v11:Mark(v12:GetStateChangedSignal("TowersCanSelect"):Connect(function(value)
					setState7(value or 0)
				end))

				v11:Mark(v12:GetStateChangedSignal("DisabledAbilities"):Connect(function(options)
					setState4(options or {})
				end))
			end
		else
			setState(0)
			setState3({})
			setState4({})
			setState5(false)
			setState2(false)
			setState6(0)
			setState7(0)
			setState8(false)
		end

		return function()
			v11:Destroy()
		end
	end, { v })

	useEffect(function()
		SandboxStore.setDisabledModifier("Upgrades", v9)

		if not v9 then
			return
		end

		v5("Upgrades")

		return function()
			if v4:getValue() == "Upgrades" then
				v5("")
			end
		end
	end, { v9 })

	useEffect(function()
		if v9 and v7 then
			v5("Upgrades")
		end
	end, { v9, v7 })

	local v11 = {}
	v11.Visible = v6 and v9
	v11.PlayerCash = playerCash
	v11.gameMode = gameMode
	v11.TowersSelection = state7
	v11.TowersSelectionAmount = state6
	v11.TowersSelected = state5
	v11.Level = v.level
	v11.Tower = v.tower
	v11.TowerDisplayName = v.towerDisplayName
	v11.Golden = v.golden
	v11.Damage = v.damage
	v11.Cash = v.cash
	v11.Spent = v.spent
	v11.IsFullRefund = state4
	v11.Target = v.target
	v11.Ammo = v.ammo
	v11.MaxAmmo = v.maxAmmo
	v11.OwnerName = v.ownerName
	v11.Model = v.model
	v11.Buffs = v.buffs
	v11.Options = v.options
	v11.Locked = v.locked
	local path

	if v.path and v.path > 0 then
		path = v.path
	end

	v11.Path = path
	v11.Valid = v.valid
	v11.UID = state
	v11.StatusEffects = state3
	v11.Hologram = state2
	v11.Unsellable = unsellable
	v11.Inflation = inflation

	v11.OnTarget = onTarget
	v11.OnAbility = onAbility
	v11.OnUpgrade = onUpgrade
	v11.OnOption = onOption
	v11.OnSell = onSell
	return createElement(NewUpgrade, v11)
end, function(): boolean
	return true
end)

return function()
	if workspace.Type.Value ~= "Game" then
		return nil
	end

	local playerGui = Players.LocalPlayer.PlayerGui
	local reactUpgrades = playerGui:FindFirstChild("ReactUpgrades") or Create("ScreenGui", {
		Name = "ReactUpgrades",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 1003,
		Parent = playerGui
	})

	reactUpgrades.DisplayOrder = 1003

	return ReactRoblox.createPortal({ upgrades = createElement(v) }, reactUpgrades)
end