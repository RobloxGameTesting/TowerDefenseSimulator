if workspace:WaitForChild("Type").Value ~= "Game" then
	return function(): nil
		return nil
	end
end

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local ChatColorUtil = require(ReplicatedStorage.Shared.Modules.ChatColorUtil)
local Communication = require(ReplicatedStorage.Shared.Data.Communication)
local CommunicationConfig = require(ReplicatedStorage.Shared.Data.CommunicationConfig)

local CommunicationController = require(ReplicatedStorage.Client.Controllers.Game.CommunicationController)

local CommunicationPlacementController = require(ReplicatedStorage.Client.Controllers.Game.CommunicationPlacementController)

local CommunicationStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.CommunicationStore)
local EmoteWheel = require(ReplicatedStorage.Client.Interfaces.Universal.Components.EmoteWheel)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Keybind = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Keybind)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local PlayerListStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.PlayerListStore)
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local SettingsStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SettingsStore)
local SuggestionPopup = require(ReplicatedStorage.Client.Interfaces.Game.Components.SuggestionPopup)
local TowerAbilityIcons = require(ReplicatedStorage.Shared.Modules.TowerAbilityIcons)

local TowerSelectionCursorController = require(ReplicatedStorage.Client.Controllers.Game.TowerSelectionCursorController)
local TowerStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.TowerStore)
local TowerUpgradeUtils = require(ReplicatedStorage.Shared.Modules.TowerUpgradeUtils)
local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useFFlag = require(ReplicatedStorage.Client.Interfaces.Hooks.useFFlag)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useLastInputType = require(ReplicatedStorage.Client.Interfaces.Hooks.useLastInputType)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useViewportSize = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewportSize)

local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef
local useState = React.useState

local Wheel = CommunicationConfig.Wheel
local ItemsPerPage = Wheel.ItemsPerPage
local LocalPlayer = Players.LocalPlayer
local StudioTestPlayerId = Wheel.StudioTestPlayerId

local udim = UDim2.fromScale(0.5, 0.5)

local n = Enum.KeyCode.N
local DPadLeft = Enum.KeyCode.DPadLeft

local function getAvatarThumbnailUserId(p: number) -- 2 equivalent calls inferred from this helper
	return if p > 0 then p else StudioTestPlayerId
end

local function getAvatarThumbnailUrl(p: number)
	p = getAvatarThumbnailUserId(p) -- inferred equivalent call
	return `rbxthumb://type=AvatarHeadShot&id={p}&w=420&h=420`
end

local function isPhoneViewport(vector2: Vector2) -- 1 equivalent call inferred from this helper
	return UserInputService.TouchEnabled and math.min(vector2.X, vector2.Y) <= 767
end

local function isGamepadInput(p): boolean -- 5 equivalent calls inferred from this helper
	return string.find(p.Name, "Gamepad", 1, true) ~= nil
end

local function shouldPlaceWheelAtMouse(p): boolean
	if not (UserInputService.MouseEnabled and UserInputService.KeyboardEnabled) then
		return false
	end

	return p ~= Enum.UserInputType.Touch and not isGamepadInput(p) -- inferred equivalent call
end

local function getCommunicationWheelPosition(p)
	local v

	if UserInputService.MouseEnabled and UserInputService.KeyboardEnabled and p ~= Enum.UserInputType.Touch then
		v = not isGamepadInput(p) -- inferred equivalent call
	else
		v = false
	end

	if not v then
		return udim
	end

	local v2 = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
	return UDim2.fromOffset(v2.X, v2.Y)
end

local function getCommunicationWheelNativeProps(p, state: UDim2)
	local communicationWheelNativeProps = { AnchorPoint = Vector2.new(0.5, 0.5), Position = state }

	if UserInputService.TouchEnabled then
		return communicationWheelNativeProps
	end

	local v

	if UserInputService.MouseEnabled and UserInputService.KeyboardEnabled and p ~= Enum.UserInputType.Touch then
		v = not isGamepadInput(p) -- inferred equivalent call
	else
		v = false
	end

	if v then
		communicationWheelNativeProps.Size = UDim2.fromScale(0.6, 0.6)
	end

	return communicationWheelNativeProps
