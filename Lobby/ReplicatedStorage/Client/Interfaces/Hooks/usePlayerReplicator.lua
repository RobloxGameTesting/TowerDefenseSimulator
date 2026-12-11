local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)

local React = require(ReplicatedStorage.Shared.UI.React)
local useState = React.useState
local useEffect = React.useEffect

local function usePlayerReplicator()
	local state, setState = useState(function()
		local localPlayerRaw = PlayerReplicator.GetLocalPlayerRaw()
		return if localPlayerRaw then localPlayerRaw.Replicator else nil
	end)

	useEffect(function()
		local flag = true

		local localPlayer = PlayerReplicator.GetLocalPlayer()
		localPlayer:andThen(function(p)
			if flag then
				setState(p.Replicator)
			end
		end)

		return function()
			flag = false
			localPlayer:cancel()
		end
	end, {})

	return state
end

return usePlayerReplicator