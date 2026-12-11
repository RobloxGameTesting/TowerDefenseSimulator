local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local TowerAbilityIcons = require(ReplicatedStorage.Shared.Modules.TowerAbilityIcons)
local TowerUpgradeUtils = require(ReplicatedStorage.Shared.Modules.TowerUpgradeUtils)
local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local AbilitiesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AbilitiesStore)
local AbilityAmmoStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AbilityAmmoStore)
local Charm = require(ReplicatedStorage.Packages.Charm)
local TowerStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.TowerStore)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local Ability = require(ReplicatedStorage.Client.Interfaces.Game.Components.Ability)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)
local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect
local useState = React.useState
local useMemo = React.useMemo
local useBinding = React.useBinding
local useRef = React.useRef
local useSpring = ReactFlow.useSpring

local UserId = Players.LocalPlayer.UserId

local udim = UDim2.fromOffset(0, 0)
local v = {}
local udim2 = UDim.new(0.25, 0)
local udim3 = UDim.new(0.7, 0)

local characterPosition = Vector3.new(0, 0, 0)
local function getCharacterPosition() -- 1 equivalent call inferred from this helper
	local character = Players.LocalPlayer.Character

	if character and character.PrimaryPart then
		characterPosition = character.PrimaryPart.Position
	end

	return characterPosition
end

local function getGroupedAbilities(items)
	local v2 = {}
	local v3 = 1
	local groupedAbilities = {}

	for k, item in items do
		if item:Get("OwnerId") ~= UserId then
			continue
		end

		local name = item:Get("Name")
		local goldenPerks = item:Get("GoldenPerks")

		local troops = Troops(name)

		if not troops then
			continue
		end

		local abilities = troops.Stats[goldenPerks and "Golden" or "Default"].Defaults.Abilities

		if not abilities then
			continue
		end

		local displayName = troops.Properties.DisplayName or name
		local disabledAbilities = item:Get("DisabledAbilities") or v

		for _, ability in abilities do
			if
				disabledAbilities[ability.Name]
				or ability.ExcludeModes and tbl.find(ability.ExcludeModes, GameState.GameMode)
			then
				continue
			end

			local v4 = v2[ability.Name]

			if not v4 then
				v4 = {
					Name = ability.Name,
					FormattedName = ability.Name:gsub("[^%w]", ""),
					Tower = displayName,
					Index = v3,
					Abilities = {}
				}

				groupedAbilities[v3] = v4
				v2[ability.Name] = v4
				v3 += 1
			end

			tbl.insert(v4.Abilities, {
				Index = #v4.Abilities + 1,
				Available = false,
				Replicator = item,
				Ability = ability,
				Icon = TowerAbilityIcons.getIcon(troops, k and k.Name, ability),
				Model = k,
				Tower = displayName,
				LevelLocked = true
			})
		end
	end

	tbl.sort(groupedAbilities, function(p, p2): boolean
		return p.Tower < p2.Tower
	end)

	return groupedAbilities
end

local function getAbilityAmmoId(ability) -- 1 equivalent call inferred from this helper
	return ability.Ability.Name .. ability.Replicator:Get("UID")
end

local function getAbilitySubscriptions(items)
	local set = {}
	local modelSet = {}

	for _, item in items do
		for _, ability in item.Abilities do
			set[getAbilityAmmoId(ability)] = true -- inferred equivalent call
			modelSet[ability.Model] = true
		end
	end

	return { ammoIds = set, models = modelSet }
end

local function hasRelevantChange(current, current2, items): boolean -- 2 equivalent calls inferred from this helper
	for k in items do
		if current[k] ~= current2[k] then
			return true
		end
	end

	return false
end

