local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useMemo = React.useMemo
local useState = React.useState
local useEffect = React.useEffect
local useBinding = React.useBinding
local useCharmBinding = require(Hooks.useCharmBinding)
local useCharmSelector = require(Hooks.useCharmSelector)
local useEvent = require(Hooks.useEvent)
local useGameStateValue = require(Hooks.useGameStateValue)
local useMediaQuery = require(Hooks.useMediaQuery)
local useViewEnabled = require(Hooks.useViewEnabled)

local IntermissionButtons = require(ReplicatedStorage.Client.Interfaces.Game.Components.IntermissionButtons)

local IntermissionTopBar = require(ReplicatedStorage.Client.Interfaces.Game.Components.IntermissionTopBar)
local MapOverride = require(ReplicatedStorage.Client.Interfaces.Game.Components.MapOverride)

local Content = ReplicatedStorage:WaitForChild("Content")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local IntermissionData = require(ReplicatedStorage.Shared.Modules.IntermissionData)
local IntermissionStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.IntermissionStore)

local categories = {
	[Enum2.Difficulty.Easy] = "Easy",
	[Enum2.Difficulty.Normal] = "Normal",
	[Enum2.Difficulty.Hard] = "Hard",
	[Enum2.Difficulty.Insane] = "Insane"
}

local function getMapsForGamemode(p: string)
	local modulesByName = {}

	for _, data in Content.Maps:GetChildren() do
		local name = data.Name

		if data:IsA("Folder") then
			data = data:FindFirstChild("Data")
		end

		local module = require(data)

		if module.Gamemodes[Enum2.Gamemode[p]] and IntermissionData.MAPS[name] then
			modulesByName[name] = module
		end
	end

	return modulesByName
end

local function convertTime(p)
	local v = (p - p % 60) / 60
	local v2 = p - v * 60

	if v > 99 then
		return "Vote for a map to start the timer!"
	end

	return string.format("%02i", v) .. ":" .. string.format("%02i", v2)
end

return function()
	local v = useViewEnabled("Hotbar")
	local v2 = useViewEnabled("Empty")
	local v3 = not useMediaQuery("large")
	local v4 = useGameStateValue("CanVeto")

	local visible = useCharmSelector(IntermissionStore.getState, function(p)
		return p.mapOverrideVisible
	end)

	local v5 = useCharmSelector(IntermissionStore.getState, function(p)
		return p.visible
	end)

	local readyPlayers = useCharmSelector(IntermissionStore.getState, function(p)
		return p.readyPlayers
	end)

	local totalPlayers = useCharmSelector(IntermissionStore.getState, function(p)
		return p.totalPlayers
	end)

	local state, setState = useState(true)

	local vetoPlayers = useCharmSelector(IntermissionStore.getState, function(p)
		return p.vetoPlayers
	end, { state })
	local totalVetoPlayers = useCharmSelector(IntermissionStore.getState, function(p)
		return p.totalVetoPlayers
	end)

	local timeLeft = useCharmBinding(IntermissionStore.getState, function(p)
		return p.voteTimeLeft
	end)

	local v6 = useCharmSelector(IntermissionStore.getState, function(p)
		return p.isReady
	end)

	local v7 = useGameStateValue("GameMode") == "PVP"
	local arenaText = useGameStateValue("PVPArena")
	local isRanked = useGameStateValue("Ranked") == true
	local v8 = useGameStateValue("VotingForMap")
	local v9 = useGameStateValue("GameMode")
	local maps = useMemo(function()
		local v10

		if v9 == nil or v9 == "" then
			v10 = workspace:GetAttribute("GameMode") or "Survival"
		else
			v10 = v9
		end

		return getMapsForGamemode(v10)
	end, { v9 })

	local state2, setState2 = useState(false)
	local guiInset = GuiService:GetGuiInset()

	useEffect(function()
		setState(not v4)
	end, { v4 })

	useEffect(function()
		if vetoPlayers == 0 and state ~= false and v4 then
			setState(false)
		end
	end, { vetoPlayers, state, v4 })

	useEffect(function()
		if state2 ~= v6 then
			setState2(v6)
		end
	end, { state2, v6 })

	local state3, setState3 = useState(GameState.GetState():expect())

	useEvent(GameState.Updated, function(p)
		setState3(p)
	end, { state3 })

	local v10 = {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Visible = v5 and (v or v2)
	}
	local inputSink

	if visible then
		inputSink = createElement("ImageButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Active = true,
			Modal = true,
			[React.Event.Activated] = function()
				IntermissionStore.setMapOverrideVisible(false)
			end
		})
	end

	local children = {
		inputSink = inputSink,
		mapOverride = createElement(MapOverride, {
			OnClick = function(p: string)
				if v7 and isRanked then
					return
				end

				IntermissionStore.OverrideMap:Fire(p)
			end,
			Categories = categories,
			Maps = maps,
			IsPrivateServer = state3.IsPrivateServer,
			Visible = visible
		}),
		buttons = createElement(IntermissionButtons, {
			IsPvp = v7,
			IsRanked = isRanked,
			ReadyPlayers = readyPlayers,
			TotalPlayers = totalPlayers,
			VetoPlayers = vetoPlayers,
			TotalVetoPlayers = totalVetoPlayers,
			Size = UDim2.fromOffset(600, 100),
			Position = useMediaQuery("large", true):map(function(p)
				return not p and UDim2.new(0.5, 0, 1, -60) or UDim2.new(0.5, 0, 1, -120)
			end),
			AnchorPoint = Vector2.new(0.5, 1),
			ReadyDisabled = state2,
			VetoDisabled = state,
			OnInventoryClick = function()
				IntermissionStore.LoadInventory:Fire()
			end,
			OnReadyClick = function()
				IntermissionStore.setIsReady(true)
				IntermissionStore.Ready:Fire()
			end,
			OnVetoClick = function()
				setState(true)
				IntermissionStore.Veto:Fire()
			end
		}),
		top = 0
	}

	local v11 = {
		TimeLeft = timeLeft,
		TimeLeftConverted = timeLeft:map(convertTime),
		StatusText = v7 and (v8 and "Vote For A Map" or "Equip Your Towers") or "Vote For A Map",
		ArenaText = arenaText,
		IsPVP = v7,
		IsRanked = isRanked,
		Position = 0
	}
	local position

	if v3 then
		position = UDim2.new(0.5, 0, 0, -guiInset.Y + 8)
	else
		position = UDim2.fromScale(0.5, 0)
	end

	v11.Position = position
	children.top = createElement(IntermissionTopBar, v11)
	return createElement("Frame", v10, children)
end