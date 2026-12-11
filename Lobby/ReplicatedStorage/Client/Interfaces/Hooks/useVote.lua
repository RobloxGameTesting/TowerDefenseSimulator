local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local React = require(ReplicatedStorage.Shared.UI.React)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)
local useTagReplicators = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicators)

local useMemo = React.useMemo
local useCallback = React.useCallback

local UserId = Players.LocalPlayer.UserId
local channel = Network.Channel("Voting")

local function useVote(p: string)
	local v = useTagReplicators("VoteManager")
	local v2 = v and v[1]

	local v3 = useReplicatedState(v2, "Enabled", false)
	local v4 = useReplicatedState(v2, "Title", "")

	local v5 = useReplicatedState(v2, "MaxVotes", 0)
	local v6 = useReplicatedState(v2, "VoteCount", 0)
	local v7 = useReplicatedState(v2, "VoteCount", 0)

	local v8 = useReplicatedState(v2, "YesVoted", {})
	local v9 = v4 == p
	return {
		enabled = v9 and v3,
		maxVotes = v9 and v5 or 0,
		votes = v9 and v6 or 0,
		vetos = v9 and v7 or 0,
		title = v9 and v4 or "",
		voted = useMemo(function()
			if v9 then
				return table.find(v8, UserId)
			end

			return false
		end, { v9, v8 })
	}, useCallback(function()
		if v9 then
			return channel:InvokeServer("Skip")
		end

		return false
	end, { v9 }), (useCallback(function()
		if v9 then
			return channel:InvokeServer("Skip")
		end

		return false
	end, { v9 }))
end

return useVote