local function customSort(characterPosition2: Vector3, data, data2): boolean
	if data.LevelLocked and not data2.LevelLocked then
		return false
	end

	if not data.LevelLocked and data2.LevelLocked or data.Available and not data2.Available then
		return true
	end

	if not data.Available and data2.Available then
		return false
	end

	if data.DeltaTime > 0 and data2.DeltaTime > 0 then
		return data.DeltaTime < data2.DeltaTime
	end

	if data.currentAmmo and data2.currentAmmo and data.currentAmmo ~= data2.currentAmmo then
		return data.currentAmmo > data2.currentAmmo
	end

	local position = data.Model:GetPivot().Position
	local position2 = data2.Model:GetPivot().Position

	return (position - characterPosition2).Magnitude < (position2 - characterPosition2).Magnitude
end

local function sortAbilities(items, current, current2)
	local characterPosition2 = getCharacterPosition() -- inferred equivalent call
	local v2 = false

	for _, item in items do
		for _, ability in item.Abilities do
			local v3 = current2[ability.Model] or v
			local upgrade = ability.Replicator.State.Upgrade
			local path = ability.Replicator:Get("Path") or 0

			local available = ability.Available
			local levelLocked = ability.LevelLocked
			local deltaTime = ability.DeltaTime
			local maxDeltaTime = ability.MaxDeltaTime
			local currentAmmo = ability.currentAmmo
			local maxAmmo = ability.maxAmmo
			local interval = ability.interval
			local startTick = ability.startTick
			local syncPoint = ability.syncPoint

			local v4 = v3[item.FormattedName]

			local available2 = not (v4 and v4.deltaTime and v4.deltaTime > 0)

			local levelLocked2 = upgrade < ability.Ability.Level
				or not TowerUpgradeUtils.matchesPath(ability.Ability, path)

			if levelLocked2 then
				available2 = false
			end

			local v5 = current[ability.Ability.Name .. ability.Replicator:Get("UID")]
			local ammo, maxAmmo2, interval2, startTick2, syncPoint2

			if v5 then
				if v5.ammo ~= nil and v5.ammo <= 0 then
					available2 = false
				end

				ammo = v5.ammo
				maxAmmo2 = v5.maxAmmo
				interval2 = v5.interval
				startTick2 = v5.startTick
				syncPoint2 = v5.syncPoint
			end

			local deltaTime2 = v4 and v4.deltaTime or 0
			local maxDeltaTime2 = v4 and v4.maxDeltaTime or 0

			ability.Available = available2
			ability.LevelLocked = levelLocked2
			ability.currentAmmo = ammo
			ability.maxAmmo = maxAmmo2
			ability.interval = interval2
			ability.startTick = startTick2
			ability.syncPoint = syncPoint2
			ability.DeltaTime = deltaTime2
			ability.MaxDeltaTime = maxDeltaTime2

			if not (available ~= available2 or levelLocked ~= levelLocked2 or deltaTime ~= deltaTime2 or maxDeltaTime ~= maxDeltaTime2 or currentAmmo ~= ammo or maxAmmo ~= maxAmmo2 or interval ~= interval2 or startTick ~= startTick2 or syncPoint ~= syncPoint2) then
				continue
			end

			v2 = true
		end

		local clone = tbl.clone(item.Abilities)

		tbl.sort(item.Abilities, function(p, p2)
			return customSort(characterPosition2, p, p2)
		end)

		v2 = v2 or not tbl.shallowCompare(clone, item.Abilities)

		tbl.clear(clone)
	end

	return v2
end

local function canRenderAbilityGroup(abilities): boolean
	for _, item in abilities do
		local path = item.Replicator:Get("Path") or 0

		if
			item.Ability.Level <= item.Replicator:Get("Upgrade")
			and TowerUpgradeUtils.matchesPath(item.Ability, path)
		then
			return true
		end
	end

	return false
end

