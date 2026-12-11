local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)

local CommunicationAvailability = require(ReplicatedStorage.Client.Modules.CommunicationAvailability)

local CommunicationController = require(ReplicatedStorage.Client.Controllers.Game.CommunicationController)

local ConsumableController = require(ReplicatedStorage.Client.Controllers.Shared.ConsumableController)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local EnemySpawnMenu = require(ReplicatedStorage.Client.Interfaces.Game.Components.PVP.EnemySpawnMenu)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local HotbarButton = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Hotbar.HotbarButton)

local HotbarDisplay = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Hotbar.HotbarDisplay)
local HotbarStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.HotbarStore)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local Network = require(ReplicatedStorage.Shared.UI.Network)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local TimescaleButton = require(ReplicatedStorage.Client.Interfaces.Game.Components.TimescaleButton)
local TowerAvailability = require(ReplicatedStorage.Shared.Modules.TowerAvailability)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)

local useConsumableCooldown = require(ReplicatedStorage.Client.Interfaces.Hooks.useConsumableCooldown)
local useEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useEvent)
local useFFlag = require(ReplicatedStorage.Client.Interfaces.Hooks.useFFlag)
local useGameRule = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameRule)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useIsTutorialMatch = require(ReplicatedStorage.Client.Interfaces.Hooks.useIsTutorialMatch)
local useKeyBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useKeyBinding)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)

local usePlayerReplicatorValue = require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayerReplicatorValue)
local usePooledEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.usePooledEvent)
local usePropertyValue = require(ReplicatedStorage.Client.Interfaces.Hooks.usePropertyValue)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)
local useReplicatorBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatorBinding)
local useSkill = require(ReplicatedStorage.Client.Interfaces.Hooks.useSkill)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local useTagReplicators = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicators)
local useTrigger = require(ReplicatedStorage.Client.Interfaces.Hooks.useTrigger)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)
local useView = require(ReplicatedStorage.Client.Interfaces.Hooks.useView)

local withTimescaleButtonLogic = require(ReplicatedStorage.Client.Interfaces.Game.ViewHelpers.withTimescaleButtonLogic)

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local PVPConstants = require(ReplicatedStorage.Shared.Modules.PVPConstants)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
require(ReplicatedStorage.Shared.Modules.SkillsUtil)
local TowerSignals = require(ReplicatedStorage.Shared.Modules.TowerSignals)

local createElement = React.createElement
local Event = React.Event
local useRef = React.useRef
local useEffect = React.useEffect
local useState = React.useState
local useBinding = React.useBinding
local memo = React.memo
local useMemo = React.useMemo
local LocalPlayer = Players.LocalPlayer

local v = withTimescaleButtonLogic(TimescaleButton)

local v2 = {
	Cooldown = true,
	Damage = true,
	Income = true,
	Limit = true,
	Range = true,
	SpawnTime = true
}

local channel = Network.Channel("Hotbar")

local colors = {
	[Enum2.SkinRarity.Common] = Color3.fromRGB(162, 162, 162),
	[Enum2.SkinRarity.Uncommon] = Color3.fromRGB(85, 255, 127),
	[Enum2.SkinRarity.Rare] = Color3.fromRGB(0, 170, 255),
	[Enum2.SkinRarity.Legendary] = Color3.fromRGB(170, 85, 255),
	[Enum2.SkinRarity.Golden] = Color3.fromRGB(255, 223, 0),
	[Enum2.SkinRarity.Exclusive] = Color3.fromRGB(255, 0, 0),
	[Enum2.SkinRarity.Event] = Color3.fromRGB(255, 0, 0),
	[Enum2.SkinRarity.Ultimate] = Color3.fromRGB(255, 67, 174)
}

