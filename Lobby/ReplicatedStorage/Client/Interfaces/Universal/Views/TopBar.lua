local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local LegacyInterface = ReplicatedStorage.Client.Interfaces.LegacyInterface
local topBar = ReplicatedStorage.Client.Interfaces.Universal.Components.TopBar
local value = workspace:WaitForChild("Type").Value

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local EventDirectorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.EventDirectorStore)
local HudButton = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Hud.HudButton)
local Icons = require(LegacyInterface.Icons)
local PlaytimeRewardData = require(ReplicatedStorage.Shared.Modules.PlaytimeRewardData)
local React = require(ReplicatedStorage.Shared.UI.React)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local ViewController = require(LegacyInterface.Controllers.ViewController)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
require(ReplicatedStorage.Client.Interfaces.Hooks.useKeyBinding)
local CameraModeController = nil
local TopBarGiftBox = nil

if value == "Game" then
	CameraModeController = require(ReplicatedStorage.Client.Controllers.Game.CameraModeController)
elseif value == "Lobby" then
	TopBarGiftBox = require(topBar.TopBarGiftBox)
end

local useAtomSelector = require(Hooks.useAtomSelector)
local useCache = require(Hooks.useCache)
local useFFlag = require(Hooks.useFFlag)
local useMediaQuery = require(Hooks.useMediaQuery)
local useView = require(Hooks.useView)
local useViewEnabled = require(Hooks.useViewEnabled)

local TopBar = require(topBar.TopBar)
local TopBarCurrencies = require(topBar.TopBarCurrencies)

local createElement = React.createElement
local useCallback = React.useCallback
local useState = React.useState
local useEffect = React.useEffect
local memo = React.memo
local useMemo = React.useMemo

local v = {
	iconPosition = UDim2.fromScale(0.5, 0.5),
	iconSize = UDim2.fromScale(0.8, 0.8),
	phoneIconPosition = UDim2.fromScale(0.5, 0.5),
	phoneIconSize = UDim2.fromScale(0.9, 0.9),
	color = Color3.fromRGB(0, 118, 255),
	strokeColor = Color3.fromRGB(137, 191, 255),
	labelStrokeThickness = 2,
	large = false
}

local v2 = memo(function(_)
	local state, setState = useState(false)

	local v2 = useGameStateValue("GameStarted", false)
	local v3 = useGameStateValue("GameMode", "")
	local v4 = v3 == "PVP"
	local v5 = v3 == "Tutorial"
	local enabled = useAtomSelector(EventDirectorStore.getState, function(p)
		return p.available
	end)

	local v6 = useFFlag("event_director.enabled", false, { enabled = enabled })

	if not _G.Music then
		_G.Music = {}
	end

	_G.Music.Enable = useCallback(function()
		setState(true)
	end, {})

	_G.Music.Disable = useCallback(function()
		setState(false)
	end, {})

	useEffect(function()
		return function()
			_G.Music = nil
		end
	end, {})

	local v7 = {
		currencies = createElement(TopBarCurrencies),
		eventDirector = 0,
		settings = 0,
		music = 0,
		birdsEye = 0
	}
	local eventDirector

	if enabled and v6 and not v5 then
		eventDirector = createElement(HudButton, {
			LayoutOrder = 2,
			name = "EventDirector",
			text = "Director",
			icon = Icons.Book,
			iconPosition = v.iconPosition,
			iconSize = v.iconSize,
			phoneIconPosition = v.phoneIconPosition,
			phoneIconSize = v.phoneIconSize,
			color = v.color,
			strokeColor = v.strokeColor,
			labelStrokeThickness = v.labelStrokeThickness,
			large = v.large,
			clicked = function()
				EventDirectorStore.toggle()
			end
		})
	end

	v7.eventDirector = eventDirector
	local settings

	if not v5 then
		settings = createElement(HudButton, {
			LayoutOrder = 4,
			name = "Settings",
			text = "Settings",
			icon = Icons.Settings,
			iconPosition = v.iconPosition,
			iconSize = v.iconSize,
			phoneIconPosition = v.phoneIconPosition,
			phoneIconSize = v.phoneIconSize,
			color = v.color,
			strokeColor = v.strokeColor,
			labelStrokeThickness = v.labelStrokeThickness,
			large = v.large,
			clicked = function()
				ViewController:setView(ViewController:getCurrentView() == "Settings" and "Hotbar" or "Settings")
			end
		})
	end

	v7.settings = settings

	v7.music = createElement(HudButton, {
		LayoutOrder = 3,
		Visible = state,
		name = "Music",
		text = "Music",
		icon = Icons.Music,
		iconPosition = v.iconPosition,
		iconSize = v.iconSize,
		phoneIconPosition = v.phoneIconPosition,
		phoneIconSize = v.phoneIconSize,
		color = v.color,
		strokeColor = v.strokeColor,
		labelStrokeThickness = v.labelStrokeThickness,
		large = v.large,
		clicked = function()
			ViewController:setView("Music")
		end
	})
	local birdsEye

	if v2 and v4 then
		birdsEye = createElement(HudButton, {
			LayoutOrder = 3,
			name = "BirdsEye",
			text = "Birds Eye",
			icon = "rbxassetid://75563055529313",
			iconPosition = v.iconPosition,
			iconSize = v.iconSize,
			phoneIconPosition = v.phoneIconPosition,
			phoneIconSize = v.phoneIconSize,
			color = v.color,
			strokeColor = v.strokeColor,
			labelStrokeThickness = v.labelStrokeThickness,
			large = v.large,
			clicked = function()
				CameraModeController.toggleMode(Enum2.CameraMode.BirdsEye)
			end
		})
	end

	v7.birdsEye = birdsEye
	return createElement(TopBar, {}, v7)
end)