local function useGroupedAbilities()
	local _, setState = useState({})
	local v2 = ReactCharm.useSignalState(TowerStore.getState)
	local v3 = useRef(AbilityAmmoStore.getState())
	local v4 = useRef(AbilitiesStore.getState())

	local state, setState2 = useState({})

	local v5 = useMemo(function()
		return Maid.new()
	end, {})

	local v6 = useMemo(function()
		return Signal.new()
	end, {})

	local v7 = useMemo(function()
		return getGroupedAbilities(v2)
	end, { v2, state })

	local v8 = useMemo(function()
		return getAbilitySubscriptions(v7)
	end, { v7 })

	useEffect(function()
		return function()
			v5:Destroy()
			v6:Destroy()
		end
	end, {})

	useEffect(function()
		local flag = false
		local heartbeatConnection = nil

		local function update() -- 6 equivalent calls inferred from this helper
			if flag then
				return
			end

			flag = true
			heartbeatConnection = RunService.Heartbeat:Connect(function()
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
				flag = false

				debug.profilebegin("AbilityState_UIResort")
				debug.profilebegin("UIFanout_AbilitiesResort")
				local v9 = sortAbilities(v7, v3.current, v4.current)

				debug.profileend()
				debug.profileend()

				if v9 then
					setState({})
				end
			end)
		end

		for _, v9 in v2 do
			v5:Mark(v9:GetStateChangedSignal("Upgrade"):Connect(update))

			v5:Mark(v9:GetStateChangedSignal("DisabledAbilities"):Connect(function()
				setState2({})
				update() -- inferred equivalent call
			end))
		end

		for _, v9 in v7 do
			for _, ability in v9.Abilities do
				v5:Mark(ability.Replicator:GetStateChangedSignal("Upgrade"):Connect(update))
				v5:Mark(ability.Replicator:GetStateChangedSignal("Path"):Connect(update))

				v5:Mark(ability.Replicator:GetStateChangedSignal("DisabledAbilities"):Connect(function()
					setState2({})
					update() -- inferred equivalent call
				end))
			end
		end

		v5:Mark(v6:Connect(update))
		v5:Mark(Charm.listen(AbilitiesStore.getState, function(current)
			local current2 = v4.current
			v4.current = current

			if hasRelevantChange(current2, current, v8.models) then -- inferred equivalent call
				update() -- inferred equivalent call
			end
		end))
		v5:Mark(Charm.listen(AbilityAmmoStore.getState, function(current)
			local current2 = v3.current
			v3.current = current

			if hasRelevantChange(current2, current, v8.ammoIds) then -- inferred equivalent call
				update() -- inferred equivalent call
			end
		end))
		v5:Mark(UserInputService.InputChanged:Connect(function(input, gameProcessed)
			if gameProcessed or input.UserInputType ~= Enum.UserInputType.TextInput then
				return
			end

			update() -- inferred equivalent call
		end))
		update() -- inferred equivalent call
		return function()
			if heartbeatConnection then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end

			v5:Sweep()
		end
	end, { v7, v5, v6, v8, v2 })

	return v7, useCallback(function()
		v6:Fire()
	end, {}), v3.current
end