local function ConsumableSlot(props)
	local consumableName = props.ConsumableName
	local v3 = props.Stock
	local v4 = true
	local v5 = GameState.GameMode ~= "PVP"
	local ref = useRef(nil)
	local v6 = useConsumableCooldown(consumableName)

	local v7 = {
		LayoutOrder = props.LayoutOrder,
		Ref = ref,
		Icon = "",
		IconSize = UDim2.fromScale(0.9, 0.9),
		Name = consumableName,
		Description = "Consumable",
		Stats = {},
		MaxCooldown = v6.maxCooldown,
		Cooldown = v6.cooldown,
		Queued = v6.queued,
		Enabled = props.Enabled,
		Selected = props.SelectedOtherHotbar:map(function(p): boolean
			return p == consumableName
		end),
		Level = props.Level,
		Stock = 0,
		Binding = 0,
		OnActivate = 0
	}
	local stock

	if v5 then
		stock = v3
	end

	v7.Stock = stock

	v7.Binding = `Tower {props.LayoutOrder}`
	function v7.OnActivate()
		local replicator = GameState.Replicator

		if not replicator:Get("GameStarted") or replicator:Get("GameOver") then
			Notification.Create({
				Text = "You can only use consumables during a game!",
				Color = Color3.fromRGB(255, 0, 0)
			})

			return
		end

		if not replicator:Get("TowerInteraction") then
			Notification.Create({
				Text = "You can't use consumables right now!",
				Color = Color3.fromRGB(255, 0, 0)
			})

			return
		end

		if not props.IsConsumablesHotbar then
			return
		end

		local NewPlacementController = require(ReplicatedStorage.Client.Controllers.Game.NewPlacementController)
		NewPlacementController:Stop()

		if v5 and v3 < 1 or not v4 then
			ConsumableController.Unequip()
			return
		end

		if not consumableName then
			return props.SetSelectedOtherHotbar(0)
		end

		props.SetSelectedOtherHotbar(consumableName)
		ConsumableController.Equip(consumableName)
		props.SetSelectedOtherHotbar(nil)
	end

	local v8 = consumableName and Asset("Consumables", consumableName)

	if v8 then
		local price = v8.Cost
		local costCalculation = v8.CostCalculation
		local maxUses = v8.MaxUses
		local v9 = props.ConsumableUses[consumableName] or 0

		v7.Stats = nil
		v7.TooltipContent = { `Description: {v8.Description}` }

		if price and costCalculation then
			price = costCalculation(v9, price)
		end

		if price and props.Inflation then
			price = math.floor(price * 1.5)
		end

		v7.Icon = `rbxassetid://{v8.Icon}`
		v7.Price = price

		if v8.MaxUses then
			v7.Stock = math.clamp(maxUses - v9, 0, (math.min(maxUses, v3)))
			v7.Amount = maxUses

			if props.InfiniteConsumables then
				v3 = 1e999

				v7.Cooldown = props.Empty
				v7.Queued = props.Empty:map(function(): boolean
					return false
				end)

				v7.Stock = nil
				v7.Amount = nil

				v4 = true
			else
				v4 = v7.Stock > 0
			end
		end
	end

	return createElement(HotbarButton, v7)
end

