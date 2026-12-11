game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)
local usePlayerEntities = require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayerEntities)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useServerTick = require(ReplicatedStorage.Client.Interfaces.Hooks.useServerTick)
local useTagReplicators = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicators)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local CutsceneSkipVote = require(ReplicatedStorage.Client.Interfaces.Universal.Components.CutsceneSkipVote)
local CutsceneStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.CutsceneStore)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local VoteGame = require(ReplicatedStorage.Client.Interfaces.Universal.Components.VoteGame)
local VoteWave = require(ReplicatedStorage.Client.Interfaces.Universal.Components.VoteWave)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local React = require(ReplicatedStorage.Shared.UI.React)
local useCallback = React.useCallback
local useMemo = React.useMemo
local createElement = React.createElement

local channel = Network.Channel("Voting")

local function useHasVoted(replicator, flag: boolean?)
	local v = useReplicatedState(replicator, "YesVoted", {})
	local v2 = useReplicatedState(replicator, "NoVoted", {})

	return useMemo(function(): boolean
		for _, v3 in v do
			if v3 == Players.LocalPlayer.UserId then
				return true
			end
		end

		if flag then
			for _, v3 in v2 do
				if v3 == Players.LocalPlayer.UserId then
					return true
				end
			end
		end

		return false
	end, { v, v2, flag })
end

local function WaveVote(p)
	local replicator = p.Replicator
	local gameReplicator = p.GameReplicator

	local title = useReplicatedState(replicator, "Title")
	local v = useReplicatedState(replicator, "MaxVotes")
	local v2 = useReplicatedState(replicator, "VoteCount")
	local noVotes = useReplicatedState(replicator, "VetoCount")
	local visible = useReplicatedState(replicator, "Enabled")
	local v3 = useCharmSelector(CutsceneStore.getState, function(p2)
		return p2.skipEnabled
	end)
	local v4 = title == "Ready?"
	local hasVoted = useHasVoted(replicator, not v4)

	local votedPlayers = useReplicatedState(replicator, "YesVoted", {})
	local reduced = tbl.reduce(usePlayerEntities(), function(p2, _, p3)
		if typeof(p3) == "table" then
			tbl.insert(p2, p3.UserId)
		end

		return p2
	end, {})

	local timer = nil
	local v5 = useReplicatedState(replicator, "VoteEnd")
	local v6 = useServerTick()

	local v7 = useScale()
	local v8 = not useMediaQuery("large")
	local onVote = useCallback(function()
		channel:InvokeServer("Skip")
	end, {})

	if not (replicator and gameReplicator) then
		return
	end

	if v5 then
		timer = v6:map(function(p2)
			return (math.max(0, (math.floor(v5 - p2))))
		end)
	end

	if title == "Restart?" then
		return
	elseif title == "Skip Cutscene?" then
		return createElement(CutsceneSkipVote, {
			hasVoted = hasVoted,
			onVote = onVote,
			requiredVotes = v,
			visible = visible and v3,
			votes = v2
		})
	end

	if not v4 then
		return createElement(VoteWave, {
			Title = title,
			YesVotes = v2,
			NoVotes = noVotes,
			TotalVotes = v,
			Timer = timer,
			Shown = visible and not hasVoted,
			Voted = function(flag: boolean)
				local Network2 = require(ReplicatedStorage.Shared.Modules.Network)

				Network2.Channel("Voting"):InvokeServer(flag and "Skip" or "Veto")
			end
		}, {
			uiScale = createElement("UIScale", { Scale = math.max(0.6, v7) })
		})
	end

	local size

	if v8 then
		size = UDim2.fromScale(0.25, 0.25)
	end

	return createElement(VoteGame, {
		size = size,
		players = reduced,
		votedPlayers = votedPlayers,
		title = title,
		text = hasVoted and "UNREADY" or "READY",
		hasVoted = hasVoted,
		maxVotes = v,
		visible = visible,
		clicked = function()
			local Network2 = require(ReplicatedStorage.Shared.Modules.Network)
			Network2.Channel("Voting"):InvokeServer(hasVoted and "Veto" or "Skip")
		end
	}, {})
end

return function(_)
	local v = false

	for _, v2 in { "", "Hotbar", "Upgrades" } do
		local v3 = useViewEnabled(v2)
		v = v or v3
	end

	local replicator = useTagReplicators("VoteManager")[1]
	local v2 = useReplicatedState(replicator, "Title", "")

	local v3 = useReplicatedState(useTagReplicators("CurseReplicator")[1], "VotingActive")
	local votes

	if replicator then
		votes = createElement(WaveVote, {
			Replicator = replicator,
			GameReplicator = GameState.State
		})
	end

	return not v3 and createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = v or v2 == "Skip Cutscene?"
	}, { votes = votes })
end