local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local useNewNetworkCall = require(ReplicatedStorage.Client.Interfaces.Hooks.useNewNetworkCall)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)

local useTagReplicatorInstance = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicatorInstance)

local useCallback = React.useCallback
local useMemo = React.useMemo

local UserId = Players.LocalPlayer.UserId
local StateReplicators = ReplicatedStorage:WaitForChild("StateReplicators")

local function useModifierVote()
	local v = useNewNetworkCall("Modifiers", true)

	local v2 = useTagReplicatorInstance(StateReplicators, "ModifierManager", "ModifierReplicator")

	local v3 = useReplicatedState(v2, "Votes", {})
	local v4 = useReplicatedState(v2, "Locked", nil)

	local v5 = useMemo(function()
		local reduced = tbl.reduce(v3, function(p, p2, p3)
			if p2[UserId] then
				tbl.insert(p, p3)
			end

			return p
		end, {})

		tbl.sort(reduced)

		return reduced
	end, { v3 })

	return v4, v5, (useCallback(function(items)
		if v4 then
			return false, "Voting is currently locked"
		end

		local v6 = {}

		for _, v7 in v5 do
			if not tbl.find(items, v7) then
				v6[v7] = false
			end
		end

		for k in items do
			v6[k] = true
		end

		v("BulkVoteModifiers", v6)

		return true
	end, { v4, v5 }))
end

return useModifierVote