local memo = React.memo(function(props)
	local ability = props.Ability
	local model = props.Model
	local disabled = props.Disabled or props.Current ~= true
	local v2 = props.Visible == nil or props.Visible

	local v3 = useReplicatedState(props.Replicator, "DisabledAbilities", v)
	local v4 = useGameStateValue("TimeScale")

	local stateKey = TowerAbilityIcons.getStateKey(ability)
	local v5

	if stateKey then
		v5 = props.Replicator
	end

	local v6 = useReplicatedState(v5, stateKey or "", nil)
	local stateIcon = TowerAbilityIcons.resolveStateIcon(ability.IconByState, v6, props.Icon or ability.Icon)

	local scale, v7 = useTween(
		props.Scale,
		TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		nil,
		true
	)

	local position, v8 = useTween(
		props.Position or udim,
		TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		nil,
		true
	)

	v7(props.Scale or 1)
	v8(props.Position or udim)

	local _, v9 = useBinding(props.SyncPoint or 0)

	local percentageProgress, v10 = useSpring({ start = 0, speed = 15, damper = 0.7 })

	local v11, v12 = useBinding(-1)

	local bounceSpring, v13 = useSpring({ start = 0, speed = 20, damping = 0.6 })

	local durationBounceSpring, v14 = useSpring({ start = 0, speed = 25, damping = 0.7 })

	local interval = props.Interval
	local startTick = props.StartTick
	local v15

	if interval == nil or startTick == nil then
		v15 = false
	else
		v15 = interval > 0
	end

	local state, setState = useState(0)
	local v16 = useRef(nil)

	useEffect(function()
		local current = v16.current
		v16.current = { abilityName = ability.Name, ammo = props.Ammo }

		if not current or current.abilityName ~= ability.Name then
			return
		end

		if typeof(current.ammo) == "number" and typeof(props.Ammo) == "number" and props.Ammo < current.ammo then
			setState(function(p)
				return p + 1
			end)
		end
	end, { ability.Name, props.Ammo })

	local function onHover(flag: boolean)
		if props.SetHoveredTowerGroup then
			props.SetHoveredTowerGroup(function(p)
				if flag then
					return props.GroupName
				end

				return if p ~= props.GroupName then p else nil
			end)
		end

		if props.OnUpdate then
			props.OnUpdate()
		end
	end

	useEffect(function()
		return function()
			if props.SetHoveredTowerGroup then
				props.SetHoveredTowerGroup(function(p)
					if p == props.GroupName then
						return nil
					end

					return p
				end)
			end
		end
	end, { props.GroupName, props.SetHoveredTowerGroup })

	useEffect(function()
		if not props.SyncPoint then
			return
		end

		v9(props.SyncPoint)
	end, { props.SyncPoint })

	local function isFull(): boolean -- 2 equivalent calls inferred from this helper
		return typeof(props.Ammo) == "number" and typeof(props.MaxAmmo) == "number" and props.Ammo >= props.MaxAmmo
	end

	useEffect(function()
		if v15 and not isFull() then -- inferred equivalent call
			local v17 = 0

			local function updateProgress()
				local v18 = math.clamp(ServerTicks.getTime() - startTick, 0, interval)
				local target = math.clamp(v18 / interval, 0, 1)
				local v19 = math.ceil((math.max(0, interval - v18)))

				if v11:getValue() ~= v19 then
					v14({ force = 8 })
					v10({ target = target })

					v17 = target
				end

				if v19 < 1 and v17 ~= 0 then
					v13({ force = 15 })
					v10({ target = 0 })
					v17 = 0
				end

				v9(v18)
				v12(v19)
			end

			updateProgress()

			local renderSteppedConnection = nil
			renderSteppedConnection = RunService.RenderStepped:Connect(function()
				if isFull() then -- inferred equivalent call
					renderSteppedConnection:Disconnect()
				else
					updateProgress()
				end
			end)

			return function()
				v13({ force = 15 })
				v10({ target = 0 })

				v12(-1)
				v10({ target = 0 })

				if renderSteppedConnection.Connected then
					renderSteppedConnection:Disconnect()
				end
			end
		end

		v9(0)
		v12(-1)
		v10({ target = 0 })
	end, { props.Ammo, props.MaxAmmo, v15, startTick, v4, interval })

	local v17 = {
		Ammo = props.Ammo,
		MaxAmmo = props.MaxAmmo,
		TimeLeft = 0,
		OnSelected = 0,
		Size = 0,
		Position = 0,
		ZIndex = 0,
		Visible = 0,
		OnReady = 0,
		OnHover = 0,
		Price = 0,
		ForcedLocked = 0,
		LayoutOrder = 0,
		Disabled = 0,
		Scale = 0,
		Name = 0,
		DisplayName = 0,
		Description = 0,
		TowerName = 0,
		Icon = 0,
		CoolDown = 0,
		Model = 0,
		UseBorder = true,
		ShowTimeLeftAtZero = 0,
		HideTimeLeftAboveAmmo = 0,
		HideSingleAmmoCount = 0,
		HotkeyDark = 0,
		ActivationSignal = 0,
		Callback = 0,
		percentageProgress = 0,
		bounceSpring = 0,
		durationBounceSpring = 0
	}
	local timeLeft

	if v15 then
		timeLeft = v11
	end

	v17.TimeLeft = timeLeft
	v17.OnSelected = props.OnSelected

	v17.Size = props.Size
	v17.Position = position

	v17.ZIndex = props.ZIndex
	v17.Visible = v2 and not disabled
	v17.OnReady = props.OnUpdate
	v17.OnHover = onHover
	v17.Price = ability.Price
	v17.ForcedLocked = v3[ability.Name] or false
	v17.LayoutOrder = props.Index

	v17.Disabled = disabled
	v17.Scale = scale

	v17.Name = ability.Name
	v17.DisplayName = ability.DisplayName
	v17.Description = ability.Description
	v17.TowerName = props.TowerName
	v17.Icon = stateIcon
	v17.CoolDown = ability.Debounce or 0
	v17.Model = model

	v17.ShowTimeLeftAtZero = props.ShowTimeLeftAtZero
	v17.HideTimeLeftAboveAmmo = props.HideTimeLeftAboveAmmo
	v17.HideSingleAmmoCount = props.HideSingleAmmoCount
	v17.HotkeyDark = props.HotkeyDark
	v17.ActivationSignal = state

	function v17.Callback(): boolean
		if props.Ammo and props.Ammo <= 0 then
			v13({ force = 15 })
			return false
		end

		AbilitiesStore.UseAbility:Fire(model, ability.Name)
		return true
	end

	v17.percentageProgress = percentageProgress
	v17.bounceSpring = bounceSpring
	v17.durationBounceSpring = durationBounceSpring
	return createElement(Ability, v17)
end, function(data, data2): boolean
	if
		data.Disabled == data2.Disabled
		and data.Ammo == data2.Ammo
		and data.MaxAmmo == data2.MaxAmmo
		and data.Interval == data2.Interval
		and data.StartTick == data2.StartTick
		and data.Index == data2.Index
		and data.ZIndex == data2.ZIndex
		and data.Ability == data2.Ability
		and data.Icon == data2.Icon
		and data.TowerName == data2.TowerName
		and data.CoolDown == data2.CoolDown
		and data.ShowTimeLeftAtZero == data2.ShowTimeLeftAtZero
		and data.HideTimeLeftAboveAmmo == data2.HideTimeLeftAboveAmmo
		and data.HideSingleAmmoCount == data2.HideSingleAmmoCount
		and data.HotkeyDark == data2.HotkeyDark
		and data.GroupName == data2.GroupName
		and data.SetHoveredTowerGroup == data2.SetHoveredTowerGroup
	then
		return data.Model == data2.Model
	end

	return false
end)

