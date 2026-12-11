local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local matchmaking = ReplicatedStorage.Client.Interfaces.Universal.Components.Matchmaking

local Challenges = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Challenges)
local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local DisconnectionPenaltyController = require(ReplicatedStorage.Client.Controllers.Lobby.DisconnectionPenaltyController)
local GameModeCard = require(matchmaking.GameModeCard)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local MatchmakingMap = require(matchmaking.MatchmakingMap)
local NewMaps = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewMaps)
local MatchmakingController = require(Interfaces.LegacyInterface.Controllers.MatchmakingController)

local MatchmakingEventSchedule = require(Interfaces.Lobby.Components.NewMatchmaking.MatchmakingEventSchedule)
local MatchmakingFound = require(matchmaking.MatchmakingFound)

local MatchmakingInterface = require(Interfaces.Lobby.Components.NewMatchmaking.MatchmakingInterface)
local MatchmakingModel = require(Interfaces.Lobby.Components.NewMatchmaking.MatchmakingModel)
local MatchmakingPairing = require(Interfaces.Universal.Components.MatchmakingPairing)
local MatchmakingStore = require(Interfaces.Stores.Lobby.MatchmakingStore)

local MatchmakingTrialData = require(Interfaces.Lobby.Components.NewMatchmaking.MatchmakingTrialData)
local MatchmakingMenu = require(matchmaking.MatchmakingMenu)
local Network = require(ReplicatedStorage.Shared.UI.Network)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local PartyStore = require(Interfaces.Stores.Lobby.PartyStore)
local MatchmakingPlayerCount = require(matchmaking.MatchmakingPlayerCount)
local Prompt = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Prompt)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ServerCountStore = require(Interfaces.Stores.Lobby.ServerCountStore)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local MatchmakingStates = require(Interfaces.Stores.Lobby.MatchmakingStates)
local StoryBook = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.StoryBook)
local StoryModeClient = require(ReplicatedStorage.Client.Modules.StoryModeClient)
local StoryModeData = require(Interfaces.Lobby.Components.NewMatchmaking.StoryModeData)
local StoryModeRewards = require(Interfaces.Lobby.Components.NewMatchmaking.StoryModeRewards)
local ViewController = require(Interfaces.LegacyInterface.Controllers.ViewController)

local GameModeData = require(ReplicatedStorage.Shared.Data.GameModeData)
require(ReplicatedStorage.Client.Controllers.Shared.ABController)
local useAtom = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtom)
local useAttribute = require(ReplicatedStorage.Client.Interfaces.Hooks.useAttribute)
local useBadges = require(ReplicatedStorage.Client.Interfaces.Hooks.useBadges)
local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useFFlag = require(ReplicatedStorage.Client.Interfaces.Hooks.useFFlag)
local useGlobalTrial = require(ReplicatedStorage.Client.Interfaces.Hooks.useGlobalTrial)

local useHasSandboxGamepass = require(ReplicatedStorage.Client.Interfaces.Hooks.useHasSandboxGamepass)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useTowerPurchaseData = require(ReplicatedStorage.Client.Interfaces.Hooks.useTowerPurchaseData)
local useTowers = require(ReplicatedStorage.Client.Interfaces.Hooks.useTowers)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect
local useBinding = React.useBinding
local useMemo = React.useMemo
local useRef = React.useRef
local useState = React.useState

local EVENT_MODE = MatchmakingModel.EVENT_MODE
local v = { "Badlands", "PollutedWasteland", "PizzaParty" }
local v2 = { PollutedWasteland = 50 }

local v3 = { Badlands = "badlands", PizzaParty = "halloween", PollutedWasteland = "polluted" }

local v4 = { halloween_live_event2025 = 6 }

local color = Color3.fromRGB(80, 255, 86)
local color2 = Color3.fromRGB(255, 190, 68)
local color3 = Color3.fromRGB(108, 108, 108)

local v5 = { 3068686954467604 }
local v6 = {}
local channel = Network.Channel("Inventory")
local channel2 = Network.Channel("Shop")
local channel3 = NewNetwork.Channel("Monetization")

local function getEventNightReleasesAt()
	return MatchmakingEventSchedule.getReleaseTimes(EVENT_MODE.eventNight)
end

local function useUnlockedEventNight(eventNight: string)
	local state, setState = useState(1)

	useEffect(function()
		local localPlayer = Players.LocalPlayer
		local connection = nil
		local childAddedConnection = nil

		local function watch(nights) -- 1 equivalent call inferred from this helper
			local function update() -- 1 equivalent call inferred from this helper
				local attribute = nights:GetAttribute(eventNight)
				setState(type(attribute) ~= "number" and 1 or attribute)
			end

			connection = nights:GetAttributeChangedSignal(eventNight):Connect(update)
			update() -- inferred equivalent call
		end

		local nights = localPlayer:FindFirstChild("Nights")

		if nights then
			watch(nights) -- inferred equivalent call
		else
			childAddedConnection = localPlayer.ChildAdded:Connect(function(child)
				if child.Name == "Nights" and not connection then
					local function update() -- 1 equivalent call inferred from this helper
						local attribute = child:GetAttribute(eventNight)
						setState(type(attribute) ~= "number" and 1 or attribute)
					end

					connection = child:GetAttributeChangedSignal(eventNight):Connect(update)
					update() -- inferred equivalent call
				end
			end)
		end

		return function()
			if connection then
				connection:Disconnect()
			end

			if childAddedConnection then
				childAddedConnection:Disconnect()
			end
		end
	end, { eventNight })

	return state
end

local function getEventNightConfig(state: string?) -- 1 equivalent call inferred from this helper
	if not state then
		return nil
	end

	for _, night in EVENT_MODE.nights do
		if night.difficulty == state then
			return night
		end
	end

	return nil
end

