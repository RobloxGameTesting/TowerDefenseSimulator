local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)

local React = require(ReplicatedStorage.Shared.UI.React)
local useState = React.useState
local useEffect = React.useEffect

local function usePlayerReplicator(p)
	local state, setState = useState(function()
		local entity = PlayerReplicator.GetEntityFromPlayer(p)

		return if entity then entity.Replicator else nil
	end)

	useEffect(function()
		if state then
			return
		end

		local flag = true
		local v = PlayerReplicator.WaitForPlayer(p)
		v:andThen(function(p2)
			if flag then
				setState(p2.Replicator)
			end
		end)

		return function()
			flag = false
			v:cancel()
		end
	end, {})

	return state
end

return usePlayerReplicator