local function getAbilityAmmo(abilityAmmoStore, ability) -- 1 equivalent call inferred from this helper
	local v2 = abilityAmmoStore[ability.Ability.Name .. ability.Replicator:Get("UID")]
	local v3 = v2 and v2.ammo
	local maxAmmo = v2 and v2.maxAmmo

	if v3 == nil then
		v3 = ability.currentAmmo
	end

	if maxAmmo == nil then
		maxAmmo = ability.maxAmmo
	end

	return v2, v3, maxAmmo
end

local function GroupedAbility(props)
	local index = props.Index
	local abilities = props.Abilities
	local disabled = props.Disabled
	local abilityAmmoStore = props.AbilityAmmoStore
	local v2 = nil
	local count = 0
	local v3 = nil
	local ammo = 0
	local maxAmmo = 0
	local v4 = nil
	local flag = false
	local v5 = nil

	for _, ability in abilities do
		local v6 = ability.Ability.Level > ability.Replicator:Get("Upgrade")
		local path = ability.Replicator:Get("Path") or 0

		if v6 or not TowerUpgradeUtils.matchesPath(ability.Ability, path) then
			continue
		end

		local abilityAmmo, v7, maxAmmo2 = getAbilityAmmo(abilityAmmoStore, ability) -- inferred equivalent call

		if v7 ~= nil then
			ammo += v7
			maxAmmo += maxAmmo2 or v7
			flag = true
		end

		if not v2 then
			v5 = abilityAmmo
			v2 = ability
		end

		if ability.Available then
			count += 1
		end

		if not ability.Available or v3 then
			continue
		end

		v4 = abilityAmmo
		v3 = ability
	end

	if not v3 then
		v4 = v5
		v3 = v2
	end

	if not v3 then
		return nil
	end

	local syncPoint = v4 and v4.syncPoint or v3.syncPoint
	local interval = v4 and v4.interval or v3.interval
	local startTick = v4 and v4.startTick or v3.startTick

	if flag then
		if not (maxAmmo > 0) then
			maxAmmo = ammo
		end
	elseif count == 0 and v3.DeltaTime and v3.MaxDeltaTime then
		local maxDeltaTime = v3.MaxDeltaTime

		if maxDeltaTime > 0 and v3.DeltaTime > ServerTicks.getTime() then
			startTick = v3.DeltaTime - maxDeltaTime
			interval = maxDeltaTime
			ammo = count
			maxAmmo = 1
		else
			maxAmmo = count
			ammo = maxAmmo
		end
	else
		maxAmmo = count
		ammo = maxAmmo
	end

	return createElement(memo, {
		Current = true,
		Position = UDim2.fromOffset(0, 0),
		Disabled = disabled,
		OnUpdate = props.Updated,
		Replicator = v3.Replicator,
		Ability = v3.Ability,
		Icon = v3.Icon,
		Model = v3.Model,
		TowerName = v3.Tower,
		GroupName = props.GroupName,
		SetHoveredTowerGroup = props.SetHoveredTowerGroup,
		Index = index,
		Scale = 1,
		ZIndex = 1,
		Ammo = ammo,
		MaxAmmo = maxAmmo,
		SyncPoint = syncPoint,
		Interval = interval,
		StartTick = startTick,
		ShowTimeLeftAtZero = count == 0,
		HideTimeLeftAboveAmmo = 1,
		HideSingleAmmoCount = not flag
	})