local v3 = memo(function(_)
	local v3 = useView()
	local v4 = not useMediaQuery("large")
	local v5 = useViewEnabled("Crate")
	local v6 = useViewEnabled("PromptMatchmaking")
	local v7 = useViewEnabled("Shop")
	local v8 = useViewEnabled("ShopFocus")
	local v9 = string.match(v3, "^GiftProduct:%d+$") ~= nil
	local v10 = v5 or v9 and v4 or v7 or v8 or v6
	local v11 = useFFlag("catalog.enabled", false)

	local enabled = useAtomSelector(EventDirectorStore.getState, function(p)
		return p.available
	end)

	local v12 = useFFlag("event_director.enabled", false, { enabled = enabled })

	local state, setState = useState(false)
	local state2, setState2 = useState(false)

	local v13 = useCache("PlaytimeRewards", { TimePlayedSeconds = 0, Claimed = {} })

	local function formatTime(value2: number) -- 1 equivalent call inferred from this helper
		if type(value2) ~= "number" or value2 < 0 then
			return "00:00"
		end

		local v14 = math.floor(value2 / 60)
		local v15 = value2 % 60
		return string.format("%02d:%02d", v14, v15)
	end

	local v14 = useMemo(function()
		local timePlayedSeconds = v13.TimePlayedSeconds or 0
		local claimed = v13.Claimed or {}
		local v14 = nil
		local count = 0

		for k, v15 in PlaytimeRewardData do
			if v15.seconds <= timePlayedSeconds and not claimed[k] then
				count += 1
			end

			if not (claimed[k] or v14) then
				v14 = v15
			end
		end

		local text

		if count > 0 then
			text = "Claim!"
		elseif v14 then
			text = formatTime(math.max(0, v14.seconds - timePlayedSeconds)) -- inferred equivalent call
		else
			text = "Rewards"
		end

		return { text = text, count = count }
	end, { v13 })

	local element = createElement(TopBarGiftBox, {
		setButtonVisible = setState,
		giftBoxOpen = state2 and not v10
	}, {})

	if not SharedGameConstants.IS_PROD then
		local v15 = string.split(useFFlag("catalog.whitelist_places", ""), ",")
		v11 = v11 and table.find(v15, (tostring(game.GameId)))
	end

	local children = {
		catalog = v11 and createElement(HudButton, {
			LayoutOrder = 3,
			name = "Catalog",
			text = "Catalog",
			icon = 131454203983449,
			iconPosition = v.iconPosition,
			iconSize = v.iconSize,
			phoneIconPosition = v.phoneIconPosition,
			phoneIconSize = v.phoneIconSize,
			color = v.color,
			strokeColor = v.strokeColor,
			labelStrokeThickness = v.labelStrokeThickness,
			large = v.large,
			clicked = function()
				ViewController:setView(ViewController:getCurrentView() == "Catalog" and "Hotbar" or "Catalog")
			end
		}),
		eventDirector = 0,
		settings = 0,
		news = 0,
		login = 0,
		gifts = 0,
		codes = 0,
		rewards = 0
	}
	local eventDirector

	if enabled and v12 then
		eventDirector = createElement(HudButton, {
			LayoutOrder = 5,
			name = "EventDirector",
			text = "Director",
			icon = Icons.Book,
			iconPosition = v.iconPosition,
			iconSize = v.iconSize,
			phoneIconPosition = v.phoneIconPosition,
			phoneIconSize = v.phoneIconSize,
			color = v.color,
			strokeColor = v.strokeColor,
			labelStrokeThickness = v.labelStrokeThickness,
			large = v.large,
			clicked = function()
				EventDirectorStore.toggle()
			end
		})
	end

	children.eventDirector = eventDirector

	children.settings = createElement(HudButton, {
		LayoutOrder = 6,
		name = "Settings",
		text = "Settings",
		icon = Icons.Settings,
		iconPosition = v.iconPosition,
		iconSize = v.iconSize,
		phoneIconPosition = v.phoneIconPosition,
		phoneIconSize = v.phoneIconSize,
		color = v.color,
		strokeColor = v.strokeColor,
		labelStrokeThickness = v.labelStrokeThickness,
		large = v.large,
		clicked = function()
			ViewController:setView(ViewController:getCurrentView() == "Settings" and "Hotbar" or "Settings")
		end
	})

	children.news = createElement(HudButton, {
		LayoutOrder = 4,
		name = "News",
		text = "News",
		icon = Icons.News,
		iconPosition = v.iconPosition,
		iconSize = v.iconSize,
		phoneIconPosition = v.phoneIconPosition,
		phoneIconSize = v.phoneIconSize,
		color = v.color,
		strokeColor = v.strokeColor,
		labelStrokeThickness = v.labelStrokeThickness,
		large = v.large,
		clicked = function()
			ViewController:setView(ViewController:getCurrentView() == "News" and "Hotbar" or "News")
		end
	})

	children.login = createElement(HudButton, {
		LayoutOrder = 3,
		name = "Login",
		text = "Login",
		icon = Icons.Login,
		iconPosition = v.iconPosition,
		iconSize = v.iconSize,
		phoneIconPosition = v.phoneIconPosition,
		phoneIconSize = v.phoneIconSize,
		color = v.color,
		strokeColor = v.strokeColor,
		labelStrokeThickness = v.labelStrokeThickness,
		large = v.large,
		clicked = function()
			ViewController:setView(ViewController:getCurrentView() == "Login" and "Hotbar" or "Login")
		end
	})

	children.gifts = createElement(HudButton, {
		Visible = state,
		LayoutOrder = 2,
		name = "GiftClaim",
		text = "Gift Claim",
		icon = 10975466152,
		iconPosition = v.iconPosition,
		iconSize = v.iconSize,
		phoneIconPosition = v.phoneIconPosition,
		phoneIconSize = v.phoneIconSize,
		color = v.color,
		strokeColor = v.strokeColor,
		labelStrokeThickness = v.labelStrokeThickness,
		large = v.large,
		clicked = function()
			setState2(not state2)
		end
	})

	children.codes = createElement(HudButton, {
		LayoutOrder = 1,
		name = "Codes",
		text = "Codes",
		icon = 9438462043,
		iconPosition = v.iconPosition,
		iconSize = v.iconSize,
		phoneIconPosition = v.phoneIconPosition,
		phoneIconSize = v.phoneIconSize,
		color = v.color,
		strokeColor = v.strokeColor,
		labelStrokeThickness = v.labelStrokeThickness,
		large = v.large,
		clicked = function()
			ViewController:setView(ViewController:getCurrentView() == "Codes" and "Hotbar" or "Codes")
		end
	})

	local v15 = {
		name = "Rewards",
		icon = Icons.Rewards,
		iconPosition = UDim2.fromScale(0.5, 0.5),
		iconSize = UDim2.fromScale(0.8, 0.8),
		phoneIconPosition = UDim2.fromScale(0.5, 0.5),
		phoneIconSize = UDim2.fromScale(0.9, 0.9),
		color = Color3.fromRGB(255, 0, 0),
		strokeColor = Color3.fromRGB(255, 135, 135),
		labelStrokeThickness = 2,
		large = false,
		LayoutOrder = -3,
		text = v14.text,
		notifications = 0,
		clicked = 0
	}
	local notifications

	if v14.count > 0 then
		notifications = v14.count
	end

	v15.notifications = notifications
	function v15.clicked()
		ViewController:setView(ViewController:getCurrentView() == "PlaytimeRewards" and "Hotbar" or "PlaytimeRewards")
	end

	children.rewards = createElement(HudButton, v15)
	local element2 = createElement(TopBar, {
		Visible = not v10
	}, children)

	return React.createElement(React.Fragment, {}, { topBar = element2, giftBox = element })
end)

return memo(function()
	return not useViewEnabled("Inventory") and createElement(value == "Lobby" and v3 or v2)
end)