end

local function getCommunicationWheelKeyCode(p) -- 1 equivalent call inferred from this helper
	local communicationWheel = p.Game and p.Game["Communication Wheel"] or n.Name
	return Enum.KeyCode[communicationWheel] or n
end

local function isSameTeam(p) -- 2 equivalent calls inferred from this helper
	local entity = PlayerReplicator.GetEntityFromPlayer(LocalPlayer)
	local entity2 = PlayerReplicator.GetEntityFromPlayer(p)

	return entity and entity2 and entity.Team == entity2.Team
end

local function getTargetPlayers()
	local targetPlayers = {}

	for _, v in Players:GetPlayers() do
		if v ~= LocalPlayer and isSameTeam(v) then -- inferred equivalent call
			table.insert(targetPlayers, v)
		end
	end

	table.sort(targetPlayers, function(a, b): boolean
		return a.DisplayName < b.DisplayName
	end)

	return targetPlayers
end

local function getTargetEntity(p) -- 1 equivalent call inferred from this helper
	return p and PlayerReplicator.GetEntityFromPlayer(p)
end

local function getTargetLoadout(state, p: string)
	local targetEntity = getTargetEntity(state) -- inferred equivalent call

	if not targetEntity then
		return {}
	end

	local loadoutField = Communication.getLoadoutField(GameState.GameMode == "PVP", p)
	local replicator = targetEntity.Replicator
	return replicator and replicator:Get(loadoutField) or targetEntity[loadoutField] or {}
end

local function getTowerPresentation(p: string)
	local asset = Asset("Troops", p, nil, GameState.GameMode)

	if not asset then
		return p, nil
	end

	local properties = asset.Properties
	local displayName = properties and properties.DisplayName
	local default = (properties and properties.SkinData or {}).Default
	local preview = asset.Preview or properties and properties.Preview
	local icon = default and default.Icon or preview and preview.Icon

	if typeof(displayName) == "string" and displayName ~= "" then
		p = displayName
	end

	return p, icon
end

local function getConsumablePresentation(p: string) -- 1 equivalent call inferred from this helper
	local asset = Asset("Consumables", p)

	if asset then
		return asset.Name, asset.Icon
	end

	return p, nil
end

local function getTowerReplicator(instance) -- 1 equivalent call inferred from this helper
	return TowerStore.getState()[instance]
end

local function getOwnerPlayerFromModel(instance) -- 2 equivalent calls inferred from this helper
	local owner = instance and instance:FindFirstChild("Owner")

	if owner and owner:IsA("NumberValue") then
		return Players:GetPlayerByUserId(owner.Value)
	end

	return nil
end

local function getTowerUpgradeCount(name: string?, goldenPerks: boolean?) -- 1 equivalent call inferred from this helper
	local v = name and Troops(name)

	local golden = v and (goldenPerks and v.Stats.Golden or v.Stats.Default)
	local upgrades = golden and golden.Upgrades

	if upgrades then
		return #upgrades
	end

	return 0
end

local function isMaxUpgradeTower(towerReplicator): boolean -- 1 equivalent call inferred from this helper
	local name = towerReplicator and towerReplicator:Get("Name")
	local upgrade = towerReplicator and towerReplicator:Get("Upgrade") or 0
	local goldenPerks = towerReplicator and towerReplicator:Get("GoldenPerks")
	return getTowerUpgradeCount(name, goldenPerks) <= upgrade -- inferred equivalent call
end

local function showMaxUpgradeNotification() -- 1 equivalent call inferred from this helper
	Notification.Create({
		Text = "This tower is already max level!",
		Color = Color3.fromRGB(255, 0, 0)
	})
end

local function showCommunicationErrorNotification(disabledReason: string) -- 4 equivalent calls inferred from this helper
	Notification.Create({
		Text = disabledReason,
		Color = Color3.fromRGB(255, 0, 0),
		Sound = "Error"
	})
end

local function showConsumablesDisabledNotification()
	showCommunicationErrorNotification("Consumables are disabled.") -- inferred equivalent call
end