end

return function(_)
	local visible = useCharmSelector(UpgradesStore.getState, function(p): boolean
		return p.enabled ~= true
	end, {})

	local v2, updated, abilityAmmoStore = useGroupedAbilities()
	local state, setState = useState(nil)
	local v3 = {}
	local v4 = {}
	local layoutOrder = 1
	local children = {}

	for _, v5 in v2 do
		if not canRenderAbilityGroup(v5.Abilities) then
			continue
		end

		local tower = v5.Tower

		if v3[tower] == nil then
			local v6 = {}

			v3[tower] = v6
			v4[tower] = 1

			children[layoutOrder] = createElement("Frame", {
				Size = UDim2.fromOffset(80, 80),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				LayoutOrder = layoutOrder,
				ZIndex = state == tower and 1000 or 1
			}, {
				listLayout = createElement("UIListLayout", {
					Padding = udim2,
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder
				})
			}, v6)

			layoutOrder += 1
		end

		local v6 = v4[tower]
		local element = createElement(GroupedAbility, {
			Index = v6,
			Name = v5.Name,
			Abilities = v5.Abilities,
			Updated = updated,
			Disabled = not visible,
			AbilityAmmoStore = abilityAmmoStore,
			GroupName = tower,
			SetHoveredTowerGroup = setState
		})

		v4[tower] += 1
		v3[tower][tostring(v6)] = element
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 16, 0.5, -36),
		Size = UDim2.fromOffset(64, 64),
		Visible = visible
	}, {
		uiScale = createElement("UIScale", { Scale = useScale(1.5) }),
		uIListLayout = createElement("UIListLayout", {
			Padding = udim3,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		content = React.createElement(React.Fragment, {}, children)
	})
end