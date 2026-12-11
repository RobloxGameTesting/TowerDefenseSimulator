local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local CutSceneController = require(ReplicatedStorage.Client.Controllers.Shared.CutSceneController)
local DangerAlert = require(ReplicatedStorage.Client.Interfaces.Universal.Components.DangerAlert)
local HealthBar = require(ReplicatedStorage.Client.Interfaces.Game.Components.Survival.HealthBar)
local IntermissionStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.IntermissionStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local Wave = require(ReplicatedStorage.Client.Interfaces.Game.Components.Survival.Wave)
local WaveTimer = require(ReplicatedStorage.Client.Interfaces.Game.Components.Survival.WaveTimer)
local useGameRule = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameRule)
local useIsTutorialMatch = require(ReplicatedStorage.Client.Interfaces.Hooks.useIsTutorialMatch)
local useNewNetworkEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useNewNetworkEvent)
local useTagReplicators = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicators)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local useCharmSelector = require(Hooks.useCharmSelector)
local useGameStateValue = require(Hooks.useGameStateValue)
local useMediaQuery = require(Hooks.useMediaQuery)
local usePlayerReplicatorValue = require(Hooks.usePlayerReplicatorValue)
local useReplicatedState = require(Hooks.useReplicatedState)
local useSound = require(Hooks.useSound)
local useUserSetting = require(Hooks.useUserSetting)

local color = Color3.fromHex("2DE266")
local color2 = Color3.fromHex("2D9FE2")
local color3 = Color3.fromHex("#ffb310")
local v = { Green = Color3.fromHex("2DE266"), Red = Color3.fromRGB(255, 21, 21) }

local v2 = { Green = Color3.fromHex("2D9FE2"), Red = color3 }

local v3 = {
	Survival = {
		Fallen = Color3.fromRGB(9, 192, 224),
		Frost = Color3.fromRGB(9, 192, 224),
		Molten = Color3.fromRGB(240, 117, 16),
		Easy = Color3.fromRGB(26, 155, 9),
		Casual = Color3.fromRGB(247, 243, 7),
		Intermediate = Color3.fromRGB(255, 78, 131)
	},
	Hardcore = { Hardcore = Color3.fromRGB(153, 64, 255) }
}

local color4 = Color3.fromRGB(255, 64, 64)

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local memo = React.memo

local function getFinalWaveColor(p: string, p2: string) -- 2 equivalent calls inferred from this helper
	return v3[p] and v3[p][p2] or color4
end