local function Hotbar(props)
	local v3 = useCharmBinding(UpgradesStore.getState, function(p)
		return if p.showBoundaries then p.tower else nil
	end)

	local v4 = useCharmSelector(UpgradesStore.getState, function(p)
		return p.enabled
	end, {})

	local v5 = useSound("Click")
	local v6 = useSound("CashBlip", true)
	local visible = props.Visible ~= false

	local v7, v8 = useTrigger()

	local v9, v10 = useBinding(384)
	local v11, v12 = useBinding(384)

	local v13, v14 = useTween(v9:getValue(), TweenInfo.new(0.2, Enum.EasingStyle.Sine), true, true)

	local mapped = useView(true):map(function(p: string): boolean
		return p == "Hotbar" or p == "Upgrades" or p == "Music" or p == "" or p == nil
	end)

	local _, v15 = useSkill(Enum2.SkillTreeNode.Reenforcements)
	local v16 = useGameRule("SkillsEnabled", true)
	local reenforcements = useGameRule("Skills", {}).Reenforcements == true

	local v17 = useCache("Inventory.Consumables", {})
	local v18 = useCache("Inventory.Troops", {
		Scout = { Skin = "Default", Equipped = true, GoldenPerks = false }
	})

	local state = ReplicatedStorage:FindFirstChild("State")

	local v19 = usePropertyValue(state and state:FindFirstChild("PriceScale"), "Value")
	local level = useCache("Values.Level", 0)
	local state2, setState = React.useState("troops")
	local selectedOtherHotbar, setSelectedOtherHotbar = React.useBinding(0)
	local limitation = useGameStateValue("GlobalModifiersEnabled", {}).Limitation == true
	local inflation = useGameStateValue("GlobalModifiersEnabled", {}).Inflation == true
	local theStar = useGameStateValue("GlobalModifiersEnabled", {})["The Star"] == true

	local v20 = useGameStateValue("TowerLimit")
	local v21 = useGameStateValue("EcoStart") or 1e999
	local v22 = useGameStateValue("EcoTime") or 30
	local v23, v24 = useBinding(workspace:GetServerTimeNow())
	local v25 = useRef(0)
	local v26 = not useGameStateValue("ConsumablesDisabled")
	local state3, setState2 = useState(false)
	local entity = PlayerReplicator.GetEntityFromPlayer(LocalPlayer)
	local consumableUses = useReplicatedState(entity and entity.Replicator, "Consumables") or {}
	local v27 = useReplicatedState(entity and entity.Replicator, "TowerCount")
	local v28 = useReplicatorBinding(entity and entity.Replicator, "Cash", 0)
	local v29 = useReplicatedState(entity and entity.Replicator, "Econ") or 0

	useReplicatedState(entity and entity.Replicator, "CanPlaceTowers")
	local v30 = useGameStateValue("GameMode")
	local v31 = useGameStateValue("PlayerCount", #Players:GetPlayers())
	local v32 = useGameStateValue("PlayerCountPerTeam", {})
	local v37 = useGameStateValue("Intermission", false)
	local v38 = useFFlag("communication.enabled", false)
	local v39 = useGameStateValue("Ranked")
	local v40 = useGameStateValue("Difficulty")
	local v41 = useGameStateValue("TutorialReadyPrompt")
	local v42 = useGameStateValue("AllowedSlot")

	local v43 = not useGameStateValue("SandboxBlacklist", {})[tostring(LocalPlayer.UserId)]

	if limitation then
		v20 = math.floor(v20 * 0.5)
	end

	if theStar then
		v20 += 5
	end

	useEffect(function()
		SandboxStore.setDisabledModifier("SandboxAdmins", not v43)
	end, { v43 })
	local v44 = v30 == "PVP"
	local v45 = useIsTutorialMatch()
	local v46 = typeof(v42) == "number"
	local v47 = workspace.Type.Value == "Lobby"
	local v48 = v30 == "Sandbox"
	local touchEnabled = UserInputService.TouchEnabled
	local canUseFromState = CommunicationAvailability.canUseFromState(
		v30,
		v31,
		v32,
		entity and entity.Team,
		v37,
		v38,
		v45
	)
	local visible2 = canUseFromState and not touchEnabled
	local v50 = -24 - (v26 and 68 or 0) - (visible2 and 68 or 0)

	local v51 = usePlayerReplicatorValue(LocalPlayer, v44 and "EquippedPVPConsumables" or "EquippedConsumables", {
		"Nuke"
	})

	local v52 = usePlayerReplicatorValue(LocalPlayer, v44 and "EquippedPVPTowers" or "EquippedTowers", { "Scout" })

	local v53 = useFFlag(TowerAvailability.FLAG_KEY, {})
	local v54 = useMemo(function()
		local result = {}

		for k, v55 in v52 do
			if TowerAvailability.isWhitelisted(v55, v53) then
				result[k] = v55
			end
		end

		return result
	end, { v52, v53 })
	local v55 = usePlayerReplicatorValue(LocalPlayer, "Overriden", nil)

	local v56, v57 = useSpring(1, 1, 40, true)

	useEffect(function()
		v57(v44 and state2 == "zombies" and 9 or 1)
	end, { v44, state2 })

	local v58, v59 = useSpring(v28:getValue(), 1, 40, true)
	local v60, v61 = useSpring(v29, 1, 40, true)
	local v62, v63 = useBinding(0)
	local mapped2 = v58:map(function(p)
		local v64 = math.round(p)

		local value = v62:getValue()

		if v64 ~= value then
			local v65 = math.clamp(math.abs(v64 - value) / 100, 1, 3)
			v6({ v65 - 0.1, v65 + 0.1 })
			v63(v64)
		end

		return Comma(v64)
	end)

	local v64 = useGameRule("InfiniteCash", false)
	local v65 = useGameRule("InfiniteTowers", false)
	local infiniteConsumables = useGameRule("InfiniteConsumables", false)
	local v67 = useGameRule("GoldenPerks", true)
	local empty = React.useBinding(0)

	useReactBindings(function(p, p2)
		if state2 == "troops" then
			v14(p)
		elseif state2 == "consumables" then
			v14(p2)
		end
	end, { v9, v11 }, { state2 })

	useReactBindings(function(p)
		v59(p)
	end, { v28 }, {})

	useEffect(function()
		v61(v29)
	end, { v29 })

	usePooledEvent(RunService.Heartbeat, function()
		local now = os.clock()

		if now - v25.current < 0.1 then
			return
		end

		v25.current = now
		v24(workspace:GetServerTimeNow())
	end)

	local v69 = React.useCallback(function()
		if v45 or v47 or not v26 then
			return
		end

		v5()
		setState(state2 == "troops" and "consumables" or "troops")
		HotbarStore.setConsumablesEnabled(state2 == "troops")
	end)

	local v70 = React.useCallback(function()
		if v48 and v43 then
			v5()
			SandboxStore.toggle()
		end
	end)

	local v71 = React.useCallback(function()
		if not v44 then
			return
		end

		v5()
		setState(state2 == "zombies" and "troops" or "zombies")
		HotbarStore.setConsumablesEnabled(state2 == "troops")
	end)

	local v72 = React.useCallback(function()
		if not canUseFromState then
			return
		end

		v5()
		CommunicationController.toggle(true)
	end)

	local v73 = React.useCallback(function()
		if not canUseFromState then
			return
		end

		v5()
		CommunicationController.toggle()
	end)

	useEffect(function()
		if canUseFromState then
			return
		end

		CommunicationController.close()
	end, { canUseFromState })

	local _, v74, v75 = useKeyBinding("Switch Hotbar", v69, nil, true, nil, Enum.KeyCode.ButtonL2)
	local _, v76, v77 = useKeyBinding("Communication Wheel", v72, nil, true, nil, Enum.KeyCode.DPadLeft)

	local _, v78, v79 = useKeyBinding("Toggle Admin Panel", v70, nil, true, nil, Enum.KeyCode.ButtonR2)

	local _, v80, v81 = useKeyBinding("Toggle Enemy Spawner", v71, nil, true)

	useEffect(function()
		if v4 then
			setState("troops")
			HotbarStore.setConsumablesEnabled(true)
		end
	end, { v4 })

	useEffect(function()
		local lastInputTypeChangedConnection = UserInputService.LastInputTypeChanged:Connect(function(p)
			local v82 = UserInputService.GamepadEnabled and p == Enum.UserInputType.Gamepad1

			if p == Enum.UserInputType.Gamepad1 and state3 ~= true or p ~= Enum.UserInputType.Gamepad1 and state3 then
				setState2(v82)
			end
		end)

		return function()
			lastInputTypeChangedConnection:Disconnect()
			lastInputTypeChangedConnection = nil
		end
	end, {})

	useEffect(function()
		if not v26 and state2 == "consumables" then
			setState("troops")
			HotbarStore.setConsumablesEnabled(false)
		end
	end, { v26 })

	useEffect(function()
		if not v47 then
			return
		end

		HotbarStore.setConsumablesEnabled(false)

		if visible then
			setState("troops")
		else
			setState("")
		end
	end, { visible })

	if v16 and reenforcements then
		v20 += v15
	end

	local children = {}

	if not (v47 or v45) then
		for i = 1, 4 do
			local consumableName = v51[i]
			local v83 = tostring(i)
			children[v83] = createElement(ConsumableSlot, {
				LayoutOrder = i,
				Enabled = state2 == "consumables" and v26,
				IsConsumablesHotbar = state2 == "consumables",
				ConsumableName = consumableName,
				Stock = v17[consumableName] or 0,
				SelectedOtherHotbar = selectedOtherHotbar,
				SetSelectedOtherHotbar = setSelectedOtherHotbar,
				Level = level,
				ConsumableUses = consumableUses,
				Inflation = inflation,
				InfiniteConsumables = infiniteConsumables,
				Empty = empty
			})
		end
	end

	local scale = useMediaQuery("large") and 1 or 0.7

	local v83 = useMemo(function()
		local maxValue = 0

		for k in pairs(v54) do
			local v84 = tonumber(k)

			if v84 then
				maxValue = math.max(maxValue, v84)
			end
		end

		return maxValue
	end, { v54 })

	local v84 = math.max(not v44 and 5 or PVPConstants.getLoadoutSize(v40), v83)
	local v85 = useMemo(function()
		local children2 = {}

		for i = 1, v84 do
			local v86 = v54[i]

			local v87 = {
				LayoutOrder = i,
				Icon = "",
				Enabled = state2 == "troops",
				Disabled = v46 and v42 ~= i,
				Binding = `Tower {i}`,
				OnActivate = function() end,
				IsTower = true,
				Rarity = "common",
				Level = level
			}
			local v88

			if i == 5 and not v86 and v55 ~= true then
				v87.LevelLock = 10
				v88 = level < 10
			else
				v88 = false
			end

			if not v88 and v86 then
				local v89 = v18[v86] or { Skin = "Default", GoldenPerks = false }

				local asset = Asset("Troops", v86, nil, v30)
				local asset2 = Asset("Troops", v86, v89.Skin)

				if asset and asset2 then
					local v92

					if v67 then
						v92 = v89.GoldenPerks
					else
						v92 = false
					end

					local defaults = (v92 and asset.Stats.Golden and asset.Stats.Golden or asset.Stats.Default).Defaults

					local v93 = (asset.Properties.SkinData or {})[v89.Skin]

					if defaults then
						local price

						if not v47 then
							price = math.floor(defaults.Price * (v19 or 0))
						end

						if price and inflation then
							price = math.floor(price * 1.5)
						end

						v87.Rarity = v93.Rarity
						v87.Name = v93 and v93.DisplayName or asset.Properties.DisplayName or v86
						local icon

						if v93 then
							icon = v93.Icon
						else
							icon = asset.Preview.Icon
						end

						v87.Icon = icon

						v87.Price = price
						v87.Color = v93 and v93.Rarity and colors[v93.Rarity] or colors[Enum2.SkinRarity.Common]

						function v87.OnActivate()
							if v46 and v42 ~= i then
								return
							end

							if v47 then
								ViewController:getEmitter("Inventory"):Emit("Select", "Towers", v86)
								ViewController:setView("Inventory")
							else
								if not (GameState.Replicator:Get("TowerInteraction") and mapped) then
									return
								end

								local Hotbar2 = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Elements.Hotbar)

								if ClientAtoms.cloneTowerAtom().enabled then
									return
								end

								Hotbar2.Clicked:Fire(v86, v89.Skin, v89.GoldenPerks)
								channel:FireServer("Click", i)
							end
						end

						v87.Selected = v3:map(function(p): boolean
							return p == v86
						end)

						v87.Stats = {}
						v87.TowerInformation = asset.TowerInformation or nil

						for k, default in defaults do
							if v2[k] and default ~= 0 then
								v87.Stats[k] = default
							end
						end
					else
						v87.Enabled = false
					end
				end
			end

			children2[tostring(i)] = createElement(HotbarButton, v87)
		end

		return children2
	end, {
		v84,
		v54,
		v18,
		v7,
		level,
		state2,
		v46,
		v42,
		v19,
		v67,
		inflation
	})

	useEvent(TowerSignals.StatsChanged, function(p)
		for _, v86 in v54 do
			if v86 == p then
				return v8()
			end
		end
	end)

	local v87 = useReplicatedState(useTagReplicators("CurseReplicator")[1], "VotingActive") or false

	local v89 = {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = props.Position or UDim2.new(0.5, 0, 1, -16 * scale),
		Visible = not v87 and mapped and not v41,
		Size = v13:map(function(p)
			return UDim2.fromOffset(p, 64 * scale)
		end),
		LayoutOrder = props.LayoutOrder
	}

	local v92 = {
		Size = UDim2.fromOffset(52, 52),
		Position = v56:map(function(p)
			return UDim2.new(0, -24 * scale * p, 0.5, 0)
		end),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = Color3.fromRGB(86, 86, 86),
		BackgroundTransparency = 0.25,
		Visible = v44 and not v47,
		[Event.MouseButton1Click] = function()
			setState(state2 == "zombies" and "troops" or "zombies")
			HotbarStore.setConsumablesEnabled(state2 == "troops")
		end
	}
	local children3 = {
		uiScale = createElement("UIScale", { Scale = scale }),
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		Stroke = createElement("UIStroke", { Color = Color3.fromRGB(57, 57, 57), Thickness = 2 }),
		Icon = 0,
		Keybind = 0
	}

	local v94 = {
		Size = UDim2.fromOffset(40, 40),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = 0
	}
	local image

	if state2 == "zombies" then
		image = Icons.Towers
	else
		image = Icons.Zombies
	end

	v94.Image = image
	children3.Icon = createElement("ImageLabel", v94)

	local v97 = {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = state3 and 1 or 0,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.fromOffset(18, 18),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 3
	}

	local children4 = {
		corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		bindImage = 0,
		text = 0
	}

	local v98 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = 0,
		Position = 0,
		Size = 0,
		ScaleType = 0
	}

	if not v44 then
		v81 = v75
	end

	v98.Image = v81:map(function(p)
		return state3 and p or ""
	end)

	v98.Position = UDim2.fromScale(0.5, 0.5)
	v98.Size = UDim2.fromScale(1, 1)
	v98.ScaleType = Enum.ScaleType.Fit
	children4.bindImage = createElement(ImageLabel, v98)

	if not v44 then
		v80 = v74
	end

	children4.text = createElement(TextLabel, {
		Text = v80:map(function(p)
			return (state3 or not p) and "" or p
		end),
		TextColor3 = Color3.fromRGB(156, 156, 156),
		TextScaled = true,
		Position = UDim2.fromScale(0, 0),
		AnchorPoint = Vector2.zero,
		Size = UDim2.fromScale(1, 1),
		FontWeight = "Medium",
		Visible = not state3,
		StrokeThickness = 1,
		StrokeColor = Color3.fromRGB(156, 156, 156)
	})
	children3.Keybind = createElement("Frame", v97, children4)
	local children2 = {
		zombiesSwitcher = createElement("ImageButton", v92, children3),
		consumableSwitcher = 0,
		communicationSwitcher = 0,
		timescale = 0,
		adminPanel = 0,
		values = 0,
		troops = 0,
		consumables = 0,
		zombies = 0
	}

	local v101 = {
		Size = UDim2.fromOffset(52, 52),
		Position = v56:map(function(p)
			return UDim2.new(0, -24 * scale * p - (v44 and not v47 and 68 or 0), 0.5, 0)
		end),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = Color3.fromRGB(86, 86, 86),
		BackgroundTransparency = 0.25,
		Visible = not v45 and v26 and not v47,
		[Event.MouseButton1Click] = function()
			setState(state2 == "consumables" and "troops" or "consumables")
			HotbarStore.setConsumablesEnabled(state2 == "troops")
		end
	}
	local children5 = {
		uiScale = createElement("UIScale", { Scale = scale }),
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		Stroke = createElement("UIStroke", { Color = Color3.fromRGB(57, 57, 57), Thickness = 2 }),
		Icon = 0,
		Keybind = 0
	}

	local v103 = {
		Size = UDim2.fromOffset(40, 40),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = 0
	}
	local image2

	if state2 == "consumables" then
		image2 = Icons.Towers
	else
		image2 = Icons.Consumables
	end

	v103.Image = image2
	children5.Icon = createElement("ImageLabel", v103)

	children5.Keybind = createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = state3 and 1 or 0,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.fromOffset(18, 18),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 3
	}, {
		corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		bindImage = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = v75:map(function(p)
				return state3 and p or ""
			end),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ScaleType = Enum.ScaleType.Fit
		}),
		text = createElement(TextLabel, {
			Text = v74:map(function(p)
				return (state3 or not p) and "" or p
			end),
			TextColor3 = Color3.fromRGB(156, 156, 156),
			TextScaled = true,
			Position = UDim2.fromScale(0, 0),
			AnchorPoint = Vector2.zero,
			Size = UDim2.fromScale(1, 1),
			FontWeight = "Medium",
			Visible = not state3,
			StrokeThickness = 1,
			StrokeColor = Color3.fromRGB(156, 156, 156)
		})
	})
	children2.consumableSwitcher = createElement("ImageButton", v101, children5)

	children2.communicationSwitcher = createElement("ImageButton", {
		Size = UDim2.fromOffset(52, 52),
		Position = v56:map(function(p)
			local v106 = (v44 and not v47 and 68 or 0) + (v26 and 68 or 0)

			return UDim2.new(0, -24 * scale * p - v106, 0.5, 0)
		end),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = Color3.fromRGB(86, 86, 86),
		BackgroundTransparency = 0.25,
		Visible = visible2,
		[Event.MouseButton1Click] = v73
	}, {
		uiScale = createElement("UIScale", { Scale = scale }),
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		Stroke = createElement("UIStroke", { Color = Color3.fromRGB(57, 57, 57), Thickness = 2 }),
		Icon = createElement("ImageLabel", {
			Size = UDim2.fromOffset(36, 36),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxassetid://89327088116089"
		}),
		Keybind = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = state3 and 1 or 0,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(4, 4),
			Size = UDim2.fromOffset(18, 18),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 3
		}, {
			corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
			bindImage = createElement(ImageLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = v77:map(function(p)
					return state3 and p or ""
				end),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				ScaleType = Enum.ScaleType.Fit
			}),
			text = createElement(TextLabel, {
				Text = v76:map(function(p)
					return (state3 or not p) and "" or p
				end),
				TextColor3 = Color3.fromRGB(156, 156, 156),
				TextScaled = true,
				Position = UDim2.fromScale(0, 0),
				AnchorPoint = Vector2.zero,
				Size = UDim2.fromScale(1, 1),
				FontWeight = "Medium",
				Visible = not state3,
				StrokeThickness = 1,
				StrokeColor = Color3.fromRGB(156, 156, 156)
			})
		})
	})
	local timescale

	if not (v44 or v45 or v47 or v48) then
		timescale = createElement(v, {
			Position = UDim2.new(0, v50 * scale, 0.5, 0),
			onClick = function()
				v5()
			end
		}, {
			uiScale = createElement("UIScale", { Scale = scale })
		})
	end

	children2.timescale = timescale
	local adminPanel

	if v48 and v43 then
		adminPanel = createElement("ImageButton", {
			Size = UDim2.fromOffset(52, 52),
			Position = v56:map(function(p)
				return UDim2.new(0, -96 * scale * p, 0.5, 0)
			end),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = Color3.fromRGB(86, 86, 86),
			BackgroundTransparency = 0.25,
			[Event.MouseButton1Click] = v70
		}, {
			uiScale = createElement("UIScale", { Scale = scale }),
			Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
			Stroke = createElement("UIStroke", { Color = Color3.fromRGB(57, 57, 57), Thickness = 2 }),
			Icon = createElement("ImageLabel", {
				Size = UDim2.fromOffset(40, 40),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = Icons.Towers
			}),
			Keybind = createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = state3 and 1 or 0,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(4, 4),
				Size = UDim2.fromOffset(18, 18),
				AnchorPoint = Vector2.new(0.5, 0.5),
				ZIndex = 3
			}, {
				corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
				bindImage = createElement(ImageLabel, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = v79:map(function(p)
						return state3 and p or ""
					end),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
					ScaleType = Enum.ScaleType.Fit
				}),
				text = createElement(TextLabel, {
					Text = v78:map(function(p)
						return (state3 or not p) and "" or p
					end),
					TextColor3 = Color3.fromRGB(156, 156, 156),
					TextScaled = true,
					Position = UDim2.fromScale(0, 0),
					AnchorPoint = Vector2.zero,
					Size = UDim2.fromScale(1, 1),
					FontWeight = "Medium",
					Visible = not state3,
					StrokeThickness = 1,
					StrokeColor = Color3.fromRGB(156, 156, 156)
				})
			})
		})
	end

	children2.adminPanel = adminPanel
	local values

	if not v47 then
		local v110 = {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(96, 96),
			Position = v56:map(function(p)
				return UDim2.new(1, 24 * scale * p, v44 and 0.4 or 0.5, 0)
			end),
			AnchorPoint = Vector2.new(0, 0.5)
		}
		local v111 = {
			uiScale = createElement("UIScale", { Scale = scale }),
			list = createElement("UIListLayout", {
				Padding = UDim.new(0, 12),
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			cash = 0,
			eco = 0,
			placement = 0
		}
		local cash

		if not v47 then
			cash = HotbarDisplay({
				LayoutOrder = 1e999,
				Icon = "rbxassetid://5547581690",
				Value = v64 and "∞" or mapped2:map(function(p)
					return `${Comma(p)}`
				end),
				Color = Color3.fromRGB(74, 170, 88)
			})
		end

		v111.cash = cash
		local eco

		if v44 then
			eco = HotbarDisplay({
				LayoutOrder = 1,
				Icon = "rbxassetid://16913572623",
				Value = v60:map(function(p)
					return `${Comma((math.round(p)))}`
				end),
				UseIconColor = true,
				Color = Color3.fromRGB(202, 135, 0),
				Alpha = v23:map(function(p)
					return (math.clamp((p - v21) / v22, 0, 1))
				end)
			})
		end

		v111.eco = eco

		v111.placement = HotbarDisplay({
			LayoutOrder = 0,
			Icon = "rbxassetid://5577929792",
			Value = `{Comma(v27)} / {v65 and "∞" or Comma(v20)}`,
			Color = Color3.fromRGB(230, 101, 101)
		})
		values = createElement("Frame", v110, v111)
	end

	children2.values = values

	children2.troops = createElement("Frame", {
		Size = UDim2.fromScale(0, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.X
	}, {
		uiScale = createElement("UIScale", { Scale = scale }),
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 16),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			[React.Change.AbsoluteContentSize] = function(p)
				v10(p.AbsoluteContentSize.X)
			end
		}),
		content = React.createElement(React.Fragment, {}, v85)
	})
	local consumables

	if not v47 then
		consumables = createElement("Frame", {
			Size = UDim2.fromScale(0, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X
		}, {
			uiScale = createElement("UIScale", { Scale = scale }),
			uIListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 16),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				[React.Change.AbsoluteContentSize] = function(p)
					v12(p.AbsoluteContentSize.X)
				end
			}),
			content = React.createElement(React.Fragment, {}, children)
		})
	end

	children2.consumables = consumables
	local zombies

	if v44 then
		zombies = createElement(EnemySpawnMenu, {
			enabled = state2 == "zombies"
		})
	end

	children2.zombies = zombies
	return createElement("Frame", v89, children2)
end

return memo(Hotbar)