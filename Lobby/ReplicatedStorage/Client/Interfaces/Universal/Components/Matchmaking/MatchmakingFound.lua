local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Matchmaking = Interfaces.Universal.Components.Matchmaking
local Lobby = Interfaces.Stores.Lobby
local Shared = Interfaces.Stores.Shared

local MatchmakingResultCard = require(Matchmaking.MatchmakingResultCard)
local MatchmakingResults = require(Matchmaking.MatchmakingResults)
local MatchmakingStore = require(Lobby.MatchmakingStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ScreenStore = require(Shared.ScreenStore)
local MatchmakingStates = require(Lobby.MatchmakingStates)
local useConfetti = require(Interfaces.Hooks.useConfetti)

local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef

local v = {
	{ Amount = 40, Direction = Vector2.new(0.9, 0), Lifetime = 1, Force = 20 },
	{ Amount = 40, Direction = Vector2.new(-0.9, 0), Lifetime = 1, Force = 20 }
}

local function getAvatarImage(userId: number) -- 1 equivalent call inferred from this helper
	return `rbxthumb://type=Avatar&id={userId}&w=420&h=420`
end

local function getResults(p) -- 1 equivalent call inferred from this helper
	return p and p.result or {}
end

local function Results(p)
	local children = {}

	for i, result in ipairs(p.results) do
		local session = result.Session or {}
		local userId = result.UserId or 1

		children[`{userId}:{i}`] = createElement(MatchmakingResultCard, {
			index = i,
			layoutOrder = i,
			title = `@{result.Name or "Player"}`,
			levelText = `Lv. {session.Level or 0}`,
			lossesText = tostring(session.Losses or 0),
			triumphsText = tostring(session.Triumphs or 0),
			playerImage = getAvatarImage(userId), -- inferred equivalent call
			towers = session.Towers
		})
	end

	return createElement(MatchmakingResults, {
		visible = #p.results > 0,
		screenSize = p.screenSize
	}, children)
end

local function MatchmakingFound()
	local v2 = ReactCharm.useSignalState(MatchmakingStore.getMatchState)
	local v3 = ReactCharm.useSignalState(MatchmakingStore.getSearch)
	local v4 = ReactCharm.useSignalState(ScreenStore.getState)
	local v5, v6 = useConfetti(v)
	local ref = useRef(nil)
	local v7 = useRef(false)

	useEffect(function()
		if v5.current and ref.current then
			v5.current.Parent = ref.current
		end
	end, { v5, ref })

	useEffect(function()
		if v2 == MatchmakingStates.MATCHED and v7.current then
			v6()
		end

		v7.current = v2 == MatchmakingStates.SEARCHING
	end, { v2 })
	local results = getResults(v3) -- inferred equivalent call
	local visible = v2 == MatchmakingStates.MATCHED

	return createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = visible
	}, {
		Confetti = createElement("Frame", {
			Name = "Confetti",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ref = ref
		}),
		Results = createElement(Results, {
			results = not visible and {} or results,
			screenSize = v4.screenSize
		})
	})
end

return MatchmakingFound