local function startTowerSelection(kind: string)
	CommunicationController.close()

	TowerSelectionCursorController.start({
		ownedTowersOnly = false,
		selectActionText = "Select",
		filter = function(instance)
			local ownerPlayerFromModel = getOwnerPlayerFromModel(instance) -- inferred equivalent call
			return ownerPlayerFromModel ~= nil
				and ownerPlayerFromModel ~= LocalPlayer
				and isSameTeam(ownerPlayerFromModel) -- inferred equivalent call
		end
	}):andThen(function(instance)
		local towerReplicator = getTowerReplicator(instance) -- inferred equivalent call
		local ownerPlayerFromModel = getOwnerPlayerFromModel(instance) -- inferred equivalent call

		if not (towerReplicator and ownerPlayerFromModel) then
			return
		end

		if kind == Communication.Type.UpgradeTower and isMaxUpgradeTower(towerReplicator) then -- inferred equivalent call
			showMaxUpgradeNotification() -- inferred equivalent call
			return
		end

		CommunicationController.requestSuggestion({
			type = kind,
			targetUserId = ownerPlayerFromModel.UserId,
			towerUID = towerReplicator:Get("UID")
		})
	end):catch(function() end)
end

local function getAbilityItems(p, items)
	if not p then
		return {}
	end

	local userId = p.UserId
	local nameSet = {}
	local result = {}

	for k, item in items do
		if item:Get("OwnerId") ~= userId then
			continue
		end

		local troops = Troops((item:Get("Name")))

		if not troops then
			continue
		end

		local goldenPerks = item:Get("GoldenPerks")
		local stat = troops.Stats[goldenPerks and "Golden" or "Default"]
		local abilities = stat and stat.Defaults and stat.Defaults.Abilities

		if not abilities then
			continue
		end

		local disabledAbilities = item:Get("DisabledAbilities") or {}
		local upgrade = item:Get("Upgrade") or 0
		local path = item:Get("Path") or 0

		for _, ability in abilities do
			if
				nameSet[ability.Name]
				or disabledAbilities[ability.Name]
				or upgrade < (ability.Level or 0)
				or ability.ExcludeModes and table.find(ability.ExcludeModes, GameState.GameMode)
			then
				continue
			end

			if not TowerUpgradeUtils.matchesPath(ability, path) then
				continue
			end

			nameSet[ability.Name] = true
			table.insert(result, {
				name = ability.Name,
				displayName = ability.DisplayName or ability.Name,
				icon = TowerAbilityIcons.getIcon(troops, k and k.Name, ability),
				abilityName = ability.Name,
				towerUID = item:Get("UID"),
				kind = "ability"
			})
		end
	end

	table.sort(result, function(a, b): boolean
		return a.name < b.name
	end)

	return result
end

local function areAbilityItemsEqual(current, enabledAbilityItems): boolean
	if current == enabledAbilityItems then
		return true
	end

	if #current ~= #enabledAbilityItems then
		return false
	end

	for k, item in current do
		local item2 = enabledAbilityItems[k]

		if
			not item2
			or item.name ~= item2.name
			or item.displayName ~= item2.displayName
			or item.icon ~= item2.icon
			or item.abilityName ~= item2.abilityName
			or item.towerUID ~= item2.towerUID
			or item.kind ~= item2.kind
		then
			return false
		end
	end

	return true
end

local function getEnabledAbilityItems(p, flag: boolean, p2) -- 2 equivalent calls inferred from this helper
	if flag then
		return getAbilityItems(p, p2 or TowerStore.getState())
	end

	return {}
end