local function getEventDifficulties()
	local eventDifficulties = table.create(#EVENT_MODE.nights)

	for k, night in EVENT_MODE.nights do
		eventDifficulties[k] = {
			name = night.title or `Night {night.night}`,
			difficultyName = night.difficulty,
			subTitle = night.subtitle,
			subTitleColor = Color3.fromRGB(255, 124, 107),
			character = night.character,
			characterAnchorPoint = night.characterAnchorPoint,
			characterSize = night.characterSize,
			background = night.background
		}
	end

	return eventDifficulties
end

local function getUserIdKey(userIds) -- 1 equivalent call inferred from this helper
	local v7 = table.create(#userIds)

	for k, item in userIds do
		v7[k] = tostring(item)
	end

	return table.concat(v7, ",")
end

local function getPartyMemberKey(list) -- 1 equivalent call inferred from this helper
	if #list == 0 then
		return (tostring(Players.LocalPlayer.UserId))
	end

	local userIds = table.create(#list)

	for k, item in list do
		userIds[k] = item.UserId
	end

	return getUserIdKey(userIds)
end

local function getMaxTowerSlots(p: number) -- 1 equivalent call inferred from this helper
	local MAX_TOWER_SLOTS = SharedGameConstants.MAX_TOWER_SLOTS

	for k, v7 in SharedGameConstants.TOWER_SLOT_LEVELS do
		if p < v7 then
			MAX_TOWER_SLOTS = math.min(MAX_TOWER_SLOTS, k - 1)
		end
	end

	return MAX_TOWER_SLOTS
end

local function getEquippedWithTower(options, p: string, p2: number)
	local clone = table.clone(options or {})

	if table.find(clone, p) then
		return clone
	end

	while true do
		local v7 = #clone

		if getMaxTowerSlots(p2) <= v7 then -- inferred equivalent call
			table.remove(clone, 1)
		else
			table.insert(clone, p)
			return clone
		end
	end
end

local function getTowerDisplayName(p, p2: string) -- 4 equivalent calls inferred from this helper
	local v7 = p[p2]

	if v7 and v7.Properties.DisplayName then
		return v7.Properties.DisplayName
	end

	return p2
end

local function canAffordPrice(p, p2: number, p3: number): boolean -- 2 equivalent calls inferred from this helper
	if p.Type == Enum2.CurrencyType.Free then
		return true
	end

	if p.Type == Enum2.CurrencyType.Coins then
		return (p.Value or 0) <= p2
	end

	return p.Type == Enum2.CurrencyType.Gems and (p.Value or 0) <= p3
end

local function getSuggestedTowerPriceData(list, p: number, p2: number)
	local v7 = nil

	for _, item in list do
		if not item.Eligible then
			continue
		end

		v7 = v7 or item

		if canAffordPrice(item, p, p2) then -- inferred equivalent call
			return item
		end
	end

	return v7 or list[1]
end

local function getPricePromptItem(suggestedTowerPriceData)
	local str = Enum2.CurrencyType.ToString(suggestedTowerPriceData.Type)
	local v7 = suggestedTowerPriceData.Type == Enum2.CurrencyType.Free and "Free"
		or Comma(suggestedTowerPriceData.Value or 0)

	return {
		icon = Icons[str] or Icons.Shop,
		value = v7
	}
end

local function isCurrencyProcessingError(value): boolean -- 1 equivalent call inferred from this helper
	return type(value) == "string" and string.find(string.lower(value), "afford") ~= nil
end

local v7 = {
	{
		name = EVENT_MODE.title,
		subTitle = EVENT_MODE.subtitle,
		maxPlayers = EVENT_MODE.maxPlayers,
		characterAnchorPoint = EVENT_MODE.characterAnchorPoint,
		character = EVENT_MODE.character,
		background = EVENT_MODE.background,
		hidden = not MatchmakingModel.EVENT_ENABLED
	},
	{
		name = "Hardcore",
		subTitle = "Only for the very best",
		levelLock = 50,
		maxPlayers = 3,
		characterAnchorPoint = Vector2.new(0.49, 0.9),
		character = 110966868247852,
		background = 87615658146599
	},
	{
		name = "PVP",
		subTitle = "Compete against other players",
		levelLock = 25,
		maxPlayers = 2,
		playerCounts = { "1v1", "2v2" },
		characterAnchorPoint = Vector2.new(0.5, 0.85),
		character = 114746595991789,
		background = 107821580166104
	},
	{
		name = "Survival",
		subTitle = "Classic Tower Defense",
		maxPlayers = 4,
		characterAnchorPoint = Vector2.new(0.5, 0.85),
		character = 91199565809185,
		background = 103220017924770
	},
	{
		name = "Story",
		subTitle = "Play story missions",
		maxPlayers = 4,
		characterAnchorPoint = Vector2.new(0.5, 0.85),
		character = 120163024982265,
		background = 103220017924770
	},
	{
		name = "Special Modes",
		subTitle = "Maps with unique enemies",
		levelLock = 25,
		maxPlayers = 4,
		characterAnchorPoint = Vector2.new(0.475, 0.8),
		character = 120163024982265,
		background = 139612094656564
	},
	{
		name = "Sandbox",
		subTitle = "Experiment with the whole game!",
		maxPlayers = 4,
		maxGamepassPlayers = 6,
		levelLock = 250,
		levelLockText = [[
Lvl. 250
OR
Own the Admin Gamepass]],
		gamepass = 1002808617,
		attribute = "SandboxAccess",
		characterAnchorPoint = Vector2.new(0.5, 0.7),
		character = 119044360471234,
		background = 100431663051698
	},
	{
		name = "HalloweenNight1",
		gameModeOverride = "halloween2025",
		subTitle = "",
		maxPlayers = 4,
		characterAnchorPoint = Vector2.new(0.49, 0.9),
		character = 0,
		background = 0,
		hidden = true
	},
	{
		name = "HalloweenNight2",
		gameModeOverride = "halloween2025",
		subTitle = "",
		maxPlayers = 4,
		characterAnchorPoint = Vector2.new(0.49, 0.9),
		character = 0,
		background = 0,
		hidden = true
	},
	{
		name = "HalloweenNight3",
		gameModeOverride = "halloween2025",
		subTitle = "",
		maxPlayers = 4,
		characterAnchorPoint = Vector2.new(0.49, 0.9),
		character = 0,
		background = 0,
		hidden = true
	},
	{
		name = "Christmas 2025",
		gameModeOverride = "christmas2025",
		subTitle = "",
		maxPlayers = 4,
		characterAnchorPoint = Vector2.new(0.1, 0.4),
		character = 100588086983022,
		background = 105185302759729,
		hidden = true
	},
	{
		name = "Map1Adidas",
		gameModeOverride = "adidas2026",
		subTitle = "",
		maxPlayers = 4,
		characterAnchorPoint = Vector2.new(0.5, 0.5),
		character = 137751906860121,
		background = 0,
		hidden = true
	},
	{
		name = "Map2Adidas",
		gameModeOverride = "adidas2026",
		subTitle = "",
		maxPlayers = 4,
		characterAnchorPoint = Vector2.new(0.5, 0.5),
		character = 115044893000449,
		background = 0,
		hidden = true
	},
	{
		name = "Map3Adidas",
		gameModeOverride = "adidas2026",
		subTitle = "",
		maxPlayers = 4,
		characterAnchorPoint = Vector2.new(0.5, 0.5),
		character = 137297466997413,
		background = 0,
		hidden = true
	}
}

local v8 = {
	[EVENT_MODE.title] = getEventDifficulties(),
	Hardcore = {
		{
			name = "Hardcore",
			difficultyName = "Easy",
			rawName = "Hardcore",
			subTitle = "Hardcore Mode",
			subTitleColor = Color3.fromRGB(225, 0, 255),
			levelLock = 0,
			character = 126383122109632,
			characterAnchorPoint = Vector2.new(0.55, 0.82),
			characterSize = UDim2.fromScale(1.35, 1.35),
			background = 85027028790887
		},
		{
			name = "Voidcore",
			difficultyName = "Hard",
			rawName = "Hardcore",
			subTitle = "Only for the very best",
			subTitleColor = Color3.fromRGB(225, 0, 255),
			levelLock = 0,
			character = 128952127679051,
			characterAnchorPoint = Vector2.new(0.4, 0.82),
			characterSize = UDim2.fromScale(1.35, 1.35),
			background = 79945569294019
		}
	},
	Map1Adidas = {
		{
			name = "Easy",
			difficultyName = "Map1AdidasEasy",
			subTitle = "Easy Mode",
			subTitleColor = Color3.fromRGB(41, 255, 102),
			character = 122190340284903,
			background = 137751906860121
		},
		{
			name = "Hard",
			difficultyName = "Map1AdidasHard",
			subTitle = "Hard Mode",
			subTitleColor = Color3.fromRGB(255, 124, 107),
			character = 123929461857137,
			background = 137751906860121
		}
	},
	Map2Adidas = {
		{
			name = "Easy",
			difficultyName = "Map2AdidasEasy",
			subTitle = "Easy Mode",
			subTitleColor = Color3.fromRGB(41, 255, 102),
			character = 122599902513878,
			background = 115044893000449
		},
		{
			name = "Hard",
			difficultyName = "Map2AdidasHard",
			subTitle = "Hard Mode",
			subTitleColor = Color3.fromRGB(255, 124, 107),
			character = 70854967191590,
			background = 115044893000449
		}
	},
	Map3Adidas = {
		{
			name = "Easy",
			difficultyName = "Map3AdidasEasy",
			subTitle = "Easy Mode",
			subTitleColor = Color3.fromRGB(41, 255, 102),
			character = 139773034099034,
			background = 137297466997413
		},
		{
			name = "Hard",
			difficultyName = "Map3AdidasHard",
			subTitle = "Hard Mode",
			subTitleColor = Color3.fromRGB(255, 124, 107),
			character = 111334282915796,
			background = 137297466997413
		}
	},
	["Christmas 2025"] = {
		{
			name = "Easy",
			difficultyName = "Easy",
			subTitle = "For new users",
			subTitleColor = Color3.fromRGB(41, 255, 102),
			character = 100588086983022,
			background = 95474643015104
		},
		{
			name = "Hard",
			difficultyName = "Hard",
			subTitle = "Face the holiday horrors",
			subTitleColor = Color3.fromRGB(255, 124, 107),
			character = 100588086983022,
			background = 105185302759729
		}
	},
	DuckEvent2026 = {
		{
			name = "Easy",
			difficultyName = "Easy",
			subTitle = "Nerd Duck",
			subTitleColor = Color3.fromRGB(41, 255, 102),
			character = 100588086983022,
			background = 95474643015104
		},
		{
			name = "Hard",
			difficultyName = "Hard",
			subTitle = "Chad Duck",
			subTitleColor = Color3.fromRGB(255, 124, 107),
			character = 100588086983022,
			background = 105185302759729
		}
	},
	["Special Modes"] = {},
	Survival = {
		{
			name = "Easy",
			subTitle = "For new users",
			subTitleColor = Color3.fromRGB(41, 255, 102),
			character = 104915620311594,
			background = 136716198056572
		},
		{
			name = "Casual",
			subTitle = "For the casual user",
			subTitleColor = Color3.fromRGB(107, 159, 255),
			character = 122042129212968,
			background = 97936689317602
		},
		{
			name = "Intermediate",
			subTitle = "A balanced experience",
			subTitleColor = Color3.fromRGB(255, 124, 107),
			character = 132442049481070,
			background = 97936689317602,
			levelLock = 5
		},
		{
			name = "Molten",
			subTitle = "For a molten experience",
			subTitleColor = Color3.fromRGB(255, 216, 44),
			characterAnchorPoint = Vector2.new(0.55, 0.85),
			levelLock = 15,
			character = 135746218199566,
			background = 126414217130201,
			hideOnPrevious = true
		},
		{
			name = "Fallen",
			subTitle = "For the experienced user",
			subTitleColor = Color3.fromRGB(160, 82, 255),
			levelLock = 30,
			character = 76374497500215,
			background = 136297780799266,
			hideOnPrevious = true
		},
		{
			name = "Frost",
			subTitle = "For a frosty experience",
			subTitleColor = Color3.fromRGB(103, 155, 240),
			levelLock = 60,
			character = 130702393235259,
			background = 98624846550189,
			hideOnPrevious = true
		}
	},
	PVP = {
		{
			name = "Casual",
			subTitle = "Just for fun!",
			subTitleColor = Color3.fromRGB(41, 255, 102),
			character = 114654634527900,
			background = 84280144145272
		},
		{
			name = "Ranked",
			subTitle = "Fight for spoils and glory!",
			subTitleColor = Color3.fromRGB(107, 159, 255),
			character = 79041807106153,
			background = 84280144145272
		}
	},
	HalloweenNight1 = {
		{
			name = "Easy",
			difficultyName = "Act1Easy",
			subTitle = "Just for fun!",
			subTitleColor = Color3.fromRGB(41, 255, 102),
			character = 117524849778383,
			background = 133188475350837
		},
		{
			name = "Hard",
			difficultyName = "Act1",
			subTitle = "Commander.. is that you?!?",
			subTitleColor = Color3.fromRGB(255, 124, 107),
			character = 118924275342012,
			background = 133188475350837
		}
	},
	HalloweenNight2 = {
		{
			name = "Easy",
			difficultyName = "Act2Easy",
			subTitle = "Just for fun!",
			subTitleColor = Color3.fromRGB(41, 255, 102),
			character = 93927804701277,
			background = 133188475350837
		},
		{
			name = "Hard",
			difficultyName = "Act2",
			subTitle = "Escape your eternal demise..",
			subTitleColor = Color3.fromRGB(255, 124, 107),
			character = 81194475306693,
			background = 133188475350837
		}
	},
	HalloweenNight3 = {
		{
			name = "Easy",
			difficultyName = "Act3Easy",
			subTitle = "Just for fun!",
			subTitleColor = Color3.fromRGB(41, 255, 102),
			character = 136319918059353,
			background = 133188475350837
		},
		{
			name = "Hard",
			difficultyName = "Act3",
			subTitle = "Will you save THE META?..",
			subTitleColor = Color3.fromRGB(255, 124, 107),
			character = 127622132825134,
			background = 133188475350837
		}
	}
}

local v9 = {
	Badlands = "Special Modes",
	PizzaParty = "Special Modes",
	PollutedWasteland = "Special Modes"
}

local function onPropCalled(callback, ...)
	local v10 = table.pack(...)

	return function()
		if callback then
			return callback(table.unpack(v10))
		end

		return nil
	end
end

local function hasDifficulties(p): boolean -- 2 equivalent calls inferred from this helper
	return v8[p] ~= nil
end

local function getGameMode(p)
	for _, v10 in v7 do
		if v10.name == p then
			return v10
		end
	end

	return nil
end

local function PlayerSelector(props)
	local selectPlayers = props.selectPlayers

	local children = {}

	local playerCounts = props.playerCounts
	local maxPlayers = props.maxPlayers or 4
	local maxGamepassPlayers = props.maxGamepassPlayers

	local level = props.level
	local currentLevel = props.currentLevel

	local gamepass = props.gamepass
	local attribute = props.attribute

	if not gamepass then
		maxGamepassPlayers = nil
	end

	local max

	if maxGamepassPlayers then
		assert(maxPlayers <= maxGamepassPlayers, "Max gamepass players must be greater than max players")

		max = math.max(maxPlayers, maxGamepassPlayers)
	else
		max = maxPlayers
	end

	for i = 1, max do
		children[i] = createElement(MatchmakingPlayerCount, {
			count = i,
			max = max,
			level = level,
			currentLevel = currentLevel,
			isGamepass = gamepass and maxGamepassPlayers and maxPlayers < i,
			playerCounts = playerCounts,
			gamepass = gamepass,
			attribute = attribute,
			clicked = onPropCalled(selectPlayers, i)
		})
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.6, 0.6),
		Visible = props.Visible
	}, {
		uIListLayout = createElement("UIListLayout", {
			Wraps = true,
			HorizontalFlex = Enum.UIFlexAlignment.Fill,
			Padding = UDim.new(0, 16),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.Name,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		players = createElement(React.Fragment, {}, children)
	})
end

local function DifficultySelector(props)
	local level = props.level or 0
	local gameMode = props.gameMode or "Survival"
	local selectDifficulty = props.selectDifficulty

	local children = {}

	local v10 = v8[gameMode] or {}
	local v11

	if gameMode == "Special Modes" then
		v10 = {}
		v11 = true

		for _, rawName in v do
			local challenges = Challenges(rawName)
			local v12 = challenges.maps[1] and NewMaps(challenges.maps[1])

			if challenges and v12 then
				table.insert(v10, {
					name = challenges.title or challenges.name,
					difficultyName = v3[rawName] or rawName:lower(),
					icon = v12.ImageID,
					subTitle = challenges.description,
					levelLock = v2[rawName],
					rawName = rawName
				})
			end
		end
	else
		v11 = false
	end

	local v12 = false

	for i, v13 in ipairs(v10) do
		local v14 = onPropCalled(selectDifficulty, v13.difficultyName or v13.name)
		local disabled = v13.levelLock and level < v13.levelLock

		if not (v13.hideOnPrevious and v12 and disabled) then
			local name = v13.name or v13.rawName
			local rewardInfo

			if not (gameMode == "PVP" or props.hideRewardInfo) then
				rewardInfo = GameModeData[name]
			end

			children[tostring(i)] = createElement(v11 and MatchmakingMap or GameModeCard, {
				Size = v11 and UDim2.fromScale(0.3, 0.3) or nil,
				title = v13.name,
				subTitle = v13.subTitle,
				subTitleColor = v13.subTitleColor,
				icon = v13.icon,
				character = v13.character,
				characterAnchorPoint = v13.characterAnchorPoint,
				background = v13.background,
				gamepass = v13.gamepass,
				attribute = v13.attribute,
				disabled = disabled,
				rewardInfo = rewardInfo,
				disabledText = v13.levelLock and v13.levelLockText or `Lvl. {v13.levelLock}`,
				clicked = function()
					if disabled then
						Notification.Create({
							Text = `You need to be level {v13.levelLock} to play this!`,
							Color = Color3.fromRGB(255, 0, 0)
						})
					else
						v14()
					end
				end,
				LayoutOrder = i
			})
		end

		v12 = disabled
	end

	return createElement("Frame", {
		Size = v11 and UDim2.fromScale(1, 1) or UDim2.fromScale(0.25, 0.6),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Visible = props.Visible
	}, {
		aspectRatio = not v11 and createElement("UIAspectRatioConstraint", { AspectRatio = 0.55 }),
		layout = createElement("UIListLayout", {
			HorizontalFlex = Enum.UIFlexAlignment.None,
			Padding = UDim.new(0, 16),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		components = createElement(React.Fragment, {}, children)
	})
end

local function GameModeSelector(props)
	local level = props.level
	local serverCount = props.serverCount
	local selectGameMode = props.selectGameMode
	local children = {}

	for i, v10 in ipairs(v7) do
		local v11 = onPropCalled(selectGameMode, v10.name)
		local count, v12 = useBinding(0)
		local state, setState = useState(false)

		useEffect(function()
			if count:getValue() ~= serverCount.count[v10.name] then
				v12(serverCount.count[v10.name] or 0)
			end

			if state ~= (serverCount.mostPopular == v10.name) then
				setState(serverCount.mostPopular == v10.name)
			end
		end, { serverCount.count[v10.name] })
		local rewardInfo

		if v10.name ~= "Hardcore" then
			rewardInfo = GameModeData[v10.name]
		end

		if not v10.hidden then
			children[v10.name] = createElement(GameModeCard, {
				title = v10.name,
				subTitle = v10.subTitle,
				characterAnchorPoint = v10.characterAnchorPoint,
				character = v10.character,
				background = v10.background,
				gamepass = v10.gamepass,
				attribute = v10.attribute,
				count = count,
				popular = state,
				levelLock = v10.levelLock,
				playerLevel = level,
				disabledText = v10.levelLock and v10.levelLockText or `Lvl. {v10.levelLock}`,
				clicked = function()
					v11()
				end,
				LayoutOrder = i,
				rewardInfo = rewardInfo
			})
		end
	end

	return createElement("Frame", {
		Size = UDim2.fromScale(0.25, 0.6),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Visible = props.Visible
	}, {
		aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 0.55 }),
		layout = createElement("UIListLayout", {
			Wraps = false,
			HorizontalFlex = Enum.UIFlexAlignment.None,
			VerticalFlex = Enum.UIFlexAlignment.None,
			Padding = UDim.new(0, 16),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		components = createElement(React.Fragment, {}, children)
	})
end

local function MatchmakingQueueContainer()
	useEffect(function()
		MatchmakingController:init(function() end)
	end, {})

	local v10 = ReactCharm.useSignalState(MatchmakingStore.getMatchState)
	local v11 = ReactCharm.useSignalState(MatchmakingStore.getSearch)
	local v12 = ReactCharm.useSignalState(MatchmakingStore.getParty)
	local v13 = ReactCharm.useSignalState(MatchmakingStore.getCount)
	local v14 = ReactCharm.useSignalState(MatchmakingStore.getCanCancel)
	local state, setState = useState(os.time)

	useEffect(function()
		local flag = true

		local thread = task.spawn(function()
			while flag do
				setState(os.time())
				task.wait(1)
			end
		end)

		return function()
			flag = false
			task.cancel(thread)
		end
	end, {})

	local players = v12.players or {}
	local result = v11 and v11.result or {}
	local v15 = v10 == MatchmakingStates.MATCHED
	local v16 = v10 == MatchmakingStates.SEARCHING
	local v17

	if v15 and #result > 0 then
		v17 = #result
	else
		v17 = #players
	end

	local v18 = math.max(v13 or 0, v17)

	local v19 = v18 <= 0 and 1 or v18

	local v20 = {
		visible = v16 or v15,
		elapsedSeconds = math.max(0, state - (v11.started or state)),
		showElapsedTime = v16,
		animateStatusDots = v16,
		playerCountText = `{v17}/{v19} Players`,
		statusText = v15 and "Game found!" or "Searching for players",
		canCancel = 0,
		onCancel = 0
	}

	if v14 ~= true then
		v16 = false
	end

	v20.canCancel = v16
	function v20.onCancel()
		MatchmakingController:cancelMatchmaking()
	end

	return createElement(MatchmakingPairing, v20)
end

local function useTrialRotation(trialName: string)
	local state, setState = useState(function()
		return MatchmakingTrialData.getRotationEndsAt(os.time())
	end)

	local v10 = useMemo(function()
		return { expiresAt = state, trialName = trialName }
	end, { state, trialName })

	useEffect(function()
		local v11 = math.max(state - os.time() + 1, 1)
		local thread = task.delay(v11, function()
			setState(MatchmakingTrialData.getRotationEndsAt(os.time()))
		end)

		return function()
			if coroutine.status(thread) ~= "dead" then
				task.cancel(thread)
			end
		end
	end, { state })

	return v10
end

local function NewMatchmakingMenu(props)
	local enabled = useViewEnabled("PromptMatchmaking")
	local trialName = useGlobalTrial()
	local canStartMatchmaking = useAtom(MatchmakingStore.getCanStartMatchmaking)
	local v10 = useAtom(MatchmakingStore.getMatchState)
	local state, setState = useState({})
	local v11 = useRef(nil)
	local v12 = useRef(nil)
	local v13 = useCharmSelector(PartyStore.getState, function(p)
		return p.party
	end)

	local v14 = useCharmSelector(ServerCountStore.getState, function(p)
		return p.serverCount
	end)

	local playerLevel = useCache("Values.Level", 0)
	local v15 = useCache("Values.Coins", 0, enabled)
	local v16 = useCache("Values.Gems", 0, enabled)
	local v17 = useTowers()
	local v18, v19 = useCache("Inventory.Troops", {}, enabled)
	local v20, v21 = useCache("Equipped.Troops", {}, enabled)
	local state2, setState2 = useState(nil)
	local state3, setState3 = useState(nil)

	local state4, setState4 = useState(nil)
	local v22 = useRef(false)

	local v23, v24 = useTowerPurchaseData(state2, enabled)
	local v25 = useHasSandboxGamepass()
	local v26 = useAttribute(Players.LocalPlayer, "SandboxAccess", false) == true

	local pvpEnabled = useFFlag("pvp.enabled", true, { enabled = enabled })
	local sandboxEnabled = useFFlag("sandbox.enabled", true, { enabled = enabled })
	local v27 = useBadges(v5)
	local trialRotation = useTrialRotation(trialName)
	local v28 = useRef(false)
	local v29 = useRef(ViewController:getCurrentView())
	local v30 = useAtom(MatchmakingStore.getDirectStatue)

	local directMode = v30 and {
		id = v30.Name,
		title = v30:GetAttribute("MatchmakingTitle") or v30.Name,
		subtitle = "",
		image = v30:GetAttribute("MatchmakingImage") or 0,
		maxPlayers = v30:GetAttribute("MatchmakingMaxPlayers") or 4,
		queue = {
			mode = v30:GetAttribute("Mode"),
			difficulty = v30:GetAttribute("MatchmakingDifficulty")
		}
	} or nil

	local matchmakingTab = v30 and v30:GetAttribute("MatchmakingTab")
	local directModeTab = not MatchmakingModel.MODE_GROUPS[matchmakingTab] and "Arcade" or matchmakingTab

	local mode = v30 and v30:GetAttribute("Mode")
	local night = v30 and v30:GetAttribute("Night")

	local partyMembers = not v13 and {} or v13.players
	local partyMemberKey = getPartyMemberKey(partyMembers) -- inferred equivalent call
	local partyLeader = partyMembers[1] or Players.LocalPlayer
	local currentPartySize = math.max(#partyMembers, 1)
	local isPartyLeader = partyMembers[1] == nil or partyMembers[1] == Players.LocalPlayer
	local partyCapacity = not v13 and 4 or v13.partyParams.maxPlayers
	local hasVoidcoreAccess = v27[3068686954467604] == true
	local unlockedEventNight = useUnlockedEventNight(EVENT_MODE.eventNight)
	local replayCutscenesSeen = useCache("Flags.ReplayCutscenesSeen", v6)
	local eventNightReleasesAt = useMemo(getEventNightReleasesAt, {})
	local playerCounts = useMemo(function()
		return MatchmakingModel.getPopularCategoryCounts(v14)
	end, { v14 })
	local mostPopularCategory = useMemo(function()
		return MatchmakingModel.getMostPopularCategory(v14)
	end, { v14 })

	local v31 = useCallback(function(p: string, p2: string?): boolean
		if not v18[p] then
			return false
		end

		local towerDisplayName = getTowerDisplayName(v17, p) -- inferred equivalent call

		if table.find(v20, p) then
			Notification.Create({
				Text = `{towerDisplayName} is already equipped.`,
				Color = color,
				Sound = "Equip"
			})

			return true
		end

		v21(getEquippedWithTower(v20, p, playerLevel))
		channel:FireServer("Equip", "Tower", p)
		Notification.Create({
			Text = p2 or `Equipped {towerDisplayName}!`,
			Color = color,
			Sound = "Equip"
		})

		return true
	end, { v17, v20, playerLevel, v21, v18 })

	local getSuggestedTowerActionText = useCallback(function(p: string): string
		if table.find(v20, p) then
			return "Equipped"
		end

		return if v18[p] then "Equip" else "Purchase"
	end, { v20, v18 })

	local getSuggestedTowerActionColor = useCallback(function(p: string)
		return if table.find(v20, p) then color3 else color
	end, { v20 })

	local isSuggestedTowerActionDisabled = useCallback(function(p: string): boolean
		return table.find(v20, p) ~= nil
	end, { v20 })

	local v32 = useCallback(function(p: string, p2)
		local towerDisplayName = getTowerDisplayName(v17, p) -- inferred equivalent call
		local v32, v58 = channel2:InvokeServer("Purchase", "Tower", p)

		if not v32 then
			return false, v58 or `Failed to purchase {towerDisplayName}.`
		end

		local clone = table.clone(v18)
		clone[p] = clone[p] or { Skin = "Default", Equipped = false, GoldenPerks = false }

		v19(clone)
		v21(getEquippedWithTower(v20, p, playerLevel))
		channel:FireServer("Equip", "Tower", p)
		Notification.Create({
			Text = `Purchased and equipped {towerDisplayName}!`,
			Color = color,
			Sound = p2.Type == Enum2.CurrencyType.Coins and "PurchaseCoins" or p2.Type == Enum2.CurrencyType.Gems and "PurchaseGems" or "Purchase"
		})

		return true
	end, { v17, v20, playerLevel, v21, v19, v18 })

	useEffect(function()
		v22.current = false
		setState3(nil)
	end, { state2 })

	useEffect(function()
		if state2 and v24 then
			v22.current = true
		end
	end, { state2, v24 })

	useEffect(function()
		local tower = state2

		if not tower then
			return
		end

		if v18[tower] then
			setState2(nil)
			v31(tower)
		else
			if v24 or not v22.current then
				return
			end

			local towerDisplayName = getTowerDisplayName(v17, tower) -- inferred equivalent call
			local suggestedTowerPriceData = getSuggestedTowerPriceData(v23, v15, v16)

			if suggestedTowerPriceData then
				if suggestedTowerPriceData.Eligible then
					if suggestedTowerPriceData.Type == Enum2.CurrencyType.Robux then
						setState2(nil)

						if suggestedTowerPriceData.Id then
							MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, suggestedTowerPriceData.Id)
						else
							Notification.Error(`{towerDisplayName} is not available for purchase.`)
						end
					else
						local v58 = canAffordPrice(suggestedTowerPriceData, v15, v16) -- inferred equivalent call
						local pricePromptItem = getPricePromptItem(suggestedTowerPriceData)
						local description

						if v58 then
							description = `Are you sure you want to purchase "{towerDisplayName}"?`
						else
							description = `You need more currency to purchase "{towerDisplayName}".`
						end

						local color4 = if v58 then color else color2
						setState3({
							icon = Icons.Shop,
							title = v58 and "Confirm Purchase?" or "Need More Currency?",
							description = description,
							items = { pricePromptItem },
							actions = {
								SuggestedTowerAction = {
									color = color4,
									text = v58 and "Purchase" or "Buy Currency",
									onClick = function()
										setState3(nil)
										setState2(nil)

										if v58 then
											local v63, v64 = v32(tower, suggestedTowerPriceData)

											if v63 then
												return
											end

											Notification.Error(v64)
										else
											local v63 = channel3:invokeServer(
												"GetClosestProductCurrency",
												suggestedTowerPriceData.Type,
												suggestedTowerPriceData.Value
											)

											if v63 and v63.Id then
												setState4({
													priceData = suggestedTowerPriceData,
													productId = v63.Id,
													tower = tower
												})

												MarketplaceService:PromptProductPurchase(Players.LocalPlayer, v63.Id)
											else
												Notification.Error("No currency product is available for this purchase.")
											end
										end
									end,
									layoutOrder = 1
								},
								Cancel = {
									color = Color3.fromRGB(32, 32, 32),
									text = "Cancel",
									onClick = function()
										setState3(nil)
										setState2(nil)
									end,
									layoutOrder = 2
								}
							}
						})
					end
				else
					setState2(nil)
					Notification.Error(`{towerDisplayName} is locked.`)
				end
			else
				setState2(nil)
				Notification.Error(`{towerDisplayName} is not available for purchase.`)
			end
		end
	end, {
		v17,
		v15,
		v31,
		v20,
		v16,
		playerLevel,
		v24,
		v32,
		v21,
		setState4,
		v23,
		state2,
		v18
	})

	useEffect(function()
		local v57 = state4

		if not v57 then
			return
		end

		local flag = false
		local promptProductPurchaseFinishedConnection = MarketplaceService.PromptProductPurchaseFinished:Connect(function(_, p, p2)
			if p ~= v57.productId then
				return
			end

			if p2 then
				task.spawn(function()
					local tower = v57.tower
					local priceData = v57.priceData
					local towerDisplayName = getTowerDisplayName(v17, tower) -- inferred equivalent call

					for _ = 1, 8 do
						if flag then
							return
						end

						local v58, v59 = v32(tower, priceData)

						if v58 then
							setState4(nil)
							return
						end

						if isCurrencyProcessingError(v59) then -- inferred equivalent call
							task.wait(0.75)
						else
							setState4(nil)
							Notification.Error(v59)
							return
						end
					end

					if flag then
						return
					end

					setState4(nil)
					Notification.Error(`Currency purchased, but {towerDisplayName} could not be purchased yet. Try again in a moment.`)
				end)
			else
				setState4(nil)
			end
		end)

		return function()
			flag = true
			promptProductPurchaseFinishedConnection:Disconnect()
		end
	end, { v17, state4, v32 })

	useEffect(function()
		if not enabled then
			return
		end

		local flag = false
		v11.current = nil
		v12.current = nil
		setState({})

		task.spawn(function()
			local success, result = pcall(function()
				return StoryModeClient.getProgress()
			end)

			if flag then
				return
			end

			if not success then
				warn(`[NewMatchmaking] Failed to load Story Mode progress: {result}`)
				return
			end

			if result == nil then
				warn("[NewMatchmaking] Story Mode progress was unavailable")
				return
			end

			if type(result) ~= "table" then
				warn("[NewMatchmaking] Story Mode progress had an invalid response")
				return
			end

			local success2, result2 = pcall(function()
				return StoryModeClient.getPartyStoryAvailability()
			end)

			if flag then
				return
			end

			if not success2 then
				warn(`[NewMatchmaking] Failed to load party Story Mode availability: {result2}`)

				return
			end

			if
				type(result2) ~= "table"
				or type(result2.chapters) ~= "table"
				or type(result2.memberUserIds) ~= "table"
			then
				warn("[NewMatchmaking] Party Story Mode availability had an invalid response")
				return
			end

			if getUserIdKey(result2.memberUserIds) ~= partyMemberKey then -- inferred equivalent call
				warn("[NewMatchmaking] Ignoring stale party Story Mode availability")
				return
			end

			if not (#result2.memberUserIds > 1) then
				result2 = nil
			end

			v11.current = result2
			v12.current = result
			setState(StoryModeData.getSections(result, nil, nil, result2))
		end)

		return function()
			flag = true
			v11.current = nil
			v12.current = nil
		end
	end, { enabled, partyMemberKey })

	useEffect(function()
		if not enabled then
			return
		end

		local current = v12.current
		local nextUnlockAt = StoryModeData.getNextUnlockAt(state)

		if not (current and nextUnlockAt) then
			return
		end

		local v57 = false
		local flag = false
		local thread = task.delay(math.max(0, nextUnlockAt - workspace:GetServerTimeNow()) + 0.05, function()
			v57 = true

			if flag then
				return
			end

			setState(StoryModeData.getSections(current, nil, nil, v11.current))
		end)

		return function()
			flag = true

			if not v57 then
				task.cancel(thread)
			end
		end
	end, { enabled, state })

	useEffect(function()
		if not enabled then
			return
		end

		local screen = props.screen
		local ignoreGuiInset

		if screen then
			ignoreGuiInset = screen.IgnoreGuiInset
		else
			ignoreGuiInset = nil
		end

		local screenInsets

		if screen then
			screenInsets = screen.ScreenInsets
		else
			screenInsets = nil
		end

		local clipToDeviceSafeArea

		if screen then
			clipToDeviceSafeArea = screen.ClipToDeviceSafeArea
		else
			clipToDeviceSafeArea = nil
		end

		if props.setIgnoreGuiInset then
			props.setIgnoreGuiInset(true)
		end

		if props.setScreenInsets then
			props.setScreenInsets(Enum.ScreenInsets.DeviceSafeInsets)
		end

		if screen then
			screen.ClipToDeviceSafeArea = true
		end

		return function()
			if props.setIgnoreGuiInset and ignoreGuiInset ~= nil then
				props.setIgnoreGuiInset(ignoreGuiInset)
			end

			if props.setScreenInsets and screenInsets ~= nil then
				props.setScreenInsets(screenInsets)
			end

			if screen and screen.Parent and clipToDeviceSafeArea ~= nil then
				screen.ClipToDeviceSafeArea = clipToDeviceSafeArea
			end
		end
	end, { enabled, props.screen, props.setIgnoreGuiInset, props.setScreenInsets })

	useEffect(function()
		return ViewController:onViewChange(function(current)
			if current ~= "PromptMatchmaking" and current ~= "Loading" then
				MatchmakingStore.setDirectStatue(nil)
			end

			local current2 = v29.current
			v29.current = current

			if v28.current and current2 == "Party" and (current == "Hotbar" or current == "") then
				v28.current = false

				if MatchmakingStore.getCanStartMatchmaking() then
					task.defer(function()
						ViewController:setView("PromptMatchmaking")
					end)
				end
			elseif v28.current and current ~= "Party" and current ~= "PromptMatchmaking" then
				v28.current = false
			end
		end)
	end, {})

	local onClose = useCallback(function()
		v28.current = false
		ViewController:setView("Hotbar")
	end, {})

	local onPartyActivated = useCallback(function()
		v28.current = true
		ViewController:setView("Party")
	end, {})

	local onSuggestedTowerView = useCallback(function(p: string)
		if v31(p) then
			return
		end

		setState2(p)
	end, { v31 })

	local onMatchmakingRequested = useCallback(function(p)
		local queueRequest = MatchmakingModel.buildQueueRequest(p.modeEntry, p.playerCount)

		if not queueRequest then
			Notification.Create({
				Color = Color3.fromRGB(255, 0, 0),
				Text = "Error: This matchmaking option is not configured."
			})

			return false, "This matchmaking option is not configured."
		end

		if queueRequest.mode == "pvp" then
			local isRestrictedFromMatchmaking = DisconnectionPenaltyController.IsRestrictedFromMatchmaking()

			if isRestrictedFromMatchmaking == "PENALIZED" then
				ViewController:setView("RestrictedPopup")
				return false, "PVP matchmaking is currently restricted."
			elseif isRestrictedFromMatchmaking == "MATCH_ACTIVE" then
				ViewController:setView("RejoinMatchPopup")
				return false, "You already have an active PVP match."
			end
		end

		ViewController:setView("Loading")
		task.wait(0.5)

		if not MatchmakingStore.getIsInParty() then
			local party, v61 = MatchmakingController:createParty(true)

			if party ~= true then
				local v62 = v61 or "Failed to create matchmaking party."
				Notification.Create({ Color = Color3.fromRGB(255, 0, 0), Text = `Error: {v62}` })

				ViewController:setView("PromptMatchmaking")
				return false, v62
			end
		end

		MatchmakingController:setCount(queueRequest.playerCount)
		local v61, v62 = MatchmakingController:startMatchmaking(
			queueRequest.mode,
			queueRequest.playerCount,
			queueRequest.night,
			queueRequest.difficulty,
			nil,
			queueRequest.story
		)

		if v61 == true then
			ViewController:setView("Hotbar")
			return true
		end

		local v63 = v62 or type(v61) ~= "string" and "Failed to start matchmaking." or v61

		Notification.Create({ Color = Color3.fromRGB(255, 0, 0), Text = `Error: {v63}` })

		ViewController:setView("PromptMatchmaking")
		return false, v63
	end, {})

	if not enabled then
		return nil
	end

	local fragment = React.Fragment
	local v63 = {
		canStartMatchmaking = canStartMatchmaking,
		currentPartySize = currentPartySize,
		getSuggestedTowerActionColor = getSuggestedTowerActionColor,
		getSuggestedTowerActionText = getSuggestedTowerActionText,
		hasSandboxAdmin = v25 or v26,
		hasVoidcoreAccess = hasVoidcoreAccess,
		isPartyLeader = isPartyLeader,
		isSuggestedTowerActionDisabled = isSuggestedTowerActionDisabled,
		loadStoryMissionRewards = StoryModeRewards.load,
		mostPopularCategory = mostPopularCategory,
		directEventMode = 0,
		directEventNight = 0,
		directMode = 0,
		directModeTab = 0,
		eventNightReleasesAt = 0,
		onClose = 0,
		onMatchmakingRequested = 0,
		onPartyActivated = 0,
		onSuggestedTowerView = 0,
		partyCapacity = 0,
		partyLeader = 0,
		partyMembers = 0,
		playerCounts = 0,
		playerLevel = 0,
		pvpEnabled = 0,
		sandboxEnabled = 0,
		size = 0,
		storySections = 0,
		trialRotation = 0,
		replayCutscenesSeen = 0,
		unlockedEventNight = 0,
		visible = 0
	}

	if type(mode) ~= "string" then
		mode = nil
	end

	v63.directEventMode = mode

	if type(night) ~= "number" then
		night = nil
	end

	v63.directEventNight = night
	v63.directMode = directMode
	v63.directModeTab = directModeTab
	v63.eventNightReleasesAt = eventNightReleasesAt
	v63.onClose = onClose
	v63.onMatchmakingRequested = onMatchmakingRequested
	v63.onPartyActivated = onPartyActivated
	v63.onSuggestedTowerView = onSuggestedTowerView
	v63.partyCapacity = partyCapacity
	v63.partyLeader = partyLeader
	v63.partyMembers = partyMembers
	v63.playerCounts = playerCounts
	v63.playerLevel = playerLevel
	v63.pvpEnabled = pvpEnabled
	v63.sandboxEnabled = sandboxEnabled
	v63.size = UDim2.fromScale(1, 1)
	v63.storySections = state
	v63.trialRotation = trialRotation
	v63.replayCutscenesSeen = replayCutscenesSeen
	v63.unlockedEventNight = unlockedEventNight
	v63.visible = v10 < MatchmakingStates.SEARCHING
	return createElement(fragment, nil, {
		interface = createElement(MatchmakingInterface, v63),
		prompt = state3 and enabled and createElement(Prompt, state3)
	})
end

local function MatchmakingMenu2(_)
	local scale = math.max(1, 1 + (1 - useScale(1.3, nil, true)))
	local state, setState = useState(false)
	local state2, setState2 = useState("GameMode")
	local state3, setState3 = useState()
	local state4, setState4 = useState()
	local v10

	if state4 then
		for _, v11 in v7 do
			if v11.name == state4 then
				v10 = v11
				break
			end
		end
	else
		v10 = state4
	end

	local v11 = useCache("Values.Level", 0)
	local serverCount = useCharmSelector(ServerCountStore.getState, function(p)
		local count = {}

		for k, v12 in p.serverCount do
			for k2, v13 in v12 do
				local v14 = v9[k2] or k

				if not count[v14] then
					count[v14] = 0
				end

				count[v14] += v13
			end
		end

		local v12 = 0
		local mostPopular = nil

		for k, v13 in count do
			if not (v12 < v13) then
				continue
			end

			mostPopular = k
			v12 = v13
		end

		return { count = count, mostPopular = mostPopular }
	end)

	useEffect(function()
		local v12 = state
		local flag = false

		local v13 = ViewController:onViewChange(function(p)
			local v13 = p == "PromptMatchmaking"

			if v13 == v12 then
				return
			end

			if flag then
				flag = false
				return
			end

			if not v13 then
				setState4(nil)
				setState3(nil)
				setState2("GameMode")
			end

			setState(v13)
			v12 = v13
		end)

		local connection = ViewController:getEmitter("MatchmakingPrompt"):On("Show", function(p, p2, value)
			local isRestrictedFromMatchmaking = DisconnectionPenaltyController.IsRestrictedFromMatchmaking()

			if isRestrictedFromMatchmaking == "PENALIZED" then
				ViewController:setView("RestrictedPopup")
				return
			elseif isRestrictedFromMatchmaking == "MATCH_ACTIVE" then
				ViewController:setView("RejoinMatchPopup")
				return
			end

			warn(p)
			setState4(p)
			setState3(p2)
			setState2(value or "GameMode")

			flag = true
			ViewController:setView("PromptMatchmaking")

			setState(true)
			v12 = true
		end)

		return function()
			connection:Disconnect()
			v13()
		end
	end, {})

	if not state then
		return nil
	end

	local v12 = {
		title = state2 == "Player" and "Choose a Squad Size" or state2 == "Story" and "Choose a Story Mission" or state2 == "Difficulty" and state4 == "Special Modes" and "Choose a Mode" or state2 == "Difficulty" and "Choose a Difficulty" or "Choose a Gamemode",
		showBack = (not (v10 and v10.hidden) or state2 ~= "Difficulty") and state2 ~= "GameMode",
		onBack = function()
			if state2 == "Player" and hasDifficulties(state4) then -- inferred equivalent call
				setState2("Difficulty")
				return
			end

			setState4(nil)
			setState3(nil)
			setState2("GameMode")
		end,
		onClose = function()
			ViewController:setView("Hotbar")
		end
	}
	local v13 = {
		scale = createElement("UIScale", { Scale = scale }),
		gameModeSelector = 0,
		difficultySelector = 0,
		storySelector = 0,
		PlayerSelector = 0
	}
	local gameModeSelector

	if state2 == "GameMode" then
		gameModeSelector = createElement(GameModeSelector, {
			level = v11,
			serverCount = serverCount,
			selectGameMode = function(p)
				if p == "PVP" then
					local isRestrictedFromMatchmaking = DisconnectionPenaltyController.IsRestrictedFromMatchmaking()

					if isRestrictedFromMatchmaking == "PENALIZED" then
						ViewController:setView("RestrictedPopup")
						return
					elseif isRestrictedFromMatchmaking == "MATCH_ACTIVE" then
						ViewController:setView("RejoinMatchPopup")
						return
					end
				end

				if p == "Story" then
					setState4("Story")
					setState2("Story")
				else
					setState4(p)
					setState2(hasDifficulties(p) and "Difficulty" or "Player") -- inferred equivalent call
				end
			end
		})
	else
		gameModeSelector = false
	end

	v13.gameModeSelector = gameModeSelector
	local difficultySelector

	if state2 == "Difficulty" then
		difficultySelector = createElement(DifficultySelector, {
			gameMode = state4,
			hideRewardInfo = v10 and (v10.hideRewardInfo or v10.hidden),
			level = v11,
			selectDifficulty = function(p)
				setState3(p)
				setState2("Player")
			end
		})
	else
		difficultySelector = false
	end

	v13.difficultySelector = difficultySelector
	local storySelector

	if state2 == "Story" then
		storySelector = createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.fromScale(1, 0.95)
			},
			{
				book = createElement(StoryBook, {
					ShowClose = false,
					OnReady = function(chapter, mission)
						ViewController:setView("Loading")
						task.wait(0.5)

						local function fn() -- 2 equivalent calls inferred from this helper
							ViewController:setView("PromptMatchmaking")

							setState4("Story")
							setState3(nil)
							setState2("Story")
						end

						if not MatchmakingStore.getIsInParty() then
							local party, v14 = MatchmakingController:createParty(true)

							if party ~= true then
								Notification.Create({
									Text = `Error: {v14 or "unknown"}`,
									Color = Color3.fromRGB(255, 0, 0)
								})
								fn() -- inferred equivalent call
								return
							end
						end

						local party = PartyStore.getState().party
						local v14 = not party and 1 or math.max(#party.players, 1)

						MatchmakingController:setCount(v14)

						local v15, v16 = MatchmakingController:startMatchmaking("story", v14, nil, nil, nil, {
							chapter = chapter,
							mission = mission
						})

						if v15 == true then
							ViewController:setView("Hotbar")
							return
						end

						Notification.Create({
							Text = `Error: {v16 or "unknown"}`,
							Color = Color3.fromRGB(255, 0, 0)
						})
						fn() -- inferred equivalent call
					end
				})
			}
		)
	else
		storySelector = false
	end

	v13.storySelector = storySelector
	local playerSelector

	if state2 == "Player" then
		playerSelector = createElement(PlayerSelector, {
			gameMode = state4,
			difficulty = state3,
			maxGamepassPlayers = v10 and v10.maxGamepassPlayers,
			maxPlayers = v4[state4] or v10 and v10.maxPlayers or 4,
			gamepass = v10 and v10.gamepass,
			attribute = v10 and v10.attribute,
			level = v10 and v10.levelLock,
			playerCounts = v10 and v10.playerCounts,
			currentLevel = v11,
			selectPlayers = function(p)
				ViewController:setView("Loading")
				task.wait(0.5)

				local v14 = state4
				local v15 = state3
				local v16

				if state4 == EVENT_MODE.title then
					v16 = getEventNightConfig(state3) -- inferred equivalent call
				end

				local night

				if v16 then
					v14 = v16.mode
					v15 = v16.difficulty
					night = v16.night
				end

				if state4 == "Special Modes" then
					v14 = state3:lower()
					v15 = nil
				end

				if state4 == "PVP" then
					p = p == 1 and 2 or p == 2 and 4 or p
				end

				local function fn() -- 2 equivalent calls inferred from this helper
					ViewController:setView("PromptMatchmaking")

					setState4(state4)
					setState3(state3)
					setState2("Player")
				end

				if not MatchmakingStore.getIsInParty() then
					local party, _ = MatchmakingController:createParty(true)

					if party ~= true then
						Notification.Create({
							Text = `Error: {error or "unknown"}`,
							Color = Color3.fromRGB(255, 0, 0)
						})
						fn() -- inferred equivalent call
						return
					end
				end

				MatchmakingController:setCount(p)

				local v17, v18 = MatchmakingController:startMatchmaking(
					v16 and v16.mode or v10.gameModeOverride or v14:lower(),
					p,
					night,
					v15,
					nil
				)

				if v17 == true then
					ViewController:setView("Hotbar")
					return
				end

				Notification.Create({
					Text = `Error: {v18 or v17 or "Failed to start matchmaking!"}`,
					Color = Color3.fromRGB(255, 0, 0)
				})
				fn() -- inferred equivalent call
			end
		})
	else
		playerSelector = false
	end

	v13.PlayerSelector = playerSelector
	return createElement(MatchmakingMenu, v12, v13)
end

return function(p)
	local fragment = React.Fragment
	local menu

	if workspace.Type.Value == "Lobby" then
		menu = createElement(NewMatchmakingMenu, p)
	else
		menu = createElement(MatchmakingMenu2, p)
	end

	return createElement(fragment, nil, {
		menu = menu,
		queue = createElement(MatchmakingQueueContainer),
		found = createElement(MatchmakingFound)
	})
end