local v4 = memo(function(_)
	local v4 = useMediaQuery("large", true)
	local wave = useGameStateValue("Wave")
	local v5 = useGameStateValue("WaveAdd", 0)
	local totalWaves = useGameStateValue("TotalWaves")
	local isFinalWave = useGameStateValue("FinalWave")
	local v6 = useGameStateValue("Difficulty")
	local v7 = useGameStateValue("GameMode")
	local v8 = useGameStateValue("HealthPerTeam")
	local shield = useGameStateValue("Shield")
	local v9 = usePlayerReplicatorValue(Players.LocalPlayer, "Team", Enum2.Team.Player)
	local state, setState = useState(ReplicatedStorage.State.Timer.Time.Value)
	local v10 = useUserSetting("Health Bar Color", "Green")
	local v11 = useSound("Timer")
	local state2, setState2 = useState(nil)
	local state3, setState3 = useState(false)
	local v12 = useSound("DangerAlert")

	local invincible = useGameRule("Invincible")
	local maxHealth = v8[v9].Max
	local health = v8[v9].Current

	local color5 = v[v10] or color
	local shieldColor = v2[v10] or color2

	local v13 = useIsTutorialMatch()
	local v14 = useGameStateValue("MaxProgress", 0)
	local v15 = useGameStateValue("CurrentProgress", 0)

	local state4, setState4 = useState(getFinalWaveColor(v7, v6)) -- inferred equivalent call
	local visible = useCharmSelector(IntermissionStore.getState, function(p): boolean
		return not p.visible
	end)

	local hiddenWave = useReplicatedState(GameState.Replicator, "WaveGlitch")
	local title, disableIcon, percentage

	if v13 and (v14 or 0) > 0 then
		color5 = color3
		health = v15
		maxHealth = v14
		invincible = false
		title = "Tutorial Progress"
		disableIcon = true
		percentage = true
	else
		title = "Base Health"
		disableIcon = false
		percentage = false
	end

	useEffect(function()
		local changedConnection = ReplicatedStorage.State.Timer.Time.Changed:Connect(function(p)
			local v16 = p > 5940 and -1 or p

			if
				v16 < 5
				and ReplicatedStorage.State.Timer.Sound.Value
				and v16 > 0
				and not CutSceneController.IsPlaying()
			then
				v11()
			end

			setState(v16)
		end)

		return function()
			changedConnection:Disconnect()
		end
	end, {})

	useEffect(function()
		if isFinalWave then
			setState4(getFinalWaveColor(v7, v6)) -- inferred equivalent call
		end
	end, { isFinalWave, v7, v6 })

	useNewNetworkEvent("DangerAlert", "PromptDanger", function(p)
		setState2(p)
		setState3(true)
		v12()
	end)

	useNewNetworkEvent("DangerAlert", "HideDanger", function()
		setState3(false)
		task.wait(1)
		setState2(nil)
	end)

	local lowHealthSound = useSound("LowDamage")
	local mediumHealthSound = useSound("MediumDamage")
	local fatalHealthSound = useSound("FatalHealth")
	local healHealthSound = useSound("HealthHeal")
	local shieldDamageSound = useSound("ShieldDamage")

	local v16 = {
		Size = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = v4:map(function(p)
			return p and UDim2.new(0.5, 0, 0, -16) or UDim2.new(0.5, 0, 0, -36)
		end),
		Visible = visible
	}

	local children = {
		sizeConstraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(600, 600) }),
		healthbar = createElement(HealthBar, {
			size = UDim2.fromScale(0.719, 0.533),
			position = UDim2.fromScale(0.5, 0.5),
			anchorPoint = Vector2.new(0.5, 0.5),
			maxHealth = maxHealth,
			health = health,
			invincible = invincible,
			title = title,
			color = color5,
			shieldColor = shieldColor,
			shield = shield,
			disableIcon = disableIcon,
			percentage = percentage,
			lowHealthSound = lowHealthSound,
			mediumHealthSound = mediumHealthSound,
			fatalHealthSound = fatalHealthSound,
			healHealthSound = healHealthSound,
			shieldDamageSound = shieldDamageSound
		}),
		wave = 0,
		waveTimer = 0,
		aspectRatio = 0,
		dangerAlert = 0
	}

	local v17 = {
		size = UDim2.fromScale(0.211, 1.052),
		position = UDim2.fromScale(0, 0),
		anchorPoint = Vector2.new(0.35, 0),
		wave = 0,
		totalWaves = 0,
		hiddenWave = 0,
		finalWaveColor = 0,
		isFinalWave = 0
	}

	if typeof(wave) == "number" and typeof(v5) == "number" then
		wave += v5
	end

	v17.wave = wave

	v17.totalWaves = totalWaves
	v17.hiddenWave = hiddenWave
	v17.finalWaveColor = state4
	v17.isFinalWave = isFinalWave
	children.wave = createElement(Wave, v17)

	children.waveTimer = createElement(WaveTimer, {
		size = UDim2.fromScale(0.211, 1.052),
		position = UDim2.fromScale(1, 0),
		anchorPoint = Vector2.new(0.35, 0),
		timeLeft = state
	})

	children.aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 10.66666 })
	local dangerAlert

	if state2 then
		dangerAlert = createElement(DangerAlert, {
			text = state2,
			visible = state3,
			size = UDim2.fromScale(0.8, 0.8),
			position = UDim2.fromScale(0.5, 2.5)
		})
	end

	children.dangerAlert = dangerAlert
	return createElement("Frame", v16, children)
end)
local v5 = memo(function(p)
	local v5 = useGameStateValue("GameMode") == "PVP"
	local v6 = useViewEnabled("Inventory")

	if v5 or v6 then
		return nil
	end

	return createElement(v4, p)
end)

return function()
	if workspace.Type.Value ~= "Game" then
		return nil
	end

	return not useReplicatedState(useTagReplicators("CurseReplicator")[1], "VotingActive") and createElement(v5)
end