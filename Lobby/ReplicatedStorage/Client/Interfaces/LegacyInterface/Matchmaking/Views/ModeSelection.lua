local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Controllers = script.Parent.Parent.Parent.Controllers
local Lobby = ReplicatedStorage.Client.Interfaces.Stores.Lobby

local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local MatchmakingController = require(Controllers.MatchmakingController)
local MatchmakingStore = require(Lobby.MatchmakingStore)
local ModeSelectionPrompt = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Matchmaking.ModeSelectionPrompt)

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local MatchmakingStates = require(Lobby.MatchmakingStates)
local ViewController = require(Controllers.ViewController)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local createElement = React.createElement
local useState = React.useState

local function getMaxPlayers(p, flag: boolean) -- 1 equivalent call inferred from this helper
	if flag then
		return 1
	end

	return #(p.players or {})
end

local function ModeSelectionContainer(p)
	local v = ReactCharm.useSignalState(MatchmakingStore.getMatchState)
	local v2 = ReactCharm.useSignalState(MatchmakingStore.getParty)
	local v3 = ReactCharm.useSignalState(MatchmakingStore.getSelection)
	local v4 = ReactCharm.useSignalState(MatchmakingStore.getSingleParty)
	local state, setState = useState(false)
	local playClick = useSound("Click")

	local function cancelSelection()
		MatchmakingController:updateModeSelection(MatchmakingStates.IDLE, "")
		ViewController:setView("Hotbar")
	end

	local function selectMode(p2: number)
		if state then
			return
		end

		setState(true)

		if not MatchmakingStore.getIsInParty() then
			local party, v5 = MatchmakingController:createParty(true)

			if not party then
				ViewController:notify(string.format("Error: %s", v5 or "unknown"), 5, Color3.new(1, 0, 0))

				setState(false)
				return
			end
		end

		MatchmakingController:setCount(p2)

		local v5, v6 = MatchmakingController:startMatchmaking(v3.mode, p2, v3.night, v3.difficulty, v3.challenge)

		if not v5 then
			ViewController:notify(
				string.format("Error: %s", v6 or "Unable to start matchmaking"),
				5,
				Color3.new(1, 0, 0)
			)
		end

		setState(false)
	end

	return createElement(ModeSelectionPrompt, {
		visible = v == MatchmakingStates.SELECTING and not state,
		anchorPoint = p.anchorPoint,
		position = p.position,
		icon = Icons.Party,
		mode = v3.mode,
		difficulty = v3.difficulty,
		gameId = game.GameId,
		maxPlayers = getMaxPlayers(v2, v4), -- inferred equivalent call
		showSolo = v3.night ~= nil or v3.christmas ~= nil,
		hideQuad = false,
		isPrivateServer = workspace:GetAttribute("PrivateServer") == true,
		onCancel = cancelSelection,
		onSelect = selectMode,
		playClick = playClick
	})
end

return function(p)
	ViewController:init()
	MatchmakingController:init()

	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)

	local root = ReactRoblox.createRoot(frame)
	root:render(createElement(ModeSelectionContainer, {
		anchorPoint = p.AnchorPoint or Vector2.new(0, 0),
		position = p.Position or UDim2.fromOffset(0, 0)
	}))

	frame.Destroying:Once(function()
		root:unmount()
	end)

	return frame
end