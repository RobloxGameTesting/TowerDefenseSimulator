local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Controllers = script.Parent.Parent.Parent.Controllers
local Lobby = ReplicatedStorage.Client.Interfaces.Stores.Lobby

local KickPlayersPrompt = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Matchmaking.KickPlayersPrompt)
local MatchmakingController = require(Controllers.MatchmakingController)
local MatchmakingStore = require(Lobby.MatchmakingStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local MatchmakingStates = require(Lobby.MatchmakingStates)
local ViewController = require(Controllers.ViewController)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local createElement = React.createElement

local function KickPlayersContainer()
	local v = ReactCharm.useSignalState(MatchmakingStore.getCount)
	local v2 = ReactCharm.useSignalState(MatchmakingStore.getMatchState)
	local players = ReactCharm.useSignalState(MatchmakingStore.getKickingPlayers)
	local v3 = ReactCharm.useSignalState(MatchmakingStore.getSelection)
	local playClick = useSound("Click")

	local function retryMatchmaking()
		local v4, v5 = MatchmakingController:startMatchmaking(v3.mode, v, v3.night, v3.difficulty, v3.challenge)

		if not v4 then
			ViewController:notify(
				string.format("Error: %s", v5 or "Unable to start matchmaking"),
				5,
				Color3.new(1, 0, 0)
			)
		end
	end

	local function cancelMatchmaking()
		ViewController:setView("Hotbar")
		MatchmakingController:updateModeSelection(MatchmakingStates.IDLE, "")
	end

	return createElement(KickPlayersPrompt, {
		visible = v2 == MatchmakingStates.KICKING,
		players = players,
		onKick = function(p)
			MatchmakingController:removeKickingPlayer(p)
		end,
		onRetry = retryMatchmaking,
		onCancel = cancelMatchmaking,
		playClick = playClick
	})
end

return function(_)
	ViewController:init()
	MatchmakingController:init()

	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)

	local root = ReactRoblox.createRoot(frame)
	root:render(createElement(KickPlayersContainer))

	frame.Destroying:Once(function()
		root:unmount()
	end)

	return frame
end