local function useAbilityItems(state, flag: boolean, items)
	local userId = state and state.UserId
	local v = useRef(nil)
	local state2, setState = useState(function()
		local enabledAbilityItems = getEnabledAbilityItems(state, flag, items) -- inferred equivalent call
		v.current = enabledAbilityItems
		return enabledAbilityItems
	end)

	useEffect(function()
		local function update()
			local enabledAbilityItems = getEnabledAbilityItems(state, flag, TowerStore.getState()) -- inferred equivalent call

			if areAbilityItemsEqual(v.current or {}, enabledAbilityItems) then
				return
			end

			v.current = enabledAbilityItems
			setState(enabledAbilityItems)
		end

		update()

		if not flag or userId == nil then
			return nil
		end

		local connections = { TowerStore.TowerAdded:Connect(update), TowerStore.TowerRemoved:Connect(update) }

		for _, item in items do
			if item:Get("OwnerId") ~= userId then
				continue
			end

			table.insert(connections, item:GetStateChangedSignal("Upgrade"):Connect(update))
			table.insert(connections, item:GetStateChangedSignal("Path"):Connect(update))
			table.insert(connections, item:GetStateChangedSignal("DisabledAbilities"):Connect(update))

			table.insert(connections, item:GetStateChangedSignal("OwnerId"):Connect(update))
		end

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { userId, flag, items })

	return state2
end

local function getPaged(items, state)
	local v = {}
	local v2 = {}

	for _, item in items do
		table.insert(v, item)

		if not (ItemsPerPage <= #v) then
			continue
		end

		table.insert(v2, v)
		v = {}
	end

	if #v > 0 then
		table.insert(v2, v)
	end

	return v2[state] or {}, (math.max(#v2, 1))
end

local function getCooldownLabel(cooldowns, p: string, state: number) -- 1 equivalent call inferred from this helper
	local v = cooldowns[p]

	if v and not (v <= state) then
		return `{math.ceil(v - state)}s`
	end

	return nil
end

local function getSuggestionNameColor(suggestion) -- 1 equivalent call inferred from this helper
	local playerByUserId = Players:GetPlayerByUserId(suggestion.sourceUserId)
	local name = playerByUserId and playerByUserId.Name or suggestion.sourceName
	return ChatColorUtil.getNameColor(name)
end

local function getOrderedSuggestionPopups(suggestions)
	table.sort(suggestions, function(a, b): boolean
		if a.createdAt == b.createdAt then
			return a.id < b.id
		end

		return a.createdAt < b.createdAt
	end)

	local orderedSuggestionPopups = {}

	for k, item in suggestions do
		orderedSuggestionPopups[k] = { suggestion = item, layoutOrder = k, zIndex = k }
	end

	return orderedSuggestionPopups
end

local function SuggestionNotification(props)
	local suggestion = props.suggestion
	local data = suggestion.data or {}
	local detail = Communication.getTypeLabel(suggestion.type)
	local v

	if data.towerName then
		v = getTowerPresentation(data.towerName)
	end

	if suggestion.type == Communication.Type.PlaceTower then
		detail = `Place {v or data.towerName or "a tower"}`
	elseif suggestion.type == Communication.Type.SellTower then
		detail = `Sell {v or data.towerName or "this tower"}`
	elseif suggestion.type == Communication.Type.UpgradeTower then
		detail = `Upgrade {v or data.towerName or "this tower"}`
	elseif suggestion.type == Communication.Type.UseAbility then
		detail = `Use {data.abilityName or "an ability"}`
	elseif suggestion.type == Communication.Type.UseConsumable then
		detail = `Use {data.consumableName or "a consumable"}`
	end

	return createElement(SuggestionPopup, {
		createdAt = suggestion.createdAt,
		currentTime = props.currentTime,
		detail = detail,
		exiting = props.exiting,
		icon = Communication.getTypeIcon(suggestion.type),
		layoutOrder = props.layoutOrder,
		lifetime = math.max(suggestion.expiresAt - suggestion.createdAt, 0),
		nameColor = getSuggestionNameColor(suggestion), -- inferred equivalent call
		showView = Communication.isMarkerType(suggestion.type),
		slideDirection = props.slideDirection,
		sourceName = suggestion.sourceName,
		zIndex = props.zIndex,
		onView = function()
			if Communication.isMarkerType(suggestion.type) then
				CommunicationController.focusSuggestion(suggestion)
			end
		end,
		onDismiss = function()
			CommunicationController.dismiss(suggestion.id)
		end,
		onExited = props.onExited
	})
end

return function()
	if workspace.Type.Value ~= "Game" then
		return nil
	end

	local v = ReactCharm.useSignalState(CommunicationStore.getState)
	local v2 = useCharmSelector(PlayerListStore.getState, function(p)
		return p.players
	end)

	local v3 = ReactCharm.useSignalState(TowerStore.getState)
	local v4 = useCharmSelector(SettingsStore.getState, function(p)
		return getCommunicationWheelKeyCode(p) -- inferred equivalent call
	end, {})
	local v5 = useLastInputType()
	local v6 = useViewportSize()
	local v7, v8 = React.useBinding(false)
	local v9 = useGameStateValue("ConsumablesDisabled", false)
	local v10 = useFFlag("consumables.disabled", false, { enabled = v7 })

	local v11 = v9 == true or v10 == true
	local v12 = useGameStateValue("Intermission", false)

	local state, setState = useState("root")
	local state2, setState2 = useState(nil)
	local state3, setState3 = useState(nil)
	local state4, setState4 = useState(1)
	local state5, setState5 = useState(workspace:GetServerTimeNow())
	local state6, setState6 = useState({})
	local state7, setState7 = useState(udim)
	local v13 = useAbilityItems(state3, state == "abilities", v3)

	useEffect(function()
		local connection = ViewController:getEmitter("ShowCommunicationWheel"):On("Show", function()
			TowerSelectionCursorController.stop()
			setState("root")
			setState2(nil)
			setState3(nil)
			setState4(1)
			CommunicationController.open()
		end)

		return function()
			connection:Disconnect()
		end
	end, {})

	useEffect(function()
		local heartbeatConnection = RunService.Heartbeat:Connect(function()
			setState5(workspace:GetServerTimeNow())
		end)

		return function()
			heartbeatConnection:Disconnect()
		end
	end, {})

	useEffect(function()
		if v.open then
			TowerSelectionCursorController.stop()
			setState("root")
			setState2(nil)
			setState3(nil)
			setState4(1)

			if v.openAtMouse then
				setState7(getCommunicationWheelPosition(v5))
			else
				setState7(udim)
			end
		end

		v8(v.open)
	end, { v.open, v.openAtMouse })

	useEffect(function()
		if v.open and v12 == true then
			CommunicationController.close()
		end
	end, { v.open, v12 })

	local v14 = useMemo(function()
		return getTargetPlayers()
	end, { v.open, v2 })

	local v15 = useMemo(function()
		local result = {}

		for _, v15 in v14 do
			local userId = v15.UserId
			local userId2 = v15.UserId
			userId2 = getAvatarThumbnailUserId(userId2) -- inferred equivalent call
			result[userId] = `rbxthumb://type=AvatarHeadShot&id={userId2}&w=420&h=420`
		end

		return result
	end, { v14 })

	local paged, maxPages = getPaged(useMemo(function()
		if state == "root" then
			local result = {}

			for _, v16 in ipairs(Communication.TypeOrder) do
				local v17 = Communication.getTypeLabel(v16)

				local cooldownLabel = getCooldownLabel(v.cooldowns, v16, state5) -- inferred equivalent call
				local disabledReason

				if cooldownLabel then
					disabledReason = `{v17} is on cooldown. Try again in {cooldownLabel}.`
				else
					disabledReason = v16 == Communication.Type.UseConsumable and v11 and "Consumables are disabled."
						or nil
				end

				local v18 = {
					name = v17,
					displayName = 0,
					icon = 0,
					type = 0,
					disabled = 0,
					disabledReason = 0,
					kind = "root"
				}

				v17 = cooldownLabel and `{v17}\n{cooldownLabel}` or v17
				v18.displayName = v17
				v18.icon = Communication.getTypeIcon(v16)
				v18.type = v16
				v18.disabled = cooldownLabel ~= nil or disabledReason ~= nil
				v18.disabledReason = disabledReason
				table.insert(result, v18)
			end

			return result
		else
			local result = {
				{ name = "Back", displayName = "Back", icon = "8437655886", kind = "back" }
			}

			if state == "players" then
				for _, player in v14 do
					table.insert(result, {
						name = player.DisplayName,
						displayName = player.DisplayName,
						icon = v15[player.UserId],
						kind = "player",
						player = player
					})
				end
			elseif state == "towers" then
				for _, v16 in getTargetLoadout(state3, "Towers") do
					local towerPresentation, icon = getTowerPresentation(v16)
					table.insert(result, {
						name = v16,
						displayName = towerPresentation,
						icon = icon,
						kind = "tower",
						towerName = v16
					})
				end
			elseif state == "abilities" then
				for _, v16 in v13 do
					table.insert(result, v16)
				end
			elseif state == "consumables" then
				for _, v16 in getTargetLoadout(state3, "Consumables") do
					local consumablePresentation, icon = getConsumablePresentation(v16) -- inferred equivalent call
					table.insert(result, {
						name = v16,
						displayName = consumablePresentation,
						icon = icon,
						kind = "consumable",
						consumableName = v16
					})
				end
			end

			if #result == 1 then
				table.insert(result, {
					name = "None",
					displayName = "None",
					disabled = true,
					kind = "empty"
				})
			end

			return result
		end
	end, {
		state,
		state2,
		state3,
		v14,
		v15,
		v13,
		v.cooldowns,
		v11,
		state5
	}), state4)

	if isGamepadInput(v5) then -- inferred equivalent call
		v4 = DPadLeft
	end

	local v16 = UserInputService.TouchEnabled and 0.4 or 0.56

	local scale = useScale(1.5)
	local phoneViewport = isPhoneViewport(v6) -- inferred equivalent call
	local v17 = useMemo(function()
		local userIdSet = {}

		for _, v17 in v2 do
			if v17.Blocked then
				userIdSet[v17.UserId] = true
			end
		end

		local suggestions = {}

		for k, suggestion in v.suggestions do
			if
				suggestion.targetUserId ~= LocalPlayer.UserId
				or suggestion.sourceUserId == LocalPlayer.UserId
				or (v.dismissed[k] or userIdSet[suggestion.sourceUserId])
			then
				continue
			end

			table.insert(suggestions, suggestion)
		end

		return getOrderedSuggestionPopups(suggestions)
	end, { v.suggestions, v.dismissed, v2 })

	useEffect(function()
		setState6(function(items)
			local idSet = {}
			local suggestionTowerPingKeySet = {}
			local result = {}

			for _, v18 in v17 do
				local suggestion = v18.suggestion
				idSet[suggestion.id] = true

				local suggestionTowerPingKey = Communication.getSuggestionTowerPingKey(suggestion)

				if suggestionTowerPingKey then
					suggestionTowerPingKeySet[suggestionTowerPingKey] = true
				end

				table.insert(result, {
					suggestion = suggestion,
					layoutOrder = v18.layoutOrder,
					zIndex = v18.zIndex,
					exiting = false
				})
			end

			for _, item in items do
				local suggestion = item.suggestion

				if idSet[suggestion.id] then
					continue
				end

				local suggestionTowerPingKey = Communication.getSuggestionTowerPingKey(suggestion)

				if not (suggestionTowerPingKey and suggestionTowerPingKeySet[suggestionTowerPingKey]) then
					table.insert(result, {
						suggestion = suggestion,
						layoutOrder = item.layoutOrder,
						zIndex = item.zIndex,
						exiting = true
					})
				end
			end

			table.sort(result, function(a, b): boolean
				if a.layoutOrder == b.layoutOrder then
					return a.suggestion.id < b.suggestion.id
				end

				return a.layoutOrder < b.layoutOrder
			end)

			return result
		end)
	end, { v17 })
	local slideDirection = phoneViewport and -1 or 1
	local children = {}

	for _, v18 in state6 do
		local suggestion = v18.suggestion
		children[suggestion.id] = createElement(SuggestionNotification, {
			currentTime = state5,
			exiting = v18.exiting,
			layoutOrder = v18.layoutOrder,
			slideDirection = slideDirection,
			suggestion = suggestion,
			zIndex = v18.zIndex,
			onExited = function()
				setState6(function(items)
					local result = {}

					for _, item in items do
						if item.suggestion.id ~= suggestion.id or not item.exiting then
							table.insert(result, item)
						end
					end

					return result
				end)
			end
		})
	end

	local fragment = React.Fragment
	local v18 = {
		wheel = createElement(EmoteWheel, {
			Visible = v7,
			native = getCommunicationWheelNativeProps(v5, state7),
			page = state4,
			maxPages = maxPages,
			items = paged,
			showEmptySlots = false,
			onClose = useCallback(function()
				if state == "root" then
					CommunicationController.close()
					return
				end

				setState("root")
				setState2(nil)
				setState3(nil)
				setState4(1)
			end, { state }),
			updatePage = useCallback(function(p)
				setState4(p)
			end, {}),
			useItem = useCallback(function(_, data)
				if not data then
					return
				end

				if data.disabled then
					if data.disabledReason then
						showCommunicationErrorNotification(data.disabledReason) -- inferred equivalent call
					end
				elseif data.kind == "back" then
					setState("root")
					setState2(nil)
					setState3(nil)
					setState4(1)
				elseif data.kind == "root" then
					setState2(data.type)
					setState4(1)

					if data.type == Communication.Type.SellTower or data.type == Communication.Type.UpgradeTower then
						startTowerSelection(data.type)
					else
						setState("players")
					end
				elseif data.kind == "player" then
					if state2 == Communication.Type.UseConsumable and v11 then
						showCommunicationErrorNotification("Consumables are disabled.") -- inferred equivalent call
						return
					end

					setState3(data.player)
					setState4(1)

					if state2 == Communication.Type.PlaceTower then
						setState("towers")
					elseif state2 == Communication.Type.UseAbility then
						setState("abilities")
					elseif state2 == Communication.Type.UseConsumable then
						setState("consumables")
					end
				elseif data.kind == "tower" and state3 then
					CommunicationController.close()
					CommunicationPlacementController.start(state3.UserId, data.towerName)
				elseif data.kind == "ability" and state3 then
					CommunicationController.requestSuggestion({
						type = Communication.Type.UseAbility,
						targetUserId = state3.UserId,
						abilityName = data.abilityName,
						towerUID = data.towerUID
					})
				elseif data.kind == "consumable" and state3 then
					if v11 then
						showCommunicationErrorNotification("Consumables are disabled.") -- inferred equivalent call
					else
						CommunicationController.requestSuggestion({
							type = Communication.Type.UseConsumable,
							targetUserId = state3.UserId,
							consumableName = data.consumableName
						})
					end
				end
			end, { state2, state3, v11 })
		}),
		closeHint = 0,
		notifications = 0
	}
	local closeHint

	if v.open and v5 ~= Enum.UserInputType.Touch then
		closeHint = createElement(Keybind, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			ActionText = "to close",
			ForceConsole = isGamepadInput(v5), -- inferred equivalent call
			Key = v4,
			Position = state7,
			ScaleMultiplier = 0.42
		})
	end

	v18.closeHint = closeHint
	local anchorPoint

	if phoneViewport then
		anchorPoint = Vector2.new(0, 0.5)
	else
		anchorPoint = Vector2.new(1, 0.5)
	end

	local position

	if phoneViewport then
		position = UDim2.new(0, 24, v16, 0)
	else
		position = UDim2.new(1, -24, v16, 0)
	end

	local v19 = {
		AnchorPoint = anchorPoint,
		BackgroundTransparency = 1,
		Position = position,
		Size = UDim2.fromOffset(370, 360)
	}
	local children2 = {
		scale = createElement("UIScale", { Scale = scale }),
		list = 0,
		items = 0
	}

	local v20 = {
		Padding = UDim.new(0, 24),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = 0,
		VerticalAlignment = 0
	}
	local horizontalAlignment

	if phoneViewport then
		horizontalAlignment = Enum.HorizontalAlignment.Left
	else
		horizontalAlignment = Enum.HorizontalAlignment.Right
	end

	v20.HorizontalAlignment = horizontalAlignment

	v20.VerticalAlignment = Enum.VerticalAlignment.Bottom
	children2.list = createElement("UIListLayout", v20)

	children2.items = createElement(React.Fragment, {}, children)
	v18.notifications = createElement("Frame", v19, children2)
	return createElement(fragment, {